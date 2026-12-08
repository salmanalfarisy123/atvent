import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'role_switcher.dart';

class AtventNavbar extends StatelessWidget {
  final bool isCompact;
  final bool isAuthenticated;
  final VoidCallback onExploreTap;
  final VoidCallback onDashboardTap;
  final VoidCallback onProfileTap;
  final VoidCallback onAuthTap;
  final VoidCallback onLogoutTap;

  const AtventNavbar({
    super.key,
    required this.isCompact,
    required this.isAuthenticated,
    required this.onExploreTap,
    required this.onDashboardTap,
    required this.onProfileTap,
    required this.onAuthTap,
    required this.onLogoutTap,
  });

  void _openMobileMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        side: BorderSide(color: borderColor),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.explore_outlined, color: goldColor),
                  title: const Text(
                    'Jelajahi Event',
                    style: TextStyle(color: ivoryColor),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    onExploreTap();
                  },
                ),
                if (isAuthenticated) ...[
                  ListTile(
                    leading: const Icon(
                      Icons.confirmation_number_outlined,
                      color: goldColor,
                    ),
                    title: const Text(
                      'Dashboard & Tiket Saya',
                      style: TextStyle(color: ivoryColor),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      onDashboardTap();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.person_outline, color: goldColor),
                    title: const Text(
                      'Profil Saya',
                      style: TextStyle(color: ivoryColor),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      onProfileTap();
                    },
                  ),
                  const Divider(height: 16),
                  ListTile(
                    leading: const Icon(Icons.logout, color: dangerColor),
                    title: const Text(
                      'Keluar Akun',
                      style: TextStyle(color: dangerColor),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      onLogoutTap();
                    },
                  ),
                ] else ...[
                  const Divider(height: 16),
                  ListTile(
                    leading: const Icon(Icons.login, color: goldColor),
                    title: const Text(
                      'Masuk / Daftar Akun',
                      style: TextStyle(
                        color: goldColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      onAuthTap();
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: backgroundColor,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 16 : 32,
              vertical: 14,
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: goldColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: goldColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Icon(
                    Icons.confirmation_number_outlined,
                    color: goldColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'ATVENT',
                  style: TextStyle(
                    color: ivoryColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.2,
                  ),
                ),
                const Spacer(),
                if (!isCompact) ...[
                  TextButton(
                    onPressed: onExploreTap,
                    style: TextButton.styleFrom(
                      foregroundColor: ivoryColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    child: const Text('Event'),
                  ),
                  if (isAuthenticated) ...[
                    const SizedBox(width: 4),
                    TextButton.icon(
                      onPressed: onDashboardTap,
                      icon: const Icon(
                        Icons.confirmation_number_outlined,
                        size: 17,
                      ),
                      label: const Text('Tiket & Pesanan'),
                      style: TextButton.styleFrom(
                        foregroundColor: mutedTextColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    TextButton.icon(
                      onPressed: onProfileTap,
                      icon: const Icon(Icons.person_outline, size: 17),
                      label: const Text('Profil'),
                      style: TextButton.styleFrom(
                        foregroundColor: mutedTextColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ],
                  if (isAuthenticated) ...[
                    const SizedBox(width: 10),
                    const RoleSwitcherButton(),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: onLogoutTap,
                      icon: const Icon(Icons.logout, size: 16),
                      label: const Text('Keluar'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ivoryColor,
                        side: const BorderSide(color: borderColor),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: onAuthTap,
                      icon: const Icon(Icons.login, size: 16),
                      label: const Text('Masuk / Daftar'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ] else ...[
                  if (isAuthenticated) ...[
                    const RoleSwitcherButton(),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Tiket & Pesanan Saya',
                      onPressed: onDashboardTap,
                      icon: const Icon(
                        Icons.confirmation_number_outlined,
                        color: ivoryColor,
                        size: 21,
                      ),
                    ),
                  ] else
                    TextButton(
                      onPressed: onAuthTap,
                      style: TextButton.styleFrom(
                        foregroundColor: goldColor,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: const Text('Masuk'),
                    ),
                  IconButton(
                    tooltip: 'Menu',
                    onPressed: () => _openMobileMenu(context),
                    icon: const Icon(
                      Icons.menu,
                      color: ivoryColor,
                      size: 22,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
