import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:storage_analysis/storage_analysis.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('getPlatformVersion test', (WidgetTester tester) async {
    final String? version = await StorageAnalysis.getPlatformVersion();
    expect(version?.isNotEmpty, true);
  });

  testWidgets('getStorageSpace test', (WidgetTester tester) async {
    final StorageSpace space = await StorageAnalysis.getStorageSpace();
    expect(space.totalBytes, greaterThanOrEqualTo(0));
    expect(space.availableBytes, greaterThanOrEqualTo(0));
    expect(space.totalFormatted.isNotEmpty, true);
  });

  testWidgets('getDrives test', (WidgetTester tester) async {
    final List<StorageDrive> drives = await StorageAnalysis.getDrives();
    expect(drives, isNotNull);
  });
}
