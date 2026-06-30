import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';
import '../widgets/glass_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // General State
  String _selectedLanguage = 'English';
  String _selectedUnits = 'Metric (km, L)';
  String _mapStyle = 'Standard';
  bool _darkMode = false;

  // Vehicle & Tracking State
  double _geofenceRadius = 500;
  bool _ignitionAlert = true;
  bool _overspeedAlert = true;
  String _trackingFrequency = 'Every 10 seconds';

  // Notifications & Privacy State
  bool _pushNotifications = true;
  bool _emailAlerts = false;
  bool _locationSharing = true;
  bool _telemetrySync = true;

  // AI & Voice State
  bool _aiVoiceOutput = true;
  double _speechRate = 1.0;
  bool _geminiSandbox = true;

  // Developer State
  bool _enableLogs = false;
  bool _mockGps = false;

  void _showSnackBar(String title, String desc) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: GlassCard(
          variant: 'strong',
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: AppRadius.md,
          child: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppTypography.sans(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      desc,
                      style: AppTypography.sans(fontSize: 11, color: AppColors.mutedForeground),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showResetConfirmation(bool factoryReset) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.transparent,
          contentPadding: EdgeInsets.zero,
          content: GlassCard(
            variant: 'strong',
            padding: const EdgeInsets.all(20),
            borderRadius: AppRadius.lg,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  factoryReset ? Icons.warning_amber_rounded : Icons.restart_alt_rounded,
                  color: AppColors.danger,
                  size: 40,
                ),
                const SizedBox(height: 16),
                Text(
                  factoryReset ? 'Factory Reset' : 'Reset Settings',
                  style: AppTypography.display(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  factoryReset
                      ? 'This will wipe all local diagnostics, trip histories, and settings. This cannot be undone.'
                      : 'Are you sure you want to restore default settings?',
                  textAlign: TextAlign.center,
                  style: AppTypography.sans(fontSize: 13, color: AppColors.mutedForeground),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Cancel',
                          style: AppTypography.sans(fontWeight: FontWeight.w600, color: AppColors.mutedForeground),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _showSnackBar(
                            factoryReset ? 'System Wiped' : 'Settings Restored',
                            factoryReset ? 'All local data has been cleared.' : 'Defaults loaded successfully.',
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.danger,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          factoryReset ? 'Wipe' : 'Reset',
                          style: AppTypography.sans(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.foreground),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings',
          style: AppTypography.display(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF0F4FF),
              Color(0xFFF9FAFC),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('General & Interface'),
                _buildSettingTile(
                  icon: Icons.language_rounded,
                  title: 'App Language',
                  subtitle: _selectedLanguage,
                  trailing: DropdownButton<String>(
                    value: _selectedLanguage,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'English', child: Text('English')),
                      DropdownMenuItem(value: 'Telugu', child: Text('Telugu')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedLanguage = val);
                        _showSnackBar('Language Changed', 'App language set to $val.');
                      }
                    },
                  ),
                ),
                _buildSettingTile(
                  icon: Icons.square_foot_rounded,
                  title: 'Measurement Units',
                  subtitle: _selectedUnits,
                  trailing: DropdownButton<String>(
                    value: _selectedUnits,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'Metric (km, L)', child: Text('Metric (km, L)')),
                      DropdownMenuItem(value: 'Imperial (mi, gal)', child: Text('Imperial (mi, gal)')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedUnits = val);
                      }
                    },
                  ),
                ),
                _buildSettingTile(
                  icon: Icons.dark_mode_rounded,
                  title: 'Dark Theme',
                  subtitle: 'Enable standard system dark mode',
                  trailing: Switch(
                    value: _darkMode,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() => _darkMode = val);
                    },
                  ),
                ),

                _buildSectionHeader('Vehicle & Tracking'),
                _buildSettingTile(
                  icon: Icons.map_rounded,
                  title: 'Map Style',
                  subtitle: _mapStyle,
                  trailing: DropdownButton<String>(
                    value: _mapStyle,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'Standard', child: Text('Standard')),
                      DropdownMenuItem(value: 'Satellite', child: Text('Satellite')),
                      DropdownMenuItem(value: 'Glassmorphism', child: Text('Glass Light')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _mapStyle = val);
                      }
                    },
                  ),
                ),
                _buildSettingTile(
                  icon: Icons.track_changes_rounded,
                  title: 'Tracking Frequency',
                  subtitle: _trackingFrequency,
                  trailing: DropdownButton<String>(
                    value: _trackingFrequency,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'Every 2 seconds', child: Text('2 Seconds')),
                      DropdownMenuItem(value: 'Every 10 seconds', child: Text('10 Seconds')),
                      DropdownMenuItem(value: 'Every 30 seconds', child: Text('30 Seconds')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _trackingFrequency = val);
                      }
                    },
                  ),
                ),
                _buildSliderTile(
                  icon: Icons.fence_rounded,
                  title: 'Geofence Radius',
                  value: _geofenceRadius,
                  min: 100,
                  max: 2000,
                  divisions: 19,
                  label: '${_geofenceRadius.round()}m',
                  onChanged: (val) {
                    setState(() => _geofenceRadius = val);
                  },
                ),

                _buildSectionHeader('Alerts & Notifications'),
                _buildSettingTile(
                  icon: Icons.notifications_active_rounded,
                  title: 'Push Notifications',
                  subtitle: 'Send real-time alerts to phone',
                  trailing: Switch(
                    value: _pushNotifications,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() => _pushNotifications = val);
                    },
                  ),
                ),
                _buildSettingTile(
                  icon: Icons.email_rounded,
                  title: 'Email Alerts',
                  subtitle: 'Send summary of critical warnings',
                  trailing: Switch(
                    value: _emailAlerts,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() => _emailAlerts = val);
                    },
                  ),
                ),
                _buildSettingTile(
                  icon: Icons.key_rounded,
                  title: 'Ignition Alert',
                  subtitle: 'Notify on unauthorized engine starts',
                  trailing: Switch(
                    value: _ignitionAlert,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() => _ignitionAlert = val);
                    },
                  ),
                ),
                _buildSettingTile(
                  icon: Icons.speed_rounded,
                  title: 'Overspeed Warnings',
                  subtitle: 'Alert when speed exceeds 80 km/h',
                  trailing: Switch(
                    value: _overspeedAlert,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() => _overspeedAlert = val);
                    },
                  ),
                ),

                _buildSectionHeader('AI & Voice Options'),
                _buildSettingTile(
                  icon: Icons.voice_chat_rounded,
                  title: 'Voice Synthesizer',
                  subtitle: 'Speak AI Copilot answers aloud',
                  trailing: Switch(
                    value: _aiVoiceOutput,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() => _aiVoiceOutput = val);
                    },
                  ),
                ),
                _buildSliderTile(
                  icon: Icons.volume_up_rounded,
                  title: 'Speech Rate',
                  value: _speechRate,
                  min: 0.5,
                  max: 2.0,
                  divisions: 15,
                  label: '${_speechRate.toStringAsFixed(1)}x',
                  onChanged: (val) {
                    setState(() => _speechRate = val);
                  },
                ),
                _buildSettingTile(
                  icon: Icons.cloud_done_rounded,
                  title: 'Gemini Hybrid Mode',
                  subtitle: 'Use cloud AI for general questions',
                  trailing: Switch(
                    value: _geminiSandbox,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() => _geminiSandbox = val);
                    },
                  ),
                ),

                _buildSectionHeader('Privacy & Data'),
                _buildSettingTile(
                  icon: Icons.location_on_rounded,
                  title: 'GPS Tracking Sync',
                  subtitle: 'Share live GPS location with fleet servers',
                  trailing: Switch(
                    value: _locationSharing,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() => _locationSharing = val);
                    },
                  ),
                ),
                _buildSettingTile(
                  icon: Icons.sync_rounded,
                  title: 'Telemetry Sync',
                  subtitle: 'Synchronize engine diagnostics automatically',
                  trailing: Switch(
                    value: _telemetrySync,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() => _telemetrySync = val);
                    },
                  ),
                ),
                _buildActionTile(
                  icon: Icons.cloud_upload_rounded,
                  title: 'Manual Cloud Backup',
                  subtitle: 'Sync settings, alerts, and trips now',
                  onTap: () {
                    _showSnackBar('Cloud Sync', 'Settings backup finished.');
                  },
                ),

                _buildSectionHeader('Developer Options'),
                _buildSettingTile(
                  icon: Icons.bug_report_rounded,
                  title: 'Enable Logs',
                  subtitle: 'Show console diagnostics messages',
                  trailing: Switch(
                    value: _enableLogs,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() => _enableLogs = val);
                    },
                  ),
                ),
                _buildSettingTile(
                  icon: Icons.location_disabled_rounded,
                  title: 'Mock GPS Mode',
                  subtitle: 'Simulate tracking movement route',
                  trailing: Switch(
                    value: _mockGps,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() => _mockGps = val);
                    },
                  ),
                ),

                _buildSectionHeader('About & System'),
                _buildActionTile(
                  icon: Icons.info_outline_rounded,
                  title: 'Licenses & Legal',
                  subtitle: 'View open-source package licenses',
                  onTap: () {
                    showLicensePage(context: context);
                  },
                ),
                _buildActionTile(
                  icon: Icons.restart_alt_rounded,
                  title: 'Restore Default Settings',
                  subtitle: 'Reset configurations to original state',
                  onTap: () => _showResetConfirmation(false),
                ),
                _buildActionTile(
                  icon: Icons.delete_forever_rounded,
                  title: 'Factory Reset Device',
                  subtitle: 'Wipe all profile data and history permanently',
                  color: AppColors.danger,
                  onTap: () => _showResetConfirmation(true),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10, left: 4),
      child: Text(
        title.toUpperCase(),
        style: AppTypography.uppercaseLabel.copyWith(
          fontSize: 10,
          color: AppColors.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        variant: 'strong',
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderRadius: AppRadius.md,
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.sans(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.sans(fontSize: 11, color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildSliderTile({
    required IconData icon,
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String label,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        variant: 'strong',
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderRadius: AppRadius.md,
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.sans(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Current: $label',
                        style: AppTypography.sans(fontSize: 11, color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              label: label,
              activeColor: AppColors.primary,
              inactiveColor: AppColors.muted,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color color = AppColors.primary,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md.topLeft.x),
        child: GlassCard(
          variant: 'strong',
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: AppRadius.md,
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.sans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: color == AppColors.danger ? AppColors.danger : AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.sans(fontSize: 11, color: AppColors.mutedForeground),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.mutedForeground, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
