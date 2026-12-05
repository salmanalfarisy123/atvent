import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'role_switcher.dart';

class DashboardNavItem {
  final String label;
  final IconData icon;
  final int? badgeCount;

  const DashboardNavItem({
    required this.label,
    required this.icon,
    this.badgeCount,
  });
}

class DashboardShell extends StatelessWidget {
  final String portalLabel;
  final String userName;
  final String userSubtitle;
  final List<DashboardNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onLogout;
  final Widget body;

  const DashboardShell({
    super.key,
    required this.portalLabel,
    required this.userName,
    required this.userSubtitle,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.onLogout,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 880;

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: isWide
          ? null
          : Drawer(
              backgroundColor: surfaceColor,
              child: SafeArea(
                child: _buildSidebarContent(
                  context,
                  closeDrawerOnTap: true,
                ),
              ),
            ),
      appBar: isWide
          ? null
          : AppBar(
              title: Row(
                children: [
                  const Text(
                    'ATVENT',
                    style: TextStyle(
                      color: ivoryColor,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: goldColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      portalLabel.toUpperCase(),
                      style: const TextStyle(
                        color: goldColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
              actions: const [
                Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Center(child: RoleSwitcherButton()),
                ),
              ],
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(),
              ),
            ),
      body: isWide
          ? Row(
              children: [
                Container(
                  width: 256,
                  decoration: const BoxDecoration(
                    color: surfaceColor,
                    border: Border(right: BorderSide(color: borderColor)),
                  ),
                  child: SafeArea(
                    child: _buildSidebarContent(
                      context,
                      closeDrawerOnTap: false,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      _buildTopBar(),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ],
            )
          : body,
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: backgroundColor,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Row(
        children: [
          Text(
            items[selectedIndex].label,
            style: const TextStyle(
              color: ivoryColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          const RoleSwitcherButton(),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout, size: 16),
            label: const Text('Keluar'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarContent(
    BuildContext context, {
    required bool closeDrawerOnTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: goldColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: goldColor.withValues(alpha: 0.45)),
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
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.2,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: goldColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  portalLabel.toUpperCase(),
                  style: const TextStyle(
                    color: goldColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final selected = index == selectedIndex;

              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Material(
                  color: selected
                      ? goldColor.withValues(alpha: 0.14)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () {
                      onSelect(index);
                      if (closeDrawerOnTap) {
                        Navigator.pop(context);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9),
                        border: selected
                            ? Border.all(
                                color: goldColor.withValues(alpha: 0.45),
                              )
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            item.icon,
                            size: 19,
                            color: selected ? goldColor : mutedTextColor,
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              item.label,
                              style: TextStyle(
                                color: selected ? ivoryColor : mutedTextColor,
                                fontSize: 13.5,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          if (item.badgeCount != null && item.badgeCount! > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: goldColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${item.badgeCount}',
                                style: const TextStyle(
                                  color: backgroundColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ivoryColor,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                userSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: mutedTextColor,
                  fontSize: 12,
                ),
              ),
              if (closeDrawerOnTap) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      onLogout();
                    },
                    icon: const Icon(Icons.logout, size: 16),
                    label: const Text('Keluar'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
