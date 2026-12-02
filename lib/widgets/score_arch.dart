import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import 'ui.dart';

/// Couleurs de l'arche pour un score : partie remplie, partie vide
/// (teinte opaque) et texte posé sur chacune.
typedef ScoreArchColors = ({
  Color fill,
  Color empty,
  Color onFill,
  Color onEmpty,
});

/// L'arche du score : elle se remplit de bas en haut selon le score (0 à 100).
class ScoreArch extends StatelessWidget {
  const ScoreArch({super.key, required this.score}) : message = null;

  /// Arche vide avec un message à la place du chiffre (pendant l'analyse).
  const ScoreArch.empty({super.key, required String this.message}) : score = 0;

  final int score;
  final String? message;

  // Espace sous le chiffre, en bas de l'arche.
  static const _bottom = AppSpace.xl + AppSpace.xs;

  /// Couleur selon le niveau de sécurité.
  static Color colorFor(AppColors c, int score) {
    if (score >= 70) return c.bleu;
    if (score >= 45) return c.ocre;
    return c.rommen;
  }

  /// Couleurs pour [score]. Le texte prend [onFill] sur la partie
  /// remplie et [onEmpty] sur la partie vide (contraste AA testé).
  static ScoreArchColors colorsFor(AppColors c, int score) {
    final fill = colorFor(c, score);
    return (
      fill: fill,
      empty: Color.alphaBlend(fill.withValues(alpha: 0.12), c.chaux),
      onFill: c.textOn(fill),
      onEmpty: c.encre,
    );
  }

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    if (message != null) {
      final c = context.colors;
      // liveRegion : TalkBack annonce « Analyse en cours » sans toucher.
      return Semantics(
        liveRegion: true,
        child: _frame(
          background: colorsFor(c, 100).empty,
          children: [
            // left/right : un long message passe à la ligne, sans être rogné.
            Positioned(
              left: AppSpace.lg,
              right: AppSpace.lg,
              bottom: _bottom,
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: AppText.corps, color: c.encre),
              ),
            ),
          ],
        ),
      );
    }

    // Une seule phrase pour TalkBack, avec le score final et non le
    // chiffre animé : « Score de sécurité : 80 sur 100 ».
    return Semantics(
      label: context.l10n.scoreSemantics(score),
      liveRegion: true,
      excludeSemantics: true,
      // L'arche apparaît en fondu, puis se remplit de bas en haut.
      // « Supprimer les animations » actif : tout est affiché d'un coup.
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: AppMotion.of(context, AppMotion.lent),
        curve: AppMotion.entree,
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
        ),
        child: _fill(context, colorsFor(context.colors, score)),
      ),
    );
  }

  /// Partie remplie et chiffre, animés de 0 jusqu'au score.
  Widget _fill(BuildContext context, ScoreArchColors colors) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score.toDouble()),
      duration: AppMotion.of(context, AppMotion.score),
      curve: AppMotion.entree,
      builder: (context, value, _) {
        final level = value / 100;
        return _frame(
          background: colors.empty,
          children: [
            // Partie remplie : sa hauteur suit la valeur animée.
            FractionallySizedBox(
              heightFactor: level,
              widthFactor: 1,
              child: ColoredBox(color: colors.fill),
            ),
            // Le texte change de couleur exactement à la ligne de
            // remplissage : lisible quel que soit le score.
            Positioned.fill(
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    colors.onFill,
                    colors.onFill,
                    colors.onEmpty,
                    colors.onEmpty,
                  ],
                  stops: [0, level, level, 1],
                ).createShader(bounds),
                child: _ScoreLabel(value: value.round()),
              ),
            ),
          ],
        );
      },
    );
  }

  /// La forme de l'arche : fond coloré, haut arrondi, contenu empilé.
  Widget _frame({required Color background, required List<Widget> children}) {
    // ClipRRect découpe le haut en demi-cercle (rayon = moitié de la largeur).
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppSize.scoreArchWidth / 2),
      ),
      child: Container(
        width: AppSize.scoreArchWidth,
        height: AppSize.scoreArchHeight,
        color: background,
        // Stack empile les widgets les uns sur les autres.
        child: Stack(alignment: Alignment.bottomCenter, children: children),
      ),
    );
  }
}

/// Le chiffre et « sur 100 », en bas de l'arche. Peints par le
/// ShaderMask (la couleur du texte ici ne compte pas).
class _ScoreLabel extends StatelessWidget {
  const _ScoreLabel({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.encre;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.lg,
        ScoreArch._bottom,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        // Police agrandie : le bloc rapetisse pour tenir dans l'arche,
        // au lieu d'être rogné (« 100 » à 200 % compris).
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$value',
                style: TextStyle(
                  fontSize: AppText.score,
                  fontWeight: FontWeight.w300,
                  color: color,
                ),
              ),
              Text(
                context.l10n.commonOutOf100,
                style: TextStyle(fontSize: AppText.corps, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
