import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentinel/l10n/l10n.dart';
import 'package:sentinel/screens/apps_screen.dart';
import 'package:sentinel/screens/home_screen.dart';
import 'package:sentinel/screens/links_screen.dart';
import 'package:sentinel/screens/main_shell.dart';
import 'package:sentinel/screens/vault_screen.dart';
import 'package:sentinel/services/apps/stalkerware_ioc.dart';
import 'package:sentinel/theme/app_theme.dart';
import 'package:sentinel/widgets/app_icon.dart';

import 'support/design_fakes.dart';
import 'support/l10n.dart';

// Fluidité : onglets construits à leur première visite, liste des
// applications construite à la demande, icônes décodées à la taille
// affichée.

// Une image PNG de 1x1 pixel.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGA'
  'hKmMIQAAAABJRU5ErkJggg==',
);

Finder _built(Type type) => find.byType(type, skipOffstage: false);

Future<void> _shell(WidgetTester tester, {int index = 0}) async {
  final dir = Directory.systemTemp.createTempSync('fluidite');
  addTearDown(() => dir.deleteSync(recursive: true));
  fakeAndroid(dir);
  // Téléphone de 412 × 914 dp.
  tester.view.physicalSize = const Size(412, 914);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('fr'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: MainShell(initialIndex: index),
    ),
  );
  await settleAsync(tester);
}

void main() {
  setUpAll(StalkerwareIoc.load);

  testWidgets('démarrage : Applications et Coffre pas encore construits', (
    tester,
  ) async {
    await _shell(tester);
    expect(_built(HomeScreen), findsOneWidget);
    // Liens écoute les partages dès le lancement.
    expect(_built(LinksScreen), findsOneWidget);
    expect(_built(AppsScreen), findsNothing);
    expect(_built(VaultScreen), findsNothing);
  });

  testWidgets('un onglet ouvert reste construit (état gardé)', (tester) async {
    await _shell(tester);
    await tester.tap(find.text(fr.navApps));
    await settleAsync(tester);
    expect(_built(AppsScreen), findsOneWidget);
    await tester.tap(find.text(fr.navHome));
    await settleAsync(tester);
    expect(_built(AppsScreen), findsOneWidget);
  });

  testWidgets('démarrage sur un autre onglet : accueil construit plus tard', (
    tester,
  ) async {
    await _shell(tester, index: 1);
    expect(_built(AppsScreen), findsOneWidget);
    expect(_built(HomeScreen), findsNothing);
    await tester.tap(find.text(fr.navHome));
    await settleAsync(tester);
    expect(_built(HomeScreen), findsOneWidget);
  });

  testWidgets('liste des applications construite à la demande', (tester) async {
    await _shell(tester, index: 1);
    await tester.tap(find.text(fr.appsStartScan));
    await settleAsync(tester);
    final list = tester.widget<ListView>(
      find.descendant(
        of: find.byType(AppsScreen),
        matching: find.byType(ListView),
      ),
    );
    expect(list.childrenDelegate, isA<SliverChildBuilderDelegate>());
    expect(find.text('Lampe Torche Pro'), findsOneWidget);
  });

  testWidgets('icône décodée à la taille affichée (densité comprise)', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(home: Center(child: AppIcon.bytes(_png, size: 40))),
    );
    final image = tester.widget<Image>(find.byType(Image));
    final provider = image.image;
    expect(provider, isA<ResizeImage>());
    expect((provider as ResizeImage).width, 105); // 40 × 2,625
  });
}
