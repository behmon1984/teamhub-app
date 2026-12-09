import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/ui/l10n.dart';
import 'package:teamhub_app/ui/missing_api_url.dart';

void main() {
  for (final locale in [englishLocale, persianLocale]) {
    testWidgets('names the missing build flag ($locale)', (tester) async {
      await tester.pumpWidget(MissingApiUrlApp(locale: locale));
      await tester.pumpAndSettle();
      expect(find.textContaining('TEAMHUB_API_URL'), findsOneWidget);
    });
  }
}
