import 'package:dsw60362/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Sign In screen renders required elements and validates email', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Sign in'), findsNWidgets(2));
    expect(find.text('Email or User Name'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forget Password ?'), findsOneWidget);
    expect(find.text('Or sign in With'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'invalid-email');
    await tester.tap(find.text('Sign in').last);
    await tester.pump();

    expect(find.text('Invalid email'), findsOneWidget);
  });

  testWidgets('Navigates between Sign In and Sign Up screens', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Email or User Name'), findsOneWidget);
  });
}
