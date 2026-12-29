import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'responsive_body.dart';
import 'two_column_grid.dart';

/// Content-shaped placeholder block that respects reduced-motion settings.
class AppSkeletonBox extends StatefulWidget {
  const AppSkeletonBox({
    super.key,
    required this.height,
    this.width = double.infinity,
    this.borderRadius = AppSpacing.radiusMd,
  });

  final double height;
  final double width;
  final double borderRadius;

  @override
  State<AppSkeletonBox> createState() => _AppSkeletonBoxState();
}

class _AppSkeletonBoxState extends State<AppSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final color = Color.lerp(
          AppColors.surface,
          AppColors.surfaceElevated,
          _controller.value,
        )!;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}

/// Skeleton matching the Adsscope Dashboard layout (header, 2x2 stats, channels).
class AppDashboardSkeleton extends StatelessWidget {
  const AppDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  AppSkeletonBox(
                    width: 44,
                    height: 44,
                    borderRadius: AppSpacing.radiusFull,
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSkeletonBox(width: 120, height: 14),
                        SizedBox(height: AppSpacing.xs),
                        AppSkeletonBox(width: 170, height: 18),
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  AppSkeletonBox(
                    width: 44,
                    height: 44,
                    borderRadius: AppSpacing.radiusFull,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const AppSkeletonBox(width: 96, height: 18),
              const SizedBox(height: AppSpacing.md),
              const TwoColumnGrid(
                children: [
                  AppSkeletonBox(height: 92, borderRadius: AppSpacing.radiusLg),
                  AppSkeletonBox(height: 92, borderRadius: AppSpacing.radiusLg),
                  AppSkeletonBox(height: 92, borderRadius: AppSpacing.radiusLg),
                  AppSkeletonBox(height: 92, borderRadius: AppSpacing.radiusLg),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const AppSkeletonBox(width: 150, height: 18),
              const SizedBox(height: AppSpacing.md),
              const AppSkeletonBox(height: 112, borderRadius: AppSpacing.radiusLg),
              const SizedBox(height: AppSpacing.md),
              const AppSkeletonBox(height: 112, borderRadius: AppSpacing.radiusLg),
            ],
          ),
        ),
      ],
    );
  }
}

/// Skeleton matching card-based list screens (Notifications, Activity, Rules).
class AppListSkeleton extends StatelessWidget {
  const AppListSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, _) => const AppSkeletonBox(
        height: 88,
        borderRadius: AppSpacing.radiusLg,
      ),
    );
  }
}
