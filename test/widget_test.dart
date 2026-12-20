import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mudi_app/core/storage/local_repository.dart';
import 'package:mudi_app/main.dart';

void main() {
  testWidgets('MudiApp renders tickets screen, navigates to Marca MUDI, and adds catalog preset', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final repo = await LocalRepository.create();

    await tester.pumpWidget(MudiApp(repo: repo));
    await tester.pumpAndSettle();

    expect(find.text('Tickets y Cotizaciones'), findsOneWidget);
    expect(find.text('Nueva cotización'), findsOneWidget);

    // Navegar a Marca MUDI con AnimatedSwitcher
    await tester.tap(find.text('Marca MUDI'));
    await tester.pumpAndSettle();

    expect(find.text('Identidad y datos que aparecen en sus PDFs'), findsOneWidget);
    expect(find.text('VISTA PREVIA'), findsOneWidget);

    // Regresar a Tickets y abrir editor
    await tester.tap(find.text('Tickets'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nueva cotización'));
    await tester.pumpAndSettle();

    expect(find.text('INFORMACIÓN DEL CLIENTE'), findsOneWidget);
    expect(find.text('Paquete MUDI (\$450)'), findsOneWidget);

    // Pulsar preset Paquete MUDI ($450) y verificar concepto y total con IVA 16% ($522.00)
    await tester.tap(find.text('Paquete MUDI (\$450)'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Paquete MUDI · Formateo de PC'),
      findsOneWidget,
    );
    expect(find.text('\$522.00'), findsOneWidget);
  });
}
