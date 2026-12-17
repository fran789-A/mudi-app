import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mudi_app/core/storage/local_repository.dart';
import 'package:mudi_app/main.dart';

void main() {
  testWidgets('MudiApp renders tickets screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final repo = await LocalRepository.create();

    await tester.pumpWidget(MudiApp(repo: repo));
    await tester.pumpAndSettle();

    expect(find.text('MUDI · Tickets y Cotizaciones'), findsOneWidget);
    expect(find.text('Nueva cotización'), findsOneWidget);
  });
}
