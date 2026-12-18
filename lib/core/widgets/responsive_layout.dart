import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

class NavigationItem {
  final String label;
  final IconData icon;
  final Widget screen;

  const NavigationItem({
    required this.label,
    required this.icon,
    required this.screen,
  });
}

/// Masaüstü (Windows/macOS) ve yatay geniş ekranlar için kaydırılabilir NavigationRail,
/// Mobil (Android/iOS) için NavigationBar sunan duyarlı (responsive) ana iskelet bileşeni.
/// Madde 6: Yatay telefon (844x390), kısa pencere (650x420) ve 2x metin ölçeğinde
/// tüm gezinme hedeflerinin (FAQ ve Egzersizler dahil) kesilmeden erişilebilir kalmasını sağlar.
class ResponsiveLayout extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationItem> items;
  final Widget? floatingOverlay;

  const ResponsiveLayout({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.items,
    this.floatingOverlay,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= AppSizes.mobileBreakpoint;
        final isShortHeight = constraints.maxHeight < 520;
        final isExtended =
            constraints.maxWidth >= AppSizes.desktopBreakpoint && !isShortHeight;

        if (isDesktop) {
          return Scaffold(
            body: Stack(
              children: [
                Row(
                  children: [
                    // Kaydırılabilir yan menü: kısa pencerelerde ve 2x metinde FAQ asla kesilmez!
                    Material(
                      color: AppColors.surface,
                      child: SingleChildScrollView(
                        key: const Key('desktop_navigation_rail_scroll'),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: NavigationRail(
                              backgroundColor: AppColors.surface,
                              selectedIndex: currentIndex,
                              onDestinationSelected: onDestinationSelected,
                              extended: isExtended,
                              minWidth: isShortHeight ? 64 : 72,
                              labelType: isExtended
                                  ? NavigationRailLabelType.none
                                  : NavigationRailLabelType.all,
                              leading: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical:
                                      isShortHeight ? AppSizes.p8 : AppSizes.p16,
                                  horizontal: AppSizes.p8,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(AppSizes.p8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(
                                          AppSizes.radiusSm,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.local_fire_department_rounded,
                                        color: Colors.black,
                                        size: 20,
                                      ),
                                    ),
                                    if (isExtended) ...[
                                      const SizedBox(width: AppSizes.p12),
                                      const Text(
                                        'HAMBRO',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.2,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              selectedIconTheme: const IconThemeData(
                                color: AppColors.primary,
                              ),
                              unselectedIconTheme: const IconThemeData(
                                color: AppColors.textSecondary,
                              ),
                              selectedLabelTextStyle: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              unselectedLabelTextStyle: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                              destinations: items
                                  .map(
                                    (item) => NavigationRailDestination(
                                      icon: Icon(item.icon),
                                      label: Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                    Expanded(
                      child: IndexedStack(
                        index: currentIndex,
                        children: items.map((item) => item.screen).toList(),
                      ),
                    ),
                  ],
                ),
                ?floatingOverlay,
              ],
            ),
          );
        }

        // Mobil Görünüm: 6 hedefi dar ve 2x metin ekranlarda da taşmadan gösterir
        return Scaffold(
          body: Stack(
            children: [
              IndexedStack(
                index: currentIndex,
                children: items.map((item) => item.screen).toList(),
              ),
              ?floatingOverlay,
            ],
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            child: NavigationBar(
              backgroundColor: AppColors.surface,
              indicatorColor: AppColors.primary.withValues(alpha: 0.2),
              labelBehavior:
                  NavigationDestinationLabelBehavior.onlyShowSelected,
              selectedIndex: currentIndex,
              onDestinationSelected: onDestinationSelected,
              destinations: items
                  .map(
                    (item) => NavigationDestination(
                      icon: Icon(item.icon, color: AppColors.textSecondary),
                      selectedIcon: Icon(item.icon, color: AppColors.primary),
                      label: item.label,
                      tooltip: item.label,
                    ),
                  )
                  .toList(),
            ),
          ),
        );
      },
    );
  }
}
