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
}
