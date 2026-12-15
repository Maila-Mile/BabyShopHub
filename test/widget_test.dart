// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:babyshophub/main.dart';

void main() {
  testWidgets('App builds', (tester) async {
    await tester.pumpWidget(const BabyShopHubApp());
    expect(find.byType(BabyShopHubApp), findsOneWidget);
  });
}