import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentinel/l10n/l10n.dart';
import 'package:sentinel/screens/vault/unlock_view.dart';
import 'package:sentinel/theme/app_theme.dart';

import 'support/design_fakes.dart';

// Coffre verrouillé : « Ouvrir » est en fin de ligne et « Mot de passe
// oublié » en début de ligne, dans le sens de lecture de chaque langue
// (à droite et à gauche en français, l'inverse en arabe).

Future<AppLocalizations> _pumpUnlock(WidgetTester tester, Locale locale) async {
  final dir = Directory.systemTemp.createTempSync('rtl');
  addTearDown(() => dir.deleteSync(recursive: true));
  fakeAndroid(dir);
  final session = await sampleVault(tester, dir);
  session.lock();
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: Scaffold(
        body: UnlockView(session: session, onForgotPassword: () {}),
      ),
    ),
  );
  await settleAsync(tester);
  return lookupAppLocalizations(locale);
}

void main() {
  test('aucun alignement fixe gauche/droite dans lib/', () {
    // Gauche/droite ne suivent pas l'arabe : start/end à la place.
    final fixed = RegExp(
      r'Alignment\.(center|top|bottom)(Left|Right)|EdgeInsets\.only\((left|right)|TextAlign\.(left|right)',
    );
    final offenders = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            !file.path.contains('l10n') &&
            // bidi.dart choisit justement le côté selon la langue.
            !file.path.endsWith('bidi.dart'))
          for (final (i, line) in file.readAsLinesSync().indexed)
            if (fixed.hasMatch(line)) '${file.path}:${i + 1}',
    ];
    expect(offenders, isEmpty);
  });

  for (final (code, rtl) in [('fr', false), ('ar', true)]) {
    testWidgets('déverrouillage : boutons dans le sens de lecture ($code)', (
      tester,
    ) async {
      final l = await _pumpUnlock(tester, Locale(code));
      final width =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final open = tester.getRect(
        find.widgetWithText(FilledButton, l.vaultOpen),
      );
      final forgot = tester.getRect(
        find.widgetWithText(TextButton, l.vaultForgotPassword),
      );
      if (rtl) {
        // Arabe : « Ouvrir » à gauche (fin), « oublié » à droite (début).
        expect(open.center.dx, lessThan(width / 2));
        expect(forgot.center.dx, greaterThan(width / 2));
      } else {
        expect(open.center.dx, greaterThan(width / 2));
        expect(forgot.center.dx, lessThan(width / 2));
      }
    });
  }
}
