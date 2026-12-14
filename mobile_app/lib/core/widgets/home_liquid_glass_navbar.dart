import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'nav_items.dart';

/// Exact Figma `navbar_design_1` (node 785:3022):
/// width 293, height 64, radius 200, backdrop-blur 28, gradient rgba(217,217,217,0.2)->transparent,
/// 1px solid white border, active bubble `bundar` #ffffff63 (55x50, radius 40),
/// and the 5 exact Figma SVG assets.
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
        padding: const EdgeInsets.only(bottom: 24),
        child: Center(
          heightFactor: 1,
          child: Container(
            width: 293,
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
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(200),
                    border: Border.all(color: Colors.white, width: 1),
                    gradient: const LinearGradient(
                      begin: Alignment(0.06, -1.0),
                      end: Alignment(-0.06, 1.0),
                      colors: [
                        Color(0x33D9D9D9),
                        Color(0x00FFFFFF),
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
                                  ? const Color(0x63FFFFFF)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(40),
                            ),
                            child: SvgPicture.asset(
                              item.figmaSvgAsset,
                              width: item.figmaWidth,
                              height: item.figmaHeight,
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
    );
  }
}
