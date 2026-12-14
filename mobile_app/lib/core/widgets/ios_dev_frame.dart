import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Wraps the app in a live iPhone bezel when running Flutter Web in debug mode
/// on a desktop browser. Completely bypassed on mobile devices and release APK.
class IosDevFrame extends StatelessWidget {
  final Widget child;

  const IosDevFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || !kDebugMode) return child;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) return child;

        const phoneW = 393.0;
        const phoneH = 852.0;
        final scale = ((constraints.maxHeight - 48) / phoneH).clamp(0.65, 1.0);

        return ColoredBox(
          color: const Color(0xFF070809),
          child: Center(
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: phoneW + 24,
                height: phoneH + 24,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF141518),
                  borderRadius: BorderRadius.circular(56),
                  border: Border.all(
                    color: const Color(0xFF2C2E35),
                    width: 2.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x99000000),
                      blurRadius: 40,
                      offset: Offset(0, 18),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(44),
                  child: Stack(
                    children: [
                      MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                          size: const Size(phoneW, phoneH),
                          padding: const EdgeInsets.only(top: 48, bottom: 20),
                          viewPadding:
                              const EdgeInsets.only(top: 48, bottom: 20),
                        ),
                        child: SizedBox(
                          width: phoneW,
                          height: phoneH,
                          child: child,
                        ),
                      ),
                      // Dynamic Island
                      Positioned(
                        top: 12,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            width: 118,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.navCapsule,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                      // Home indicator bar
                      Positioned(
                        bottom: 8,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            width: 128,
                            height: 4.5,
                            decoration: BoxDecoration(
                              color: AppColors.textPrimary.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
