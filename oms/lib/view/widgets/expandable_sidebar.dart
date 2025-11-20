import 'package:flutter/material.dart';

class ExpandableSidebar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;
  final String role;

  const ExpandableSidebar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.role,
  });

  @override
  State<ExpandableSidebar> createState() => _ExpandableSidebarState();
}

class _ExpandableSidebarState extends State<ExpandableSidebar> {
  bool _isHovered = false;

  double get _sidebarWidth => _isHovered ? 260 : 80;

  @override
  Widget build(BuildContext context) {
    final bool isExpanded = _isHovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: _sidebarWidth,
        color: Theme.of(context).cardColor,
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            // ─── Logo + App Name ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Image.asset(
                    "assets/logos/officediary_logo.png",
                    width: 40,
                    height: 40,
                  ),
                  if (isExpanded)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Office Diary",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              "Free Plan",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ─── Menu Items ────────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: _buildMenuItems(context, isExpanded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> getSidebarItems({
    required String role,
    required Color selectedColor,
    required Color unselectedColor,
  }) {
    final items = [
      {
        "label": "Dashboard",
        "icon": "assets/logos/homePage.png",
        "iconSize": 24.0,
      },
      {
        "label": "Projects",
        "icon": "assets/logos/taskPage.png",
        "iconSize": 24.0,
      },
      {
        "label": "Teams",
        "icon": "assets/logos/employeePage.png",
        "iconSize": 30.0,
      },
    ];

    if (role == 'admin' ||
        role == 'ceo' ||
        role == 'product manager' ||
        role == 'general manager') {
      items.add({
        "label": "Employees",
        "icon": "assets/logos/employeePage.png",
        "iconSize": 30.0,
      });
    }

    items.add({
      "label": "Profile",
      "icon": "assets/logos/profilePage.png",
      "iconSize": 24.0,
    });

    return items;
  }

  List<Widget> _buildMenuItems(BuildContext context, bool isExpanded) {
    final selectedColor = Theme.of(context).colorScheme.primary;
    final unselectedColor = Colors.grey[700];

    final sidebarItems = getSidebarItems(
      role: widget.role,
      selectedColor: selectedColor,
      unselectedColor: unselectedColor!,
    );

    return List.generate(sidebarItems.length, (i) {
      final item = sidebarItems[i];
      final bool selected = widget.currentIndex == i;

      return InkWell(
        onTap: () => widget.onTap(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? Colors.black.withValues(alpha: 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Image.asset(
                item["icon"],
                width: item["iconSize"],
                height: item["iconSize"],
                color: selected ? selectedColor : unselectedColor,
              ),
              if (isExpanded) ...[
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    item["label"],
                    style: TextStyle(
                      fontSize: 15,
                      color: selected ? selectedColor : unselectedColor,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}
