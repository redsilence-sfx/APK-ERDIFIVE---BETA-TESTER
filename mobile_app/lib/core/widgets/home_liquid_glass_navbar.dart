import 'dart:ui';
import 'package:flutter/material.dart';
import 'nav_items.dart';

/// Frosted iOS Liquid Glass floating bottom dock matching the exact Figma colors,
/// sheer gradient (0x33D9D9D9 -> 0x00FFFFFF), shadow, active bubble (0x61FFFFFF),
/// and the 5 exact exported Figma PNG icons.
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

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 200);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 0, 26, 22),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 332),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(200),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 56,
                    offset: Offset(0, 24),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(200),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(200),
                      border: Border.all(
                        color: const Color(0x85FFFFFF),
                        width: 1.0,
                      ),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x52D9D9D9),
                          Color(0x22FFFFFF),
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
                              width: 55,
                              height: 50,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? const Color(0x61FFFFFF)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(40),
                              ),
                              child: Image.asset(
                                item.figmaAsset,
                                width: index == 0 ? 27 : 25,
                                height: index == 0 ? 27 : 25,
                                fit: BoxFit.contain,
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
