import 'package:adsscope/theme/app_theme.dart';
import 'package:adsscope/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppDashboardSkeleton and AppListSkeleton render cleanly',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const Scaffold(body: AppDashboardSkeleton()),
      ),
    );
    expect(find.byType(AppSkeletonBox), findsWidgets);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(body: AppListSkeleton(itemCount: 3)),
        ),
      ),
    );
    expect(find.byType(AppSkeletonBox), findsNWidgets(3));
  });
}
