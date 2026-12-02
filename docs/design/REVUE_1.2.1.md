# Revue design de Sentinel 1.2.1 (avant publication)

Date : 2 décembre 2026. Objet : relire le design et l'interface de tous les écrans avant de construire et publier la 1.2.1. Aucun fichier de code n'a été modifié.

## Suivi

Les numéros 1 à 10 sont ceux du résumé donné avec la revue (les 10 points les plus importants).

| Résumé | Point de la revue | État |
|---|---|---|
| 1 | H1 Arabe : alignements | Corrigé dans la 1.2.1 |
| 2 | H2 Score faible illisible (et M1 « sur 100 ») | Corrigé dans la 1.2.1 |
| 3 | H3 Score rogné à 200 % | Corrigé dans la 1.2.1 |
| 4 | H4 Titres TalkBack | Corrigé dans la 1.2.1 |
| 5 | H5 Ordre du résultat QR | Corrigé dans la 1.2.1 (l'ordre ; les puces Wi-Fi restent à unifier) |
| 6 | M2 Raison coupée (Applications) | Corrigé dans la 1.2.1 |
| 7 | M3 Présentation | **Reporté à la 1.3.0** |
| 8 | M4 Lignes de liste incohérentes | **Reporté à la 1.3.0** |
| 9 | M5 Retours visuels pendant une action | **Reporté à la 1.3.0** |
| 10 | M6 Fluidité (liste, icônes, onglets) | Corrigé dans la 1.2.1 (Liens reste construit dès le lancement pour les partages) |
| – | M7, M8, B1 à B6 | Non planifiés |

## Méthode

- Lecture du code de tous les écrans et des composants communs (`lib/screens`, `lib/widgets`, `lib/theme`).
- 66 captures neuves de la 1.2.1, faites par le banc `test/design/screens_capture_test.dart` (Pixel 8, page entière de 2400 dp, variantes français clair, français sombre, arabe clair). Elles ont été écrites hors du dépôt, dans un dossier temporaire ; pour les refaire :
  `$env:SENTINEL_CAPTURE="C:\chemin"; $env:SENTINEL_CAPTURE_TALL="1"; $env:SENTINEL_CAPTURE_SCALE="1"; flutter test test/design`
  Les noms de capture cités plus bas (ex. `coffre-verrouille_ar-clair`) sont ceux de ce banc ; `docs/design/apres/` contient les mêmes écrans en 1.1.x.
- Limites : le banc ne sait pas agrandir la police ni afficher un score faible. Les points « police agrandie » et « score faible » viennent donc de la lecture du code, avec un calcul de contraste WCAG.

## Ce qui va bien (à garder)

- Identité Sidi Bou nette et tenue : fond chaux, un seul bleu, arche du score, arche des verdicts, séparateurs fins, pas de cartes.
- Système de design en place : jetons (`tokens.dart`) respectés partout, couleurs uniquement via `AppColors`, styles des boutons dans le thème.
- Verdicts lisibles sans la couleur : icône, mot et couleur (`StatusBadge`, `VerdictHeader`).
- Animations sobres qui respectent « Supprimer les animations » (`AppMotion.of`).
- Thème sombre cohérent ; textes courants au niveau AA (`test/theme_test.dart`).

## Skills Flutter cités

`theming` (couleurs, thème, jetons), `layout` (disposition, RTL, hiérarchie), `responsive` (tailles d'écran, police agrandie), `accessibility` (TalkBack, contraste, cibles), `animation` (transitions, retours visuels), `optimization` (fluidité, mémoire).

---

## Priorité haute (à corriger avant de publier)

### H1. Arabe : boutons du mauvais côté (alignements non directionnels)

- **Preuve** : 12 `Alignment.centerLeft` / `centerRight` au lieu de versions qui suivent le sens de lecture :
  `lib/screens/vault/unlock_view.dart:214` et `:228`, `lib/screens/vault/recovery_key_view.dart:122` et `:145`, `lib/screens/vault/vault_item_screen.dart:428`, `lib/screens/app_detail_screen.dart:160`, `lib/screens/app_report_screen.dart:195` et `:203`, `lib/screens/audit_summary_screen.dart:30`, `lib/widgets/app_analysis_section.dart:71`, `lib/widgets/blocklist_sections.dart:183` et `:327`.
  Capture `coffre-verrouille_ar-clair` : « فتح الخزنة » (Ouvrir) reste à droite, c'est-à-dire au *début* de la ligne en arabe, et « هل نسيت كلمة المرور؟ » (mot de passe oublié) reste à gauche : c'est l'inverse de la version française.
- **Recommandation** : `AlignmentDirectional.centerStart` à la place de `centerLeft`, `AlignmentDirectional.centerEnd` à la place de `centerRight`. Ajouter une règle au guide (`docs/DESIGN.md`) : jamais `Alignment.*Left/Right` dans les écrans.
- **Skill** : layout.

### H2. Score faible : chiffre illisible sur l'arche

- **Preuve** : `lib/widgets/score_arch.dart:84`. Le chiffre occupe le bas de l'arche, de 28 à environ 138 dp sur 300, soit 9 % à 46 % de la hauteur. Il ne passe en couleur « sur fond plein » qu'à partir de 45. Entre 10 et 44, la ligne de remplissage coupe donc le chiffre : le bas des chiffres est posé sur le rouge, en couleur encre. Contraste encre sur rouge : environ 2,7:1 en clair et 2,1:1 en sombre (rouge clair `#FF7A88` sous un texte presque blanc). C'est justement le cas le plus important : un téléphone exposé.
- **Recommandation** : dessiner le chiffre deux fois, en couleur `encre` puis en couleur `textOn(color)`, la seconde découpée (`ClipRect` + `Align(heightFactor:)`) à la hauteur du remplissage. Le chiffre change alors de couleur exactement à la ligne. Ajouter une capture « score 30 » au banc, en clair et en sombre.
- **Skill** : theming + accessibility.

### H3. Police agrandie : le chiffre du score est coupé sans erreur

- **Preuve** : `lib/widgets/score_arch.dart:17` (arche fixe de 220 × 300) et `:107` (chiffre de 72, multiplié par la taille de police du système). À 200 %, « 100 » fait environ 250 dp de large dans 220 dp. Le `Positioned` n'a ni `left` ni `right` et le `ClipRRect` cache ce qui dépasse : le chiffre est rogné, et aucun test de débordement ne le voit.
- **Recommandation** : limiter l'agrandissement du seul chiffre (`MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3)`), car il est déjà très grand, ou l'envelopper dans un `FittedBox(fit: BoxFit.scaleDown)` de la largeur de l'arche. Laisser « sur 100 » s'agrandir normalement. Ajouter un test à 200 % avec le score 100.
- **Skill** : responsive + accessibility.

### H4. TalkBack : titres d'écrans et de sections non annoncés comme titres

- **Preuve** : seuls 4 endroits déclarent `header: true` dans toute l'app (`section_header.dart:28` et `:71`, `status_badge.dart:95`, `vault_screen.dart:153`). 23 titres d'écrans poussés sont de simples `Text` de taille `titreSecondaire`, par exemple `settings_screen.dart:190`, `qr_result_screen.dart:145`, `firewall_screen.dart:258`, `weekly_report_screen.dart:63`, `text_page.dart:53`, `onboarding_screen.dart:138`, `vault/password_health_screen.dart:123`. 12 intertitres sont aussi des `Text` de taille `section` (Pare-feu, Bilan…). TalkBack ne peut donc pas sauter de titre en titre sur ces écrans.
- **Recommandation** : utiliser `PageHeader(secondary: true)` et `SectionHeader` partout. On gagne en même temps une seule source pour la taille, la graisse et l'espacement des titres.
- **Skill** : accessibility.

### H5. Résultat d'un QR code : le verdict arrive après les détails techniques

- **Preuve** : `lib/screens/qr_result_screen.dart:155-172` : titre, puis contenu brut, puis détails (réseau, sécurité, mot de passe), et seulement ensuite le verdict. Capture `qr-wifi_ar-clair` : « خطر » (Danger) n'apparaît qu'au milieu de l'écran. Dans l'onglet Liens, au contraire, le verdict vient en premier. Les conseils Wi-Fi sont des puces `'· '` en texte gris (`qr_result_screen.dart:606`) alors que les raisons d'un lien ont l'icône du verdict et des traits fins.
- **Recommandation** : verdict juste sous le titre, puis le bouton d'action, puis un bloc « Détails » (contenu brut et champs). Afficher les conseils Wi-Fi comme les raisons de `VerdictSection` (icône et traits fins).
- **Skill** : layout.

---

## Priorité moyenne

### M1. « sur 100 » sous le niveau AA sur l'arche ocre

- **Preuve** : `score_arch.dart:115`. Le texte prend la couleur sur fond plein à 80 % d'opacité. Sur l'ocre clair `#8A6100` (score de 45 à 69), cela donne environ 4,2:1, sous le 4,5:1 demandé pour ce texte de 14 dp. Ce texte et le message d'analyse (`:38-41`) n'ont pas de taille de jeton (14 par défaut, hors échelle).
- **Recommandation** : opacité pleine, et `fontSize: AppText.detail` ou `corps`. Remplacer aussi `bottom: 28` (lignes 38 et 100) par un jeton.
- **Skill** : theming.

### M2. Applications : la raison d'une app à risque est coupée

- **Preuve** : `lib/screens/apps_screen.dart:422` (`subtitleMaxLines: 2`). Capture `applications_fr-clair` : « Combinaison typique des applications qui volent les compt… » pour la seule app « Élevé ».
- **Recommandation** : pas de limite de lignes pour les niveaux Élevé et Modéré (la raison est l'information clé) ; garder 2 lignes pour Faible et Système.
- **Skill** : layout.

### M3. Présentation : peu engageante et points de pagination invisibles

- **Preuve** : `lib/screens/onboarding_screen.dart:175-180` : points de 8 dp en couleur `ligne` sur `chaux` (contraste d'environ 1,1:1), sans annonce TalkBack de la page. Capture `presentation_fr-clair` : 5 phrases grises sans repère, puis un grand vide jusqu'au bouton ; pas de bouton « Passer ».
- **Recommandation** : une ligne par fonction avec son icône (comme `ListRow`, sans appui), l'illustration `SidiBouIllustration` à la place de la petite arche, points inactifs en `discret` et `Semantics(label: "Page 1 sur 3")`, bouton texte « Passer » en haut, du côté de fin de ligne.
- **Skill** : layout + accessibility.

### M4. Lignes de liste : quatre styles pour le même rôle

- **Preuve** :
  - Réglages : la ligne « Notification du bilan » est un `SwitchListTile` (titre de 15, sous-titre `discret`) alors que les autres lignes utilisent `ListRow` (titre de 16, sous-titre `secondaire`) : `settings_screen.dart:293-305`, visible sur `reglages_fr-clair`.
  - Liens : titres des lignes QR en bleu, sans chevron (`links_screen.dart:503`, `:511`, `:519`) ; partout ailleurs, titre en encre et chevron.
  - Accueil : la ligne Wi-Fi s'ouvre au toucher mais affiche un badge sans chevron (`wifi_section.dart:54-55`).
  - Applications : bloc logiciel espion fait main avec `InkWell` (`apps_screen.dart:343`).
  - Couleur des icônes de ligne : bleu (Accueil, Coffre), gris (Réglages), vert (Wi-Fi, pare-feu).
- **Recommandation** : `ListRow` partout, avec une variante interrupteur (`trailing: Switch` et `MergeSemantics`). Une règle simple : icône de ligne bleue ; la couleur d'un statut passe uniquement par le badge. Chevron sur toute ligne qui ouvre un écran ou une feuille.
- **Skill** : theming + layout.

### M5. Retours visuels pendant une action

- **Preuve** : `ListRow` n'a pas d'état désactivé (`list_row.dart:44`) : pendant un scan QR ou la lecture d'une image, les lignes restent bleues et ont l'air actives (`links_screen.dart:503-519`). Le bouton « Activer » de la protection automatique se grise sans indicateur (`links_screen.dart:603`). Le verdict d'un lien apparaît d'un coup et pousse le contenu.
- **Recommandation** : paramètre `enabled` dans `ListRow` (couleurs `discret`) ; `busy` avec un petit cercle sur le bouton « Activer », comme `PrimaryButton` ; `AnimatedSize` et fondu `AppMotion.moyen` à l'arrivée du verdict.
- **Skill** : animation + theming.

### M6. Fluidité : liste des applications et onglets construits d'avance

- **Preuve** : `apps_screen.dart:175` : `ListView(children: …)` construit toutes les lignes (souvent 150 à 300 apps avec le système) à chaque changement, par exemple l'interrupteur « Afficher les applications système ». `app_icon.dart:37` : `Image.memory` sans `cacheWidth`, donc chaque icône est décodée en pleine taille pour 40 dp. `main_shell.dart:41` et `:97` : l'`IndexedStack` construit les 4 onglets dès le démarrage (Coffre, Liens et pare-feu interrogés au lancement).
- **Recommandation** : `ListView.builder` (ou `CustomScrollView` + `SliverList`) avec l'en-tête en premiers éléments ; `cacheWidth: (size * devicePixelRatio).round()` ; ne construire un onglet qu'à sa première visite (liste de booléens « déjà visité »).
- **Skill** : optimization.

### M7. Liens : la note du bas prend de la place en permanence

- **Preuve** : `links_screen.dart:353-361` : la phrase « La vérification se fait sur votre téléphone… » est fixée hors de la liste. Avec la police à 200 % et le clavier ouvert, elle prend 4 lignes ou plus sur l'espace du champ et du verdict.
- **Recommandation** : la placer à la fin de la liste, sous la protection automatique, ou sous le champ en une seule ligne discrète.
- **Skill** : responsive.

### M8. Pare-feu : page très longue, ordre à revoir

- **Preuve** : capture `pare-feu_fr-clair` (environ 1 700 dp). « Analyser une application » est coincé entre les compteurs et les listes. Les mêmes compteurs sont gris dans le Pare-feu (`_CountRow`, `firewall_screen.dart:332`) et en encre dans le Bilan (`bilan_fr-sombre`).
- **Recommandation** : ordre état, puis listes de blocage, puis liste blanche, puis compteurs (repliables après 3 lignes), puis analyse d'une app. Même style de compteur dans les deux écrans.
- **Skill** : layout.

---

## Priorité basse

| # | Constat | Preuve | Recommandation | Skill |
|---|---|---|---|---|
| B1 | Style d'`AppBar` recopié alors que `appBarTheme` existe déjà | 15 fichiers, ex. `settings_screen.dart:175`, `qr_result_screen.dart:130` | Supprimer les recopies, garder le thème | theming |
| B2 | En sombre, les teintes à 10-12 % (arche du verdict, badges, fond de l'arche) se voient à peine sur le bleu nuit | `status_badge.dart:41` et `:107`, capture `liens-dangereux_fr-sombre` | Jeton d'opacité par thème (environ 0,12 en clair, 0,2 en sombre) | theming |
| B3 | Onglet Liens : même icône actif et inactif | `main_shell.dart:122-123` | Variante pleine ou `add_link` pour l'état actif | theming |
| B4 | Valeurs hors jetons : points de 8 dp, trait de 2, `bottom: 28`, arche de 220 × 300 | `onboarding_screen.dart:175`, `score_arch.dart:17` et `:38` | Ajouter `AppSize.dot`, `AppSize.scoreArch` | theming |
| B5 | « Effacer » apparaît et disparaît : « Vérifier » saute | `links_screen.dart:423` | Garder la place (`Visibility(maintainSize: true)`) ou une icône ✕ dans le champ | layout |
| B6 | L'effet d'appui des lignes s'arrête à la marge de page au lieu d'aller jusqu'aux bords | `list_row.dart:44` (`InkWell` dans la marge) | Marge horizontale négative ou `InkWell` au niveau de la liste, avec la marge à l'intérieur | layout |

## Ordre de travail conseillé

1. H1 (RTL) et H4 (titres TalkBack) : changements mécaniques, sans risque visuel.
2. H2, H3 et M1 : l'arche du score, en un seul passage, avec des captures « score 30 » et « 200 % ».
3. H5, M2, M4 : hiérarchie et cohérence des lignes.
4. M3, M5, M7, M8 : présentation, retours visuels, pages longues.
5. M6 puis les points bas.

Après chaque lot : `flutter analyze`, `flutter test`, puis captures fr-clair, fr-sombre et ar-clair à comparer avec `docs/design/apres/`.
