import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../providers/location_config.dart';
import '../providers/location_provider.dart';
import '../services/copilot_response_system.dart';
import '../services/voice_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';
import '../widgets/ai_orb.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/glass_card.dart';
import '../widgets/gps_indicator.dart';

class Msg {
  final String id;
  final String role; // 'user' or 'assistant'
  final String content;
  final DateTime timestamp;

  Msg({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
  });
}

class CopilotScreen extends StatefulWidget {
  final int selectedTab;
  final ValueChanged<int> onTabSelected;

  const CopilotScreen({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  State<CopilotScreen> createState() => _CopilotScreenState();
}

class _CopilotScreenState extends State<CopilotScreen> with SingleTickerProviderStateMixin {
  final List<Msg> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _streaming = false;
  Timer? _streamTimer;
  late final LocationProvider _locationProvider;

  // Voice Ready Architecture
  late final SpeechToTextService _sttService;
  late final TextToSpeechService _ttsService;

  @override
  void initState() {
    super.initState();
    _locationProvider = LocationConfig.getProvider();
    _locationProvider.addListener(_onLocationUpdated);

    // Initialize voice services
    _sttService = MockSpeechToTextService();
    _ttsService = MockTextToSpeechService();
    _sttService.addListener(_onSttUpdated);
    _ttsService.addListener(_onTtsUpdated);
  }

  @override
  void dispose() {
    _locationProvider.removeListener(_onLocationUpdated);
    _sttService.removeListener(_onSttUpdated);
    _ttsService.removeListener(_onTtsUpdated);
    _streamTimer?.cancel();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onLocationUpdated() {
    if (mounted && _messages.isEmpty) {
      setState(() {}); // Rebuild to update dynamic insight and suggestion chips
    }
  }

  void _onSttUpdated() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onTtsUpdated() {
    if (mounted) {
      setState(() {});
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty || _streaming) return;

    final userMsg = Msg(
      id: '${DateTime.now().millisecondsSinceEpoch}_user',
      role: 'user',
      content: text.trim(),
      timestamp: DateTime.now(),
    );

    final assistantId = '${DateTime.now().millisecondsSinceEpoch}_assistant';
    final assistantMsg = Msg(
      id: assistantId,
      role: 'assistant',
      content: '',
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _messages.add(assistantMsg);
      _streaming = true;
    });
    _scrollToBottom();
    _textController.clear();

    await _fetchAndStreamResponse(text.trim(), assistantId);
  }

  Future<void> _regenerateResponse(String assistantId) async {
    if (_streaming) return;

    // Find the assistant message index and the preceding user query
    final msgIndex = _messages.indexWhere((m) => m.id == assistantId);
    if (msgIndex == -1 || msgIndex == 0) return;

    final userMsg = _messages[msgIndex - 1];
    if (userMsg.role != 'user') return;

    setState(() {
      _messages[msgIndex] = Msg(
        id: assistantId,
        role: 'assistant',
        content: '',
        timestamp: DateTime.now(),
      );
      _streaming = true;
    });
    _scrollToBottom();

    await _fetchAndStreamResponse(userMsg.content, assistantId);
  }

  Future<void> _fetchAndStreamResponse(String query, String assistantId) async {
    final loc = _locationProvider.currentLocation;
    final gpsStatus = _locationProvider.gpsStatus;
    
    // Build history excluding the current assistant message and the user query
    final history = _messages
        .where((m) => m.id != assistantId && m.content.isNotEmpty)
        .map((m) => {'role': m.role, 'content': m.content})
        .toList();

    try {
      final response = await CopilotResponseSystem.getResponse(
        query: query,
        currentLocation: loc,
        gpsStatus: gpsStatus,
        history: history,
      );

      // Simulate streaming
      _simulateStreaming(response, assistantId);
    } catch (e, stack) {
      debugPrint('Error in copilot response: $e\n$stack');
      if (mounted) {
        setState(() {
          _streaming = false;
          final msgIndex = _messages.indexWhere((m) => m.id == assistantId);
          if (msgIndex != -1) {
            _messages[msgIndex] = Msg(
              id: assistantId,
              role: 'assistant',
              content: 'Sorry, I encountered an error. Please try again.',
              timestamp: DateTime.now(),
            );
          }
        });
      }
    }
  }

  void _simulateStreaming(String fullResponse, String assistantId) {
    final words = fullResponse.split(' ');
    int index = 0;
    String currentText = '';

    _streamTimer?.cancel();
    _streamTimer = Timer.periodic(const Duration(milliseconds: 25), (timer) {
      if (index < words.length) {
        currentText += (index == 0 ? '' : ' ') + words[index];
        index++;
        if (mounted) {
          setState(() {
            final msgIndex = _messages.indexWhere((m) => m.id == assistantId);
            if (msgIndex != -1) {
              _messages[msgIndex] = Msg(
                id: assistantId,
                role: 'assistant',
                content: currentText,
                timestamp: _messages[msgIndex].timestamp,
              );
            }
          });
          _scrollToBottom();
        }
      } else {
        timer.cancel();
        if (mounted) {
          setState(() {
            _streaming = false;
          });
        }
      }
    });
  }

  // 2. PROACTIVE INSIGHTS: Generate dynamic insight based on live telemetry
  String _getDynamicInsight() {
    final loc = _locationProvider.currentLocation;

    final speed = loc?.speed ?? 0.0;
    // Simulate some logic
    if (speed > 2.0) {
      return 'Your Triber is moving at ${speed.toStringAsFixed(0)} km/h. Smooth throttle detected - fuel efficiency is optimal.';
    }

    // Default parked insight
    return 'Your Triber is parked safely. Battery health (92%) and fuel level (78%) look excellent today.';
  }

  // 3. SMART QUICK ACTIONS: Replace static suggestions with dynamic ones
  List<String> _getDynamicSuggestions() {
    final loc = _locationProvider.currentLocation;
    final speed = loc?.speed ?? 0.0;
    final isMoving = speed > 2.0;

    // We can also simulate low fuel or low battery checks
    final bool isFuelLow = _locationProvider.currentLocation?.speed == -999.0;
    final bool isBatteryLow = DateTime.now().millisecondsSinceEpoch == 0;

    if (isFuelLow) {
      return [
        'Find Fuel Station',
        'Fuel Saving Tips',
        'Driving Score',
        'Emergency Help',
      ];
    }
    if (isBatteryLow) {
      return [
        'Battery Health',
        'Charging Tips',
        'Maintenance',
        'Emergency Help',
      ];
    }
    if (isMoving) {
      return [
        'Trip Summary',
        'Safety Tips',
        'Fuel Saving Tips',
        'Emergency Help',
      ];
    }

    // Parked suggestions
    return [
      'Vehicle Health',
      'Driving Score',
      'Fuel Tips',
      'Battery Status',
      'Tyre Pressure',
      'Maintenance',
    ];
  }

  void _toggleListening() async {
    if (_sttService.isListening) {
      await _sttService.stopListening();
    } else {
      await _sttService.startListening(
        onResult: (text) {
          if (mounted) {
            setState(() {
              _textController.text = text;
              _textController.selection = TextSelection.fromPosition(
                TextPosition(offset: _textController.text.length),
              );
            });
          }
        },
        onSoundLevelChanged: () {
          if (mounted) setState(() {});
        },
      );
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Message copied to clipboard',
          style: AppTypography.sans(fontSize: 12, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double topSafeArea = MediaQuery.of(context).padding.top;
    final double bottomSafeArea = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: MeshBackground(
        child: Stack(
          children: [
            // Centered Main Container (for mobile-first design)
            Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448.0),
                child: Column(
                  children: [
                    // Header (fixed)
                    Padding(
                      padding: EdgeInsets.only(
                        left: 20.0,
                        right: 20.0,
                        top: topSafeArea > 0 ? topSafeArea + 12.0 : 24.0,
                        bottom: 12.0,
                      ),
                      child: Row(
                        children: [
                          const AIOrb(size: 44),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SkyFleet Copilot',
                                  style: AppTypography.display(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Powered by Gemini · always learning your Triber',
                                  style: AppTypography.sans(
                                    fontSize: 11,
                                    color: AppColors.mutedForeground,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const GpsIndicator(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Chat Area / Suggestions (scrollable)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => FocusScope.of(context).unfocus(),
                        child: _messages.isEmpty
                            ? _buildSuggestionsView()
                            : _buildChatListView(),
                      ),
                    ),

                    // Input Bar (fixed above BottomNav)
                    Padding(
                      padding: EdgeInsets.only(
                        left: 16.0,
                        right: 16.0,
                        bottom: bottomSafeArea > 0 ? bottomSafeArea + 92.0 : 108.0,
                        top: 8.0,
                      ),
                      child: _buildInputBar(),
                    ),
                  ],
                ),
              ),
            ),

            // Floating Bottom Nav
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BottomNav(
                selectedIndex: widget.selectedTab,
                onTap: widget.onTabSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionsView() {
    final suggestions = _getDynamicSuggestions();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          const SizedBox(height: 20),
          const AIOrb(size: 100),
          const SizedBox(height: 20),
          Text(
            'How can I help drive today?',
            textAlign: TextAlign.center,
            style: AppTypography.display(
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ask me anything about your Triber, route, or driving habits.',
            textAlign: TextAlign.center,
            style: AppTypography.sans(
              fontSize: 14,
              color: AppColors.mutedForeground,
            ),
          ),
          
          // 2. PROACTIVE INSIGHTS: Glass card showing dynamic insight
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              boxShadow: AppShadows.soft,
              borderRadius: AppRadius.lg,
            ),
            child: GlassCard(
              variant: 'strong',
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
              borderRadius: AppRadius.lg,
              child: Row(
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CO-PILOT INSIGHT',
                          style: AppTypography.uppercaseLabel.copyWith(
                            fontSize: 9,
                            color: AppColors.primary,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _getDynamicInsight(),
                          style: AppTypography.sans(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. SMART QUICK ACTIONS: Suggestion grid
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.2,
            ),
            itemCount: suggestions.length,
            itemBuilder: (context, index) {
              final s = suggestions[index];
              return Container(
                decoration: BoxDecoration(
                  boxShadow: AppShadows.soft,
                  borderRadius: AppRadius.lg,
                ),
                child: GlassCard(
                  variant: 'strong',
                  padding: EdgeInsets.zero,
                  borderRadius: AppRadius.lg,
                  child: InkWell(
                    onTap: () => _sendMessage(s),
                    borderRadius: AppRadius.lg,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          s,
                          style: AppTypography.sans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildChatListView() {
    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final m = _messages[index];
        final isUser = m.role == 'user';

        // 6. CHAT EXPERIENCE: Animated message appearance
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutQuad,
          builder: (context, val, child) {
            return Opacity(
              opacity: val,
              child: Transform.translate(
                offset: Offset(0, 8 * (1.0 - val)),
                child: child,
              ),
            );
          },
          child: Align(
            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(bottom: 16.0),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.82,
              ),
              child: Column(
                crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  // Message Bubble
                  GestureDetector(
                    onLongPress: () => _copyToClipboard(m.content),
                    child: Container(
                      decoration: BoxDecoration(
                        boxShadow: AppShadows.soft,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(20),
                          topRight: const Radius.circular(20),
                          bottomLeft: Radius.circular(isUser ? 20 : 4),
                          bottomRight: Radius.circular(isUser ? 4 : 20),
                        ),
                      ),
                      child: isUser
                          ? Container(
                              decoration: const BoxDecoration(
                                gradient: AppGradients.primary,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(20),
                                  topRight: Radius.circular(20),
                                  bottomLeft: Radius.circular(20),
                                  bottomRight: Radius.circular(4),
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                              child: Text(
                                m.content,
                                style: AppTypography.sans(
                                  fontSize: 13,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          : GlassCard(
                              variant: 'strong',
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(20),
                                topRight: Radius.circular(20),
                                bottomLeft: Radius.circular(4),
                                bottomRight: Radius.circular(20),
                              ),
                              child: m.content.isEmpty
                                  ? const TypingIndicator()
                                  : Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        MarkdownText(text: m.content),
                                        
                                        // 6. CHAT EXPERIENCE: Bubble Actions (Copy, TTS, Regenerate)
                                        if (!_streaming) ...[
                                          const SizedBox(height: 8),
                                          Divider(color: AppColors.foreground.withValues(alpha: 0.05), height: 1),
                                          const SizedBox(height: 4),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              _buildBubbleAction(
                                                icon: Icons.copy_rounded,
                                                onTap: () => _copyToClipboard(m.content),
                                              ),
                                              _buildBubbleAction(
                                                icon: _ttsService.isSpeaking ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                                                onTap: () => _ttsService.speak(m.content),
                                              ),
                                              _buildBubbleAction(
                                                icon: Icons.refresh_rounded,
                                                onTap: () => _regenerateResponse(m.id),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                            ),
                    ),
                  ),
                  
                  // 6. CHAT EXPERIENCE: Small elegant timestamp
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      _formatTime(m.timestamp),
                      style: AppTypography.sans(
                        fontSize: 9,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBubbleAction({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(
            icon,
            size: 14,
            color: AppColors.mutedForeground.withValues(alpha: 0.8),
          ),
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: AppShadows.float,
        borderRadius: BorderRadius.circular(30),
      ),
      child: GlassCard(
        variant: 'strong',
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 6.0),
        borderRadius: BorderRadius.circular(30),
        child: Row(
          children: [
            // 4. VOICE READY ARCHITECTURE: Mic Button
            GestureDetector(
              onTap: _toggleListening,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _sttService.isListening ? AppColors.destructive.withValues(alpha: 0.15) : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    _sttService.isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                    color: _sttService.isListening ? AppColors.destructive : AppColors.mutedForeground,
                    size: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: TextField(
                controller: _textController,
                style: AppTypography.sans(fontSize: 13),
                decoration: InputDecoration(
                  hintText: _sttService.isListening ? 'Listening...' : 'Ask SkyFleet AI…',
                  hintStyle: AppTypography.sans(
                    fontSize: 13,
                    color: AppColors.mutedForeground,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                ),
                onSubmitted: (val) {
                  if (val.trim().isNotEmpty && !_streaming) {
                    _sendMessage(val);
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                if (_textController.text.trim().isNotEmpty && !_streaming) {
                  _sendMessage(_textController.text);
                }
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppGradients.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    _streaming ? Icons.hourglass_empty_rounded : Icons.arrow_upward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final min = dt.minute < 10 ? '0${dt.minute}' : dt.minute.toString();
    return '$hour:$min $ampm';
  }
}

class MarkdownText extends StatelessWidget {
  final String text;

  const MarkdownText({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n');
    final List<Widget> widgets = [];

    for (final line in lines) {
      if (line.trim().isEmpty) {
        widgets.add(const SizedBox(height: 8));
        continue;
      }

      // Headers: ### or ##
      if (line.startsWith('### ') || line.startsWith('## ')) {
        final cleanText = line.replaceAll('### ', '').replaceAll('## ', '').trim();
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
            child: Text(
              cleanText,
              style: AppTypography.sans(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.foreground,
              ),
            ),
          ),
        );
        continue;
      }

      // Bullet points: * or -
      if (line.startsWith('* ') || line.startsWith('- ')) {
        final cleanText = line.substring(2).trim();
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 8.0, top: 2.0, bottom: 2.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: AppTypography.sans(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Expanded(
                  child: _buildRichText(cleanText),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      // Numbered lists: e.g. 1.
      final numRegExp = RegExp(r'^\d+\.\s+');
      if (numRegExp.hasMatch(line)) {
        final match = numRegExp.firstMatch(line)!;
        final prefix = match.group(0)!;
        final cleanText = line.substring(prefix.length).trim();
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 8.0, top: 2.0, bottom: 2.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prefix,
                  style: AppTypography.sans(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Expanded(
                  child: _buildRichText(cleanText),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      // Normal paragraph
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: _buildRichText(line),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildRichText(String text) {
    final parts = text.split('**');
    final List<TextSpan> spans = [];

    for (int i = 0; i < parts.length; i++) {
      final isBold = i % 2 == 1;
      spans.add(
        TextSpan(
          text: parts[i],
          style: AppTypography.sans(
            fontSize: 13,
            height: 1.4,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: AppColors.foreground,
          ),
        ),
      );
    }

    return RichText(
      text: TextSpan(children: spans),
    );
  }
}

class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator> with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (index) {
      return AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 600),
      );
    });

    _animations = _controllers.map((controller) {
      return Tween<double>(begin: 0.0, end: -4.0).animate(
        CurvedAnimation(
          parent: controller,
          curve: Curves.easeInOut,
        ),
      );
    }).toList();

    for (int i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: i * 150), () {
        if (mounted) {
          _controllers[i].repeat(reverse: true);
        }
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _animations[index],
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _animations[index].value),
              child: Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2.0),
                decoration: BoxDecoration(
                  color: AppColors.mutedForeground.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
