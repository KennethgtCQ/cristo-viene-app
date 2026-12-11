import 'package:cv_app/ui/auth/widgets/encabezado_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/core/widgets/app_bottom_nav.dart';
import 'package:cv_app/core/constants/app_icons.dart';
import 'package:cv_app/ui/biblia/widgets/lectura_capitulo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cv_app/data/services/biblia/biblia_service.dart';

void main() {
  testWidgets(
    'Solo Android nativo amplía las barras',
    (tester) async {
      final android =
          !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.claro(null),
          home: Scaffold(
            appBar: AppBar(title: const Text('Inicio')),
            bottomNavigationBar: AppBottomNav(
              items: const [
                AppBottomNavItem(icono: AppIcons.navInicio, etiqueta: 'Inicio'),
              ],
              indiceActual: 0,
              onSeleccion: (_) {},
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(AppBar)).height, android ? 72 : 56);
      expect(
        tester.getSize(find.byType(AppBottomNav)).height,
        android ? 88 : 57,
      );
    },
    variant: TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('El enlace responde al puntero y al teclado con un subrayado', (
    tester,
  ) async {
    var pulsaciones = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro(null),
        home: Scaffold(
          body: Center(
            child: EnlaceAuth(
              texto: 'Crear cuenta',
              onTap: () => pulsaciones++,
            ),
          ),
        ),
      ),
    );
    final enlace = find.text('Crear cuenta');
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(enlace));
    await tester.pumpAndSettle();
    TextDecoration? decoracion() =>
        DefaultTextStyle.of(tester.element(enlace)).style.decoration;
    expect(decoracion(), TextDecoration.underline);
    await mouse.removePointer();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(decoracion(), TextDecoration.underline);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(pulsaciones, 1);
  });

  testWidgets('Los versículos fluyen en una línea y conservan sus acciones', (
    tester,
  ) async {
    final claves = <int, GlobalKey>{};
    int? seleccionado;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.oscuro(null),
        home: Scaffold(
          body: LecturaCapitulo(
            versiculos: const [
              Verso(numero: 1, etiqueta: '1', texto: 'Al principio.'),
              Verso(numero: 2, etiqueta: '2', texto: 'Y la luz.'),
            ],
            colores: const {2: 'amarillo'},
            claveDe: (n) => claves.putIfAbsent(n, GlobalKey.new),
            onTap: (v) => seleccionado = v.numero,
          ),
        ),
      ),
    );
    final uno = tester.getRect(find.byKey(claves[1]!));
    final dos = tester.getRect(find.byKey(claves[2]!));
    expect(dos.top, closeTo(uno.top, 1));
    expect(dos.left, greaterThan(uno.right));
    await tester.tapAt(Offset(dos.right + 18, dos.center.dy));
    expect(seleccionado, 2);
    await tester.tap(find.byKey(claves[1]!));
    expect(seleccionado, 1);
    final texto = tester.widget<Text>(
      find.byWidgetPredicate((w) => w is Text && w.textSpan != null),
    );
    final ultimo = (texto.textSpan! as TextSpan).children!.last as TextSpan;
    expect(ultimo.style!.backgroundColor, Colors.amber.withAlpha(65));
  });

  testWidgets('La barra respeta los bordes y el área de gestos del sistema', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    int? seleccionado;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro(null),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            padding: EdgeInsets.only(bottom: 34),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            bottomNavigationBar: AppBottomNav(
              items: const [
                AppBottomNavItem(icono: AppIcons.navInicio, etiqueta: 'Inicio'),
                AppBottomNavItem(
                  icono: AppIcons.navEventos,
                  etiqueta: 'Eventos',
                ),
                AppBottomNavItem(
                  icono: AppIcons.navPredicas,
                  etiqueta: 'Prédicas',
                ),
                AppBottomNavItem(
                  icono: AppIcons.navMinisterios,
                  etiqueta: 'Ministerios',
                ),
                AppBottomNavItem(icono: AppIcons.navMas, etiqueta: 'Más'),
              ],
              indiceActual: 0,
              onSeleccion: (indice) => seleccionado = indice,
            ),
          ),
        ),
      ),
    );
    final barra = tester.getRect(find.byType(AppBottomNav));
    final botones = find.descendant(
      of: find.byType(AppBottomNav),
      matching: find.byType(InkWell),
    );
    expect(tester.getRect(botones.first).left, barra.left + 16);
    expect(tester.getRect(botones.last).right, barra.right - 16);
    expect(tester.getRect(botones.last).bottom, barra.bottom - 34);
    final etiquetas = ['Inicio', 'Eventos', 'Prédicas', 'Ministerios', 'Más'];
    for (final (indice, etiqueta) in etiquetas.indexed) {
      final texto = find.text(etiqueta);
      expect(texto, findsOneWidget);
      expect(
        tester.getRect(texto).center.dy,
        greaterThan(tester.getRect(botones.at(indice)).center.dy),
      );
      await tester.tap(texto);
      expect(seleccionado, indice);
    }
    expect(tester.takeException(), isNull);
  });
}
