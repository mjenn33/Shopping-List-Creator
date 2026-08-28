import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list_creator/main.dart';

void main() {
  testWidgets('shopping-list screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const ShoppingListApp());

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('Bread'), findsOneWidget);
  });
}
