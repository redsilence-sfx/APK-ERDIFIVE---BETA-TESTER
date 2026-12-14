import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solar_icons/solar_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'nav_items.dart';

class CurvedArcTriggerButton extends StatelessWidget {
  final VoidCallback onPressed;

  const CurvedArcTriggerButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(right: 20, bottom: 20),
        child: Semantics(
          button: true,
          label: 'Buka menu navigasi lengkung',
          child: Material(
            color: AppColors.navCapsule,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.arcLavender, width: 1.5),
            ),
            child: InkWell(
              onTap: onPressed,
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 56,
                height: 56,
                child: Icon(
                  SolarIconsBold.widget_2,
                  color: AppColors.arcLavender,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CurvedArcOverlay extends StatefulWidget {
  final List<NavDestination> items;
  final int currentIndex;
  final String roleLabel;
  final ValueChanged<int> onSelect;
  final VoidCallback onClose;

  const CurvedArcOverlay({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.roleLabel,
    required this.onSelect,
    required this.onClose,
  });

  @override
  State<CurvedArcOverlay> createState() => _CurvedArcOverlayState();
}

class _CurvedArcOverlayState extends State<CurvedArcOverlay> {
  late int _focusedIndex;

  @override
  void initState() {
    super.initState();
    _focusedIndex = widget.currentIndex.clamp(0, widget.items.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
      },
      child: Focus(
        autofocus: true,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
              color: AppColors.bgCanvas.withValues(alpha: 0.92),
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;
                    final center = Offset(w + w * 0.28, h * 0.50);
                    final radius = math.min(w * 0.85, h * 0.42);
                    final count = widget.items.length;

                    return Stack(
                      children: [
                        // Subtle radial arc track
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _RadialArcPainter(
                              center: center,
                              radius: radius,
                            ),
                          ),
                        ),
                        // Header top-left
                        Positioned(
                          left: 24,
                          top: 20,
                          right: 24,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Navigasi', style: AppTypography.headlineMd),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Mode Lengkung (${widget.roleLabel})',
                                    style: AppTypography.bodySm,
                                  ),
                                ],
                              ),
                              IconButton(
                                tooltip: 'Tutup navigasi',
                                onPressed: widget.onClose,
                                style: IconButton.styleFrom(
                                  backgroundColor: AppColors.surfaceCard,
                                  minimumSize: const Size(44, 44),
                                  side: const BorderSide(
                                    color: AppColors.borderHairline,
                                  ),
                                ),
                                icon: const Icon(
                                  SolarIconsOutline.closeCircle,
                                  color: AppColors.textPrimary,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Menu items along the right-anchored radial curve
                        ...List.generate(count, (index) {
                          final t = count == 1 ? 0.5 : index / (count - 1);
                          // Angle from -42 deg to +42 deg facing left from center
                          final angle = math.pi + (-0.68 + t * 1.36);
                          final px = center.dx + radius * math.cos(angle);
                          final py = center.dy + radius * math.sin(angle);
                          final isSelected = index == _focusedIndex;
                          final item = widget.items[index];

                          return Positioned(
                            left: (px - (isSelected ? 112 : 84)).clamp(16.0, w - 160),
                            top: (py - 26).clamp(92.0, h - 140),
                            child: Semantics(
                              button: true,
                              selected: isSelected,
                              label: item.label,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () {
                                  setState(() => _focusedIndex = index);
                                  widget.onSelect(index);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isSelected ? 20 : 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.arcLavender
                                        : AppColors.surfaceCard,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.arcLavender
                                          : AppColors.borderHairline,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isSelected
                                            ? item.boldIcon
                                            : item.outlineIcon,
                                        size: 20,
                                        color: isSelected
                                            ? AppColors.onPrimary
                                            : AppColors.textPrimary,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        item.label,
                                        style: AppTypography.labelMd.copyWith(
                                          color: isSelected
                                              ? AppColors.onPrimary
                                              : AppColors.textPrimary,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                        // Bottom primary action pill
                        Positioned(
                          left: 24,
                          right: 24,
                          bottom: 24,
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.arcLavender,
                                foregroundColor: AppColors.onPrimary,
                              ),
                              onPressed: () => widget.onSelect(_focusedIndex),
                              child: Text(
                                'Buka ${widget.items[_focusedIndex].label}',
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
  }
}

class _RadialArcPainter extends CustomPainter {
  final Offset center;
  final double radius;

  const _RadialArcPainter({required this.center, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final trackPaint = Paint()
      ..color = AppColors.borderNav
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi - 0.85,
      1.7,
      false,
      trackPaint,
    );

    final accentPaint = Paint()
      ..color = AppColors.arcLavender.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi - 0.22,
      0.44,
      false,
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RadialArcPainter oldDelegate) =>
      oldDelegate.center != center || oldDelegate.radius != radius;
}
