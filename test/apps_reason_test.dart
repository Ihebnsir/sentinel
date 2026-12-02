import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentinel/l10n/l10n.dart';
import 'package:sentinel/screens/main_shell.dart';
import 'package:sentinel/services/apps/stalkerware_ioc.dart';
import 'package:sentinel/theme/app_theme.dart';
import 'package:sentinel/widgets/ui.dart';

import 'support/design_fakes.dart';

// Onglet Applications : la raison du risque s'affiche en entier (aucun
// « … »), en français et en arabe, sur un petit écran.

void main() {
  setUpAll(() async {
    await loadRealFonts();
    await StalkerwareIoc.load();
  });

  for (final code in ['fr', 'ar']) {
    testWidgets('raison du risque jamais coupée ($code)', (tester) async {
      final dir = Directory.systemTemp.createTempSync('apps');
      addTearDown(() => dir.deleteSync(recursive: true));
      fakeAndroid(dir);
      // Petit téléphone (360 dp), écran haut : toute la liste visible.
      tester.view.physicalSize = const Size(360, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final locale = Locale(code);
      final l = lookupAppLocalizations(locale);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: const MainShell(initialIndex: 1),
        ),
      );
      await settleAsync(tester);
      await tester.tap(find.text(l.appsStartScan));
      await settleAsync(tester);

      // L'app à risque élevé des données d'exemple est bien là.
      expect(find.text('Lampe Torche Pro'), findsOneWidget);
      // Les noms d'apps restent sur une ligne (voulu) ; les autres
      // textes, dont les raisons, ne sont jamais coupés.
      final cut = [
        for (final p in tester.renderObjectList<RenderParagraph>(
          find.byType(RichText),
        ))
          if (p.maxLines != 1 && p.didExceedMaxLines) p.text.toPlainText(),
      ];
      expect(cut, isEmpty);
      // Aucune limite de lignes sur la raison (sous-titre de chaque app).
      final rows = tester.widgetList<ListRow>(find.byType(ListRow));
      expect(rows.where((r) => r.subtitleMaxLines != null), isEmpty);
    });
  }
}
