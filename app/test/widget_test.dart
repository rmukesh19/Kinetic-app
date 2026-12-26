import 'package:flutter_test/flutter_test.dart';
import 'package:kinetic_physio/main.dart';

void main() {
  testWidgets('App launches to polished auth-first SignInScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const KineticPhysioApp());
    await tester.pumpAndSettle();

    expect(find.text('kinetic.'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}
