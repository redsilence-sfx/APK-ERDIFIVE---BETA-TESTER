import 'dart:ui';
import 'package:flutter/material.dart';

class FrostedGlassBox extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final double blurSigma;
  final Gradient? gradient;
  final Color? color;
  final Color borderColor;
  final double borderWidth;
  final List<BoxShadow>? boxShadow;

  const FrostedGlassBox({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding,
    this.width,
    this.height,
    this.blurSigma = 20,
    this.gradient,
    this.color,
    this.borderColor = const Color(0x88FFFFFF),
    this.borderWidth = 1.1,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: boxShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: gradient == null ? color : null,
              gradient: gradient ??
                  const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0x90FFFFFF),
                      Color(0x45E6F6FA),
                      Color(0x1EFFFFFF),
                    ],
                  ),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
