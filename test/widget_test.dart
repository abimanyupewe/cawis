import 'package:cawis/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('splash renders logo', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: CawisApp()));
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
  });
}
