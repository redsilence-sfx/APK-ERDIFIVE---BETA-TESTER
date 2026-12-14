import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import '../theme/app_colors.dart';
import 'nav_items.dart';

/// Frosted iOS Liquid Glass floating bottom dock matching the user's Figma Home design.
class HomeLiquidGlassNavbar extends StatelessWidget {
  final List<NavDestination> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const HomeLiquidGlassNavbar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  IconData _iconForSlot(int index, bool active) {
    switch (index) {
      case 0:
        return active ? SolarIconsBold.home2 : SolarIconsOutline.home2;
      case 1:
        return active ? SolarIconsBold.donut : SolarIconsOutline.donut;
      case 2:
        return active
            ? SolarIconsBold.layersMinimalistic
            : SolarIconsOutline.layersMinimalistic;
      case 3:
        return active ? SolarIconsBold.command : SolarIconsOutline.command;
      default:
        return active ? SolarIconsBold.userCircle : SolarIconsOutline.userCircle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 200);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 0, 26, 20),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(200),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x38000000),
                    blurRadius: 36,
                    offset: Offset(0, 16),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(200),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(200),
                      border: Border.all(
                        color: const Color(0x99FFFFFF),
                        width: 1.1,
                      ),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x88FFFFFF),
                          Color(0x52EAF4F8),
                        ],
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(items.length, (index) {
                        final item = items[index];
                        final isActive = index == currentIndex;

                        return Semantics(
                          button: true,
                          selected: isActive,
                          label: item.label,
                          child: InkWell(
                            onTap: () => onTap(index),
                            borderRadius: BorderRadius.circular(40),
                            child: AnimatedContainer(
                              duration: duration,
                              curve: Curves.easeOutCubic,
                              width: 54,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? const Color(0x9EFFFFFF)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(40),
                              ),
                              child: Icon(
                                _iconForSlot(index, isActive),
                                size: isActive ? 24 : 23,
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
