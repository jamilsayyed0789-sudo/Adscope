import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Constrains page content width on wide Android tablets/foldables while
/// applying responsive horizontal padding on standard phones.
class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: Padding(
          padding: padding ?? AppSpacing.pagePadding(context),
          child: child,
        ),
      ),
    );
  }
}
