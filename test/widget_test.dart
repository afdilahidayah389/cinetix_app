import 'package:flutter_test/flutter_test.dart';
import 'package:cinetix_app/main.dart';
import 'package:cinetix_app/screens/auth/login_page.dart';

void main() {
  testWidgets('CineTix App initial load test', (WidgetTester tester) async {
    await tester.pumpWidget(const CineTixApp(initialScreen: LoginPage()));
    expect(find.text('CINETIX'), findsOneWidget);
    expect(find.text('MASUK'), findsOneWidget);
  });
}
