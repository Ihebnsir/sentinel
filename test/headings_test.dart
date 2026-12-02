import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentinel/l10n/l10n.dart';
import 'package:sentinel/screens/firewall_screen.dart';
import 'package:sentinel/screens/onboarding_screen.dart';
import 'package:sentinel/screens/privacy_policy_screen.dart';
import 'package:sentinel/screens/qr_result_screen.dart';
import 'package:sentinel/screens/settings_screen.dart';
import 'package:sentinel/screens/weekly_report_screen.dart';
import 'package:sentinel/services/phishing/known_brands.dart';
import 'package:sentinel/theme/app_theme.dart';

import 'support/design_fakes.dart';

// TalkBack : titres d'écrans et intertitres annoncés comme titres
// (navigation de titre en titre).

/// Vrai si [text] est annoncé comme titre.
bool _isHeader(WidgetTester tester, String text) {
  final node = tester.getSemantics(find.text(text).first);
  return node.getSemanticsData().flagsCollection.isHeader;
}

Future<AppLocalizations> _show(WidgetTester tester, Widget screen) async {
  final dir = Directory.systemTemp.createTempSync('titres');
  addTearDown(() => dir.deleteSync(recursive: true));
  fakeAndroid(dir);
  tester.view.physicalSize = const Size(412, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('fr'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: screen,
    ),
  );
  await settleAsync(tester);
  return lookupAppLocalizations(const Locale('fr'));
}

void main() {
  setUpAll(loadKnownBrands);

  test('tout titre en gras du code est déclaré comme titre', () {
    // Text en gras de taille titre, section ou accroche : Semantics(header).
    final sizes = RegExp(
      r'fontSize: AppText\.(titreSecondaire|section|accroche|titre)\b',
    );
    final missing = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File ||
          !file.path.endsWith('.dart') ||
          file.path.contains('l10n') ||
          // Thème (style des dialogues) et verdict (titre via MergeSemantics).
          file.path.contains(
            '${Platform.pathSeparator}theme${Platform.pathSeparator}',
          ) ||
          file.path.endsWith('status_badge.dart')) {
        continue;
      }
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (!sizes.hasMatch(lines[i])) continue;
        final style = lines.skip(i).take(4).join('\n');
        if (!style.contains('FontWeight.w600')) continue;
        // Exceptions : groupes de la clé de récupération, nom du Wi-Fi
        // sous un QR code, verdict (déjà dans VerdictHeader).
        final before = lines.sublist(i < 12 ? 0 : i - 12, i).join('\n');
        if (style.contains('letterSpacing') ||
            before.contains('_ssid.text') ||
            before.contains('header: true')) {
          continue;
        }
        missing.add('${file.path}:${i + 1}');
      }
    }
    expect(missing, isEmpty);
  });

  testWidgets('réglages : titre de l\'écran', (tester) async {
    final handle = tester.ensureSemantics();
    final l = await _show(tester, const SettingsScreen());
    expect(_isHeader(tester, l.settingsTitle), isTrue);
    handle.dispose();
  });

  testWidgets('pare-feu : titre et intertitres', (tester) async {
    final handle = tester.ensureSemantics();
    final l = await _show(tester, const FirewallScreen());
    expect(_isHeader(tester, l.firewallTitle), isTrue);
    expect(_isHeader(tester, l.firewallSinceActivation), isTrue);
    expect(_isHeader(tester, l.analysisSectionTitle), isTrue);
    handle.dispose();
  });

  testWidgets('bilan : titre et sections', (tester) async {
    final handle = tester.ensureSemantics();
    final l = await _show(tester, const WeeklyReportScreen());
    expect(_isHeader(tester, l.weeklyTitle), isTrue);
    expect(_isHeader(tester, l.navLinks), isTrue);
    handle.dispose();
  });

  testWidgets('résultat QR : titre de l\'écran', (tester) async {
    final handle = tester.ensureSemantics();
    final l = await _show(
      tester,
      const QrResultScreen(raw: 'WIFI:T:nopass;S:Gare;;'),
    );
    expect(_isHeader(tester, l.qrResultTitle), isTrue);
    handle.dispose();
  });

  testWidgets('politique de confidentialité : titre et sections', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final l = await _show(tester, const PrivacyPolicyScreen());
    expect(_isHeader(tester, l.settingsPrivacy), isTrue);
    handle.dispose();
  });

  testWidgets('présentation : titre de la page', (tester) async {
    final handle = tester.ensureSemantics();
    final l = await _show(tester, OnboardingScreen(onDone: () {}));
    expect(_isHeader(tester, l.onboarding1Title), isTrue);
    handle.dispose();
  });
}
