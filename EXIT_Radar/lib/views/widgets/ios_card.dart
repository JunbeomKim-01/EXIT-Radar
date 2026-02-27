import 'package:flutter/material.dart';

import '../../core/responsive.dart';
import '../../core/theme.dart';

class IosCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final BoxBorder? border;
  final double? radius;

  const IosCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.color,
    this.border,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    final rad = radius ?? r.radiusM;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: padding ?? EdgeInsets.all(r.c(r.vs(0.045), 14, 18)),
        decoration: BoxDecoration(
          color: color ?? iosCard,
          borderRadius: BorderRadius.circular(rad),
          border: border ?? Border.all(color: Colors.black.withOpacity(0.05), width: 0.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: r.c(r.vs(0.03), 10, 14),
              offset: Offset(0, r.c(r.vs(0.006), 1.5, 3)),
            )
          ],
        ),
        child: child,
      ),
    );
  }
}
