import 'package:flutter/material.dart';
import 'package:flutter_application_1/constants/global_variables.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final double? borderRadius;
  final double? elevation;
  final Color? shadowColor;
  final Border? border;

  const CustomCard({
    Key? key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderRadius,
    this.elevation,
    this.shadowColor,
    this.border,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor ?? GlobalVariables.cardColor,
        borderRadius: BorderRadius.circular(borderRadius ?? GlobalVariables.borderRadius),
        boxShadow: [
          BoxShadow(
            color: shadowColor ?? GlobalVariables.shadowColor,
            blurRadius: elevation ?? 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: border,
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(GlobalVariables.cardPadding),
        child: child,
      ),
    );
  }
} 