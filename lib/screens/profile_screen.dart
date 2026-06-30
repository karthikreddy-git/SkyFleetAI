import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';
import '../widgets/glass_card.dart';
import 'page_shell.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  final int selectedTab;
  final ValueChanged<int> onTabSelected;

  const ProfileScreen({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Stateful Driver Info
  String _driverName = 'Raghu';
  String _driverEmail = 'raghu.rao@skyfleet.ai';
  String _driverPhone = '9440552380';
  String _licenseNumber = 'DL-3620210084532';

  // Stateful Emergency Contact
  String _emergencyContactName = 'Jyothi';
  String _emergencyContactPhone = '965233737';

  void _showEditProfileBottomSheet() {
    final nameCtrl = TextEditingController(text: _driverName);
    final emailCtrl = TextEditingController(text: _driverEmail);
    final phoneCtrl = TextEditingController(text: _driverPhone);
    final licenseCtrl = TextEditingController(text: _licenseNumber);
    final emerNameCtrl = TextEditingController(text: _emergencyContactName);
    final emerPhoneCtrl = TextEditingController(text: _emergencyContactPhone);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.mutedForeground.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Edit Profile Info',
                    style: AppTypography.display(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(label: 'Full Name', controller: nameCtrl, icon: Icons.person_rounded),
                  _buildTextField(label: 'Email Address', controller: emailCtrl, icon: Icons.email_rounded),
                  _buildTextField(label: 'Phone Number', controller: phoneCtrl, icon: Icons.phone_rounded),
                  _buildTextField(label: 'Driving License', controller: licenseCtrl, icon: Icons.badge_rounded),
                  const SizedBox(height: 12),
                  Text(
                    'Emergency Contact',
                    style: AppTypography.sans(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  const SizedBox(height: 8),
                  _buildTextField(label: 'Emergency Name', controller: emerNameCtrl, icon: Icons.contact_phone_rounded),
                  _buildTextField(label: 'Emergency Phone', controller: emerPhoneCtrl, icon: Icons.phone_rounded),
                  const SizedBox(height: 20),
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
                            setState(() {
                              _driverName = nameCtrl.text.trim();
                              _driverEmail = emailCtrl.text.trim();
                              _driverPhone = phoneCtrl.text.trim();
                              _licenseNumber = licenseCtrl.text.trim();
                              _emergencyContactName = emerNameCtrl.text.trim();
                              _emergencyContactPhone = emerPhoneCtrl.text.trim();
                            });
                            Navigator.pop(context);
                            _showNotification('Profile Updated', 'Your changes have been saved successfully.');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            'Save Changes',
                            style: AppTypography.sans(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        style: AppTypography.sans(fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.mutedForeground, size: 20),
          labelStyle: AppTypography.sans(fontSize: 12, color: AppColors.mutedForeground),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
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
                const Icon(
                  Icons.power_settings_new_rounded,
                  color: AppColors.danger,
                  size: 40,
                ),
                const SizedBox(height: 16),
                Text(
                  'Confirm Logout',
                  style: AppTypography.display(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Are you sure you want to log out of SkyFleet AI?',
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
                          _showNotification('Logout', 'Successfully logged out.');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.danger,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          'Logout',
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

  void _showNotification(String message, String description) {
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
                      message,
                      style: AppTypography.sans(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      description,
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

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Profile',
      subtitle: 'Driver, vehicle, and account details',
      selectedIndex: widget.selectedTab,
      onTabSelected: widget.onTabSelected,
      action: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.glassStrong,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.glassBorder, width: 1),
          boxShadow: AppShadows.soft,
        ),
        child: IconButton(
          icon: const Icon(Icons.settings_rounded, color: AppColors.foreground, size: 22),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            );
          },
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProfileHeader(name: _driverName, email: _driverEmail, phone: _driverPhone),
          
          const SectionTitle('Vehicle details'),
          _VehicleCard(
            imagePath: 'assets/triber.png',
            rows: const [
              _InfoRowData(Icons.directions_car_rounded, 'Vehicle name', 'Renault Triber'),
              _InfoRowData(Icons.confirmation_number_rounded, 'Registration', 'AP40 MA 0321'),
              _InfoRowData(Icons.car_repair_rounded, 'RC Status', 'Active (AP RTO)'),
              _InfoRowData(Icons.palette_rounded, 'Model details', 'Triber RXZ 1.0L Moonlight Silver'),
              _InfoRowData(Icons.verified_user_rounded, 'Insurance Expiry', '12 Dec 2028 (HDFC Ergo)'),
            ],
          ),

          const SectionTitle('Driver Information'),
          _InfoCard(
            rows: [
              _InfoRowData(Icons.badge_rounded, 'Driving License', _licenseNumber),
              const _InfoRowData(Icons.verified_user_rounded, 'DL Expiry', '18 Aug 2035'),
            ],
          ),

          const SectionTitle('Emergency contacts'),
          _InfoCard(
            rows: [
              _InfoRowData(Icons.contact_phone_rounded, 'Primary contact', _emergencyContactName),
              _InfoRowData(Icons.phone_rounded, 'Phone number', _emergencyContactPhone),
              const _InfoRowData(Icons.medical_services_rounded, 'Relationship', 'Wife'),
            ],
          ),

          const SectionTitle('Account Settings'),
          _buildActionList(),

          const SectionTitle('App details'),
          _InfoCard(
            rows: const [
              _InfoRowData(Icons.apps_rounded, 'SkyFleet AI Version', '1.0.0 (Build 845)'),
              _InfoRowData(Icons.security_rounded, 'Data Privacy', 'Protected by local encryption'),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildActionList() {
    return Column(
      children: [
        _buildActionTile(
          icon: Icons.edit_rounded,
          title: 'Edit Profile Information',
          subtitle: 'Update email, phone numbers, and license details',
          onTap: _showEditProfileBottomSheet,
        ),
        _buildActionTile(
          icon: Icons.settings_rounded,
          title: 'Advanced Settings',
          subtitle: 'Configure alerts, units, syncs, maps, and voice',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            );
          },
        ),
        _buildActionTile(
          icon: Icons.power_settings_new_rounded,
          title: 'Log out Account',
          subtitle: 'Securely exit active user session',
          color: AppColors.danger,
          onTap: _showLogoutDialog,
        ),
      ],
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

class _ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final String phone;

  const _ProfileHeader({required this.name, required this.email, required this.phone});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: AppShadows.float,
        borderRadius: AppRadius.xxl,
      ),
      child: GlassCard(
        variant: 'strong',
        padding: const EdgeInsets.all(20),
        borderRadius: AppRadius.xxl,
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppGradients.primary,
                    boxShadow: AppShadows.glow,
                  ),
                  child: Center(
                    child: Text(
                      name.split(' ').map((e) => e[0]).join(),
                      style: AppTypography.display(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppTypography.display(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Verified Owner',
                        style: AppTypography.sans(
                          fontSize: 12,
                          color: AppColors.mutedForeground,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const _StatusPill(text: 'Verified Owner'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 14),
            _ProfileContactRow(
              icon: Icons.email_rounded,
              text: email,
            ),
            const SizedBox(height: 10),
            _ProfileContactRow(
              icon: Icons.phone_rounded,
              text: phone,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileContactRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ProfileContactRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppTypography.sans(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<_InfoRowData> rows;

  const _InfoCard({required this.rows});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      variant: 'strong',
      padding: const EdgeInsets.all(16),
      borderRadius: AppRadius.lg,
      child: Column(
        children: List.generate(rows.length, (index) {
          final row = rows[index];
          return Column(
            children: [
              _InfoRow(data: row),
              if (index != rows.length - 1) ...[
                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 12),
              ],
            ],
          );
        }),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  final String imagePath;
  final List<_InfoRowData> rows;

  const _VehicleCard({required this.imagePath, required this.rows});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      variant: 'strong',
      padding: const EdgeInsets.all(16),
      borderRadius: AppRadius.lg,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1.8,
                  child: Image.asset(imagePath, fit: BoxFit.contain),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Column(
            children: List.generate(rows.length, (index) {
              final row = rows[index];
              return Column(
                children: [
                  _InfoRow(data: row),
                  if (index != rows.length - 1) ...[
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final _InfoRowData data;

  const _InfoRow({required this.data});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(data.icon, color: AppColors.primary, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.label.toUpperCase(),
                style: AppTypography.uppercaseLabel.copyWith(fontSize: 9),
              ),
              const SizedBox(height: 2),
              Text(
                data.value,
                style: AppTypography.sans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRowData {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRowData(this.icon, this.label, this.value);
}

class _StatusPill extends StatelessWidget {
  final String text;

  const _StatusPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
      ),
      child: Text(
        text.toUpperCase(),
        style: AppTypography.sans(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: AppColors.success,
        ).copyWith(letterSpacing: 0.8),
      ),
    );
  }
}
