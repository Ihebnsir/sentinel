import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentinel/theme/app_colors.dart';
import 'package:sentinel/theme/app_theme.dart';
import 'package:sentinel/widgets/score_arch.dart';

import 'support/l10n.dart';

// L'arche du score : chiffre et « sur 100 » lisibles pour tous les
// scores (contraste AA), et jamais rognés avec la police agrandie.

const _aa = 4.5; // WCAG AA, texte courant

void main() {
  group('contraste du texte, scores 0 à 100', () {
    for (final (nom, c) in [
      ('clair', AppColors.light),
      ('sombre', AppColors.dark),
    ]) {
      test('thème $nom', () {
        final faibles = <String>[];
        for (var score = 0; score <= 100; score++) {
          final a = ScoreArch.colorsFor(c, score);
          final plein = contrastRatio(a.onFill, a.fill);
          final vide = contrastRatio(a.onEmpty, a.empty);
          if (plein < _aa) faibles.add('$score plein $plein');
          if (vide < _aa) faibles.add('$score vide $vide');
        }
        expect(faibles, isEmpty);
      });
    }

    test('message de l\'arche vide lisible (clair et sombre)', () {
      for (final c in [AppColors.light, AppColors.dark]) {
        final fond = ScoreArch.colorsFor(c, 100).empty;
        expect(contrastRatio(c.encre, fond), greaterThanOrEqualTo(_aa));
      }
    });
  });

  testWidgets(
    'score bas : le texte change de couleur à la ligne de remplissage',
    (tester) async {
      await tester.pumpWidget(
        testApp(
          theme: AppTheme.dark,
          home: const Scaffold(body: Center(child: ScoreArch(score: 30))),
        ),
      );
      await tester.pumpAndSettle();
      // Un seul chiffre, peint par un ShaderMask à deux couleurs.
      expect(
        find.ancestor(of: find.text('30'), matching: find.byType(ShaderMask)),
        findsOneWidget,
      );
    },
  );

  group('police agrandie à 200 %', () {
    for (final score in [100, 30, 8]) {
      testWidgets('« $score » et « sur 100 » tiennent dans l\'arche', (
        tester,
      ) async {
        await tester.pumpWidget(
          testApp(
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: Scaffold(
                body: Center(child: ScoreArch(score: score)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final arche = tester.getRect(find.byType(ScoreArch));
        for (final texte in ['$score', fr.commonOutOf100]) {
          final r = tester.getRect(find.text(texte));
          expect(r.left, greaterThanOrEqualTo(arche.left), reason: texte);
          expect(r.right, lessThanOrEqualTo(arche.right), reason: texte);
          expect(r.top, greaterThanOrEqualTo(arche.top), reason: texte);
          expect(r.bottom, lessThanOrEqualTo(arche.bottom), reason: texte);
        }
      });
    }

    testWidgets('arche vide : le message passe à la ligne sans déborder', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(
              body: Center(child: ScoreArch.empty(message: fr.homeAnalyzing)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final arche = tester.getRect(find.byType(ScoreArch));
      final r = tester.getRect(find.text(fr.homeAnalyzing));
      expect(r.left, greaterThanOrEqualTo(arche.left));
      expect(r.right, lessThanOrEqualTo(arche.right));
    });
  });
}
