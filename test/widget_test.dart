import 'package:flutter_test/flutter_test.dart';
import 'package:molly_master_breeder/main.dart';

void main() {
  testWidgets('App loads home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MollyMasterBreederApp());
    expect(find.text('Molly Master Breeder'), findsOneWidget);
  });
}
