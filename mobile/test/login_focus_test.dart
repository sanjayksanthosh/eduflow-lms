import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:asquare_campus_mobile/core/api_client.dart';
import 'package:asquare_campus_mobile/core/theme.dart';
import 'package:asquare_campus_mobile/screens/login_screen.dart';
import 'package:asquare_campus_mobile/viewmodels/auth_view_model.dart';

void main() {
  testWidgets('password field receives focus while email is focused', (
    tester,
  ) async {
    final authViewModel = AuthViewModel(ApiClient());
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthViewModel>.value(
        value: authViewModel,
        child: MaterialApp(theme: AppTheme.light, home: const LoginScreen()),
      ),
    );
    await tester.pump();

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));

    await tester.tap(fields.at(0));
    await tester.pump();
    await tester.enterText(fields.at(0), 'admin@asquare-campus.app');
    await tester.pump();

    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).at(0))
          .focusNode
          .hasFocus,
      isTrue,
    );

    await tester.tap(fields.at(1));
    await tester.pump();

    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).at(1))
          .focusNode
          .hasFocus,
      isTrue,
    );
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).at(0))
          .focusNode
          .hasFocus,
      isFalse,
    );
  });
}
