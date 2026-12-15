import 'dart:ui';
import 'package:flutter/material.dart';

/// Exact Figma Liquid Glass container (`bingkai blur`):
/// backdrop-blur 28px, linear gradient rgba(217,217,217,0.20) -> rgba(255,255,255,0),
/// optional 1px solid white border, and shadow 0 24 56 rgba(0,0,0,0.25).
class FrostedGlassBox extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final double blurSigma;
  final bool showBorder;

  const FrostedGlassBox({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.padding,
    this.width,
    this.height,
    this.blurSigma = 28,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 56,
            offset: Offset(0, 24),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              border: showBorder
                  ? Border.all(color: Colors.white, width: 1)
                  : null,
              gradient: const LinearGradient(
                begin: Alignment(0.14, -1.0),
                end: Alignment(-0.14, 1.0),
                colors: [
                  Color(0x33D9D9D9),
                  Color(0x00FFFFFF),
                ],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
