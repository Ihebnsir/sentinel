import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/installed_app.dart';
import '../theme/app_colors.dart';

/// L'icône d'une app, aux coins légèrement arrondis.
class AppIcon extends StatelessWidget {
  const AppIcon({super.key, required InstalledApp this.app, required this.size})
    : bytes = null;

  /// Icône PNG brute (écran « Accès sensibles »).
  const AppIcon.bytes(this.bytes, {super.key, required this.size}) : app = null;

  final InstalledApp? app;
  final Uint8List? bytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = app?.icon ?? bytes;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.2),
      child: icon == null
          // Pas d'icône reçue : un carré neutre avec un pictogramme.
          ? Container(
              width: size,
              height: size,
              color: context.colors.ligne,
              child: Icon(
                Icons.android,
                size: size * 0.6,
                color: context.colors.discret,
              ),
            )
          // gaplessPlayback : pas de clignotement quand la liste se recharge.
          : Image.memory(
              icon,
              width: size,
              height: size,
              // Décodée à la taille affichée, pas en pleine résolution :
              // moins de mémoire et de travail pour une longue liste.
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                  .round(),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              // Décorative : le nom de l'app est toujours écrit à côté.
              excludeFromSemantics: true,
            ),
    );
  }
}
