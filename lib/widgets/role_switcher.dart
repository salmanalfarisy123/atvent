import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_colors.dart';
import '../models/app_models.dart';
import '../services/app_repository.dart';

class RoleSwitcherButton extends StatelessWidget {
  const RoleSwitcherButton({super.key});

  bool get _hasSession {
    try {
      return Supabase.instance.client.auth.currentSession != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppRepository.instance;
    return AnimatedBuilder(
      animation: repo,
      builder: (context, _) {
        final active = repo.activeRole;
        final isDemo = repo.demoRoleOverride != null;
        final isGuest = !_hasSession && !isDemo;

        return PopupMenuButton<String>(
          tooltip: 'Mode Aktor (Demo)',
          color: surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: borderColor),
          ),
          onSelected: (value) {
            if (value == 'real') {
              repo.setDemoRole(null);
            } else {
              repo.setDemoRole(UserRole.fromString(value));
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem<String>(
              enabled: false,
              child: Text(
                'COBA MODE AKTOR',
                style: TextStyle(
                  color: subtleTextColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ),
            _roleMenuItem(UserRole.admin, !isGuest && active == UserRole.admin),
            _roleMenuItem(
              UserRole.partner,
              !isGuest && active == UserRole.partner,
            ),
            _roleMenuItem(UserRole.buyer, !isGuest && active == UserRole.buyer),
            if (isDemo) ...[
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'real',
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 16,
                      color: mutedTextColor,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      repo.currentUserProfile != null
                          ? 'Kembali ke Akun (${repo.currentUserProfile!.role.label})'
                          : 'Kembali ke Mode Tamu',
                      style: const TextStyle(
                        color: ivoryColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: goldColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: goldColor.withValues(alpha: 0.45)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.swap_horiz,
                  color: goldColor,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  isGuest ? 'Demo Aktor' : active.label,
                  style: const TextStyle(
                    color: goldColor,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: goldColor,
                  size: 16,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  PopupMenuItem<String> _roleMenuItem(UserRole role, bool selected) {
    IconData icon;
    switch (role) {
      case UserRole.admin:
        icon = Icons.admin_panel_settings_outlined;
      case UserRole.partner:
        icon = Icons.storefront_outlined;
      case UserRole.buyer:
        icon = Icons.confirmation_number_outlined;
    }

    return PopupMenuItem<String>(
      value: role.value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 17,
            color: selected ? goldColor : mutedTextColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              role.label,
              style: TextStyle(
                color: selected ? goldColor : ivoryColor,
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          if (selected) const Icon(Icons.check, size: 15, color: goldColor),
        ],
      ),
    );
  }
}
