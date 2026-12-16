import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/app.dart';

void main() {
  testWidgets('the app boots to the landing page', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NovelistApp()));
    await tester.pumpAndSettle();
    expect(find.text('Novelist'), findsOneWidget);
  });
}
