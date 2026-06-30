import 'package:flutter/material.dart';
import '../models/alert_model.dart';
import '../providers/alert_config.dart';
import '../providers/alert_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';
import '../widgets/glass_card.dart';
import 'alert_detail_screen.dart';
import 'page_shell.dart';

class AlertsScreen extends StatefulWidget {
  final int selectedTab;
  final ValueChanged<int> onTabSelected;

  const AlertsScreen({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  late final AlertProvider _alertProvider;
  String _activeFilter = 'all';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _filters = [
    {'key': 'all', 'label': 'All'},
    {'key': 'critical', 'label': 'Critical'},
    {'key': 'health', 'label': 'Vehicle'},
    {'key': 'driving', 'label': 'Driving'},
    {'key': 'security', 'label': 'Security'},
    {'key': 'gps', 'label': 'GPS'},
    {'key': 'system', 'label': 'System'},
    {'key': 'unread', 'label': 'Unread'},
  ];

  @override
  void initState() {
    super.initState();
    _alertProvider = AlertConfig.getProvider();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _getSeverityColor(AlertPriority priority) {
    switch (priority) {
      case AlertPriority.critical:
        return AppColors.destructive;
      case AlertPriority.high:
        return AppColors.warning;
      case AlertPriority.medium:
        return AppColors.primary;
      case AlertPriority.low:
        return AppColors.success;
    }
  }

  IconData _getIconData(String name) {
    switch (name.toLowerCase()) {
      case 'speed':
        return Icons.speed_rounded;
      case 'fence':
        return Icons.fence_rounded;
      case 'battery_alert':
        return Icons.battery_alert_rounded;
      case 'build':
        return Icons.build_rounded;
      case 'key':
        return Icons.vpn_key_rounded;
      case 'gps_off':
        return Icons.gps_off_rounded;
      case 'gps_fixed':
        return Icons.gps_fixed_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final difference = now.difference(dt);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hr${difference.inHours > 1 ? 's' : ''} ago';
    } else if (dt.day == now.day && dt.month == now.month && dt.year == now.year) {
      return 'Today';
    } else if (dt.day == now.subtract(const Duration(days: 1)).day) {
      return 'Yesterday';
    }
    
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _alertProvider,
      builder: (context, child) {
        final allAlerts = _alertProvider.alerts;
        final unreadCount = allAlerts.where((a) => !a.isRead).length;

        // Apply filters and search
        final filteredAlerts = allAlerts.where((a) {
          // Filter
          if (_activeFilter != 'all') {
            if (_activeFilter == 'critical') {
              if (a.priority != AlertPriority.critical) return false;
            } else if (_activeFilter == 'unread') {
              if (a.isRead) return false;
            } else {
              if (a.category.name != _activeFilter) return false;
            }
          }

          // Search query
          if (_searchQuery.isNotEmpty) {
            final q = _searchQuery.toLowerCase();
            final matchesTitle = a.title.toLowerCase().contains(q);
            final matchesDesc = a.description.toLowerCase().contains(q);
            final matchesLoc = a.location.toLowerCase().contains(q);
            final matchesDate = _formatDateTime(a.timestamp).toLowerCase().contains(q);
            if (!matchesTitle && !matchesDesc && !matchesLoc && !matchesDate) {
              return false;
            }
          }
          return true;
        }).toList();

        return PageShell(
          title: 'Alerts',
          subtitle: '$unreadCount unread · ${allAlerts.length} total events',
          selectedIndex: widget.selectedTab,
          onTabSelected: widget.onTabSelected,
          action: PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: AppColors.foreground),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onSelected: (val) {
              if (val == 'mark_all_read') {
                _alertProvider.markAllAsRead();
              } else if (val == 'clear_all') {
                _alertProvider.clearAll();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'mark_all_read',
                enabled: unreadCount > 0,
                child: Row(
                  children: [
                    const Icon(Icons.done_all_rounded, size: 18, color: AppColors.foreground),
                    const SizedBox(width: 8),
                    Text('Mark all read', style: AppTypography.sans(fontSize: 13)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'clear_all',
                enabled: allAlerts.isNotEmpty,
                child: Row(
                  children: [
                    const Icon(Icons.clear_all_rounded, size: 18, color: AppColors.destructive),
                    const SizedBox(width: 8),
                    Text('Clear all', style: AppTypography.sans(fontSize: 13, color: AppColors.destructive)),
                  ],
                ),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              Container(
                decoration: BoxDecoration(
                  boxShadow: AppShadows.soft,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: GlassCard(
                  variant: 'strong',
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  borderRadius: BorderRadius.circular(30),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, color: AppColors.mutedForeground, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          style: AppTypography.sans(fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'Search alerts by title, location, date...',
                            hintStyle: AppTypography.sans(
                              fontSize: 13,
                              color: AppColors.mutedForeground,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          onChanged: (val) {
                            setState(() {
                              _searchQuery = val;
                            });
                          },
                        ),
                      ),
                      if (_searchQuery.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                          child: const Icon(Icons.close_rounded, color: AppColors.mutedForeground, size: 18),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _filters.map((f) {
                    final isSelected = _activeFilter == f['key'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _activeFilter = f['key']!;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            boxShadow: isSelected ? AppShadows.soft : null,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: isSelected ? AppGradients.primary : null,
                              color: isSelected ? null : Colors.white.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.transparent
                                    : AppColors.glassBorder,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Text(
                              f['label']!,
                              style: AppTypography.sans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : AppColors.foreground,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              // Alerts Timeline List
              filteredAlerts.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredAlerts.length,
                      itemBuilder: (context, index) {
                        final a = filteredAlerts[index];
                        final c = _getSeverityColor(a.priority);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12.0),
                          decoration: BoxDecoration(
                            boxShadow: AppShadows.soft,
                            borderRadius: AppRadius.lg,
                          ),
                          child: ClipRRect(
                            borderRadius: AppRadius.lg,
                            child: Dismissible(
                              key: Key(a.id),
                              direction: DismissDirection.horizontal,
                              background: Container(
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.only(left: 20.0),
                                color: AppColors.success.withValues(alpha: 0.8),
                                child: const Icon(Icons.done_rounded, color: Colors.white),
                              ),
                              secondaryBackground: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20.0),
                                color: AppColors.destructive.withValues(alpha: 0.8),
                                child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                              ),
                              confirmDismiss: (direction) async {
                                if (direction == DismissDirection.startToEnd) {
                                  _alertProvider.markAsRead(a.id);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Alert marked as read', style: AppTypography.sans(fontSize: 12)),
                                        behavior: SnackBarBehavior.floating,
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  }
                                  return false;
                                }
                                return true;
                              },
                              onDismissed: (direction) {
                                _alertProvider.deleteAlert(a.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Alert deleted', style: AppTypography.sans(fontSize: 12)),
                                    behavior: SnackBarBehavior.floating,
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: GlassCard(
                                variant: 'strong',
                                padding: EdgeInsets.zero,
                                borderRadius: AppRadius.lg,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AlertDetailScreen(alert: a),
                                      ),
                                    );
                                  },
                                  borderRadius: AppRadius.lg,
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Category Icon
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: c.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(color: c.withValues(alpha: 0.15)),
                                          ),
                                          child: Center(
                                            child: Icon(
                                              _getIconData(a.icon),
                                              color: c,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        // Alert content
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    a.type.toUpperCase(),
                                                    style: AppTypography.sans(
                                                      fontSize: 9,
                                                      fontWeight: FontWeight.bold,
                                                      color: c,
                                                    ).copyWith(letterSpacing: 1.2),
                                                  ),
                                                  Row(
                                                    children: [
                                                      Text(
                                                        _formatDateTime(a.timestamp),
                                                        style: AppTypography.sans(
                                                          fontSize: 9,
                                                          color: AppColors.mutedForeground,
                                                        ),
                                                      ),
                                                      if (!a.isRead) ...[
                                                        const SizedBox(width: 6),
                                                        Container(
                                                          width: 6,
                                                          height: 6,
                                                          decoration: const BoxDecoration(
                                                            color: AppColors.primary,
                                                            shape: BoxShape.circle,
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                a.title,
                                                style: AppTypography.sans(
                                                  fontSize: 14,
                                                  fontWeight: a.isRead ? FontWeight.w500 : FontWeight.bold,
                                                  color: AppColors.foreground,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                a.description,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTypography.sans(
                                                  fontSize: 12,
                                                  color: AppColors.mutedForeground,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 60),
          Icon(
            Icons.notifications_none_rounded,
            size: 64,
            color: AppColors.mutedForeground.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No alerts found',
            style: AppTypography.display(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _searchQuery.isNotEmpty
                ? 'Try adjusting your search query'
                : 'All clear! No alerts in this category.',
            textAlign: TextAlign.center,
            style: AppTypography.sans(
              fontSize: 13,
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
