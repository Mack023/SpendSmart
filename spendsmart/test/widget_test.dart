import 'package:flutter_test/flutter_test.dart';

import 'package:spendsmart/main.dart';

void main() {
  testWidgets('shows login screen on launch', (tester) async {
    await tester.pumpWidget(const SpendSmartApp());

    expect(find.text('Log In'), findsWidgets);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
