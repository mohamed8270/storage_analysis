import 'package:flutter_test/flutter_test.dart';
import 'package:storage_analysis_example/main.dart';

void main() {
  testWidgets('Renders storage analysis example dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const StorageAnalysisExampleApp());
    expect(find.text('Storage Analysis'), findsOneWidget);
  });
}
