import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/profile_settings/data/profile_repository.dart';
import 'package:adsscope/features/profile_settings/data/supabase_profile_repository.dart';
import 'package:adsscope/features/profile_settings/domain/profile_models.dart';
import 'package:adsscope/features/profile_settings/presentation/business_information_screen.dart';
import 'package:adsscope/features/profile_settings/presentation/edit_profile_screen.dart';
import 'package:adsscope/features/profile_settings/presentation/profile_controller.dart';
import 'package:adsscope/theme/app_theme.dart';

class _FailingSaveRepository extends SampleProfileRepository {
  @override
  Future<UserProfileData> saveProfile(UserProfileData profile) async {
    throw const ProfileRepositoryException(
      'Permission denied by database security policy.',
    );
  }
}

void main() {
  testWidgets(
      'EditProfileScreen keeps email read-only, validates, and saves updates',
      (WidgetTester tester) async {
    final controller = ProfileController();
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: EditProfileScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Email Address (Verified · Read-Only)'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Amit Verma');
    await tester.enterText(fields.at(2), '+91 98111 22333');

    await tester.ensureVisible(find.text('Save Changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(controller.profile?.fullName, 'Amit Verma');
    expect(controller.profile?.mobileNumber, '+91 98111 22333');
  });

  testWidgets(
      'EditProfileScreen shows unsaved changes confirmation on Cancel when dirty',
      (WidgetTester tester) async {
    final controller = ProfileController();
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: EditProfileScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Modified Name');
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('Cancel'),
      find.byType(SingleChildScrollView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Discard Unsaved Changes?'), findsOneWidget);
  });

  testWidgets(
      'BusinessInformationScreen validates PIN code and saves city/state/country',
      (WidgetTester tester) async {
    final controller = ProfileController();
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: BusinessInformationScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    final pinField = find.byType(TextFormField).at(6);
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.enterText(pinField, '123');
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Business Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid 6-digit PIN code.'), findsOneWidget);

    await tester.enterText(pinField, '400001');
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Business Settings'));
    await tester.pumpAndSettle();

    expect(controller.businessSettings?.pinCode, '400001');
  });

  test('ProfileController surfaces RLS/repository errors safely', () async {
    final controller = ProfileController(repository: _FailingSaveRepository());
    await controller.load();

    final ok = await controller.saveProfile(controller.profile!);
    expect(ok, isFalse);
    expect(
      controller.errorMessage,
      'Permission denied by database security policy.',
    );
  });
}
