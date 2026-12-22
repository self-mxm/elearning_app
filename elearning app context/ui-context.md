# UI Context

Source : design system **FormaFlow** et 10 maquettes mobiles (Stitch). Les maquettes sont la référence visuelle ; en cas de doute, elles l'emportent sur ce fichier.

## Reference Design

Le dossier **`stitch_plateforme_e_learning_mobile/`**, à la racine du projet, contient les maquettes. Il est en lecture seule et **doit être consulté pour tout ce qui touche l'interface**, avant de construire ou de modifier un écran ou un composant.

- `formaflow_design_system.md` : le design system complet (couleurs, polices, espacements, rayons, mouvement, ton).
- Un dossier par écran, avec `screen.png` (la capture) et `code.html` (la maquette en HTML) :

|Écran|Dossier|
|---|---|
|Connexion et inscription|`connexion_et_inscription/`|
|Catalogue|`catalogue_des_cours/`|
|Fiche cours|`fiche_cours/`|
|Mon apprentissage|`mon_apprentissage/`|
|Lecteur de leçon|`lecteur_de_le_on/`|
|Édition de cours|`dition_de_cours/`|
|Espace instructeur|`espace_instructeur/`|
|Espace organisation|`espace_organisation/`|
|Profil et compte|`profil_et_compte/`|
|Notifications|`notifications_in_app/`|

Comment s'en servir :

- Regarder `screen.png` pour la mise en page, et lire `code.html` pour la structure, les espacements, les textes et les états.
- `code.html` est une maquette web (Tailwind). Ne pas la copier : la traduire en widgets Flutter qui utilisent le thème de l'app.
- Si une valeur de la maquette diffère du thème défini dans ce fichier, le thème fait foi : ne jamais écrire une couleur ou une taille en dur.
- `naimu_jjaman_learn_anything_digitally_004fa6.jpg/` est une image d'inspiration, pas une maquette d'écran.

## Theme

Application mobile en **français**, pensée en **sombre d'abord** : fonds vert olive très foncé, surfaces en couches tonales et un accent vert citron électrique pour l'action principale, la progression et l'élément actif. Toutes les maquettes sont en sombre. Le design system définit aussi un thème clair avec les mêmes rôles de couleur ; l'app suit le réglage du téléphone et le sombre est la version de référence.

La profondeur vient des **couches de couleur**, pas des ombres : fond de page, puis carte, puis éléments imbriqués, avec une bordure d'1 px pour les éléments inactifs.

## Colors

Tous les widgets utilisent ces rôles via `Theme.of(context).colorScheme` et une `ThemeExtension` pour les couleurs hors Material (accent, avertissement, succès). Aucune valeur hexadécimale dans un widget.

|Rôle|Jeton Flutter|Sombre|Clair|
|---|---|---|---|
|Fond de page|`colorScheme.surface`|`#13140A`|`#FBFAE8`|
|Carte|`colorScheme.surfaceContainer`|`#1F2015`|`#F0EFDD`|
|Élément imbriqué|`colorScheme.surfaceContainerHigh`|`#2A2B1F`|`#EAE9D7`|
|Survol / sélection forte|`colorScheme.surfaceContainerHighest`|`#35362A`|`#E4E3D2`|
|Texte principal|`colorScheme.onSurface`|`#E4E3D2`|`#1B1C12`|
|Texte atténué|`colorScheme.onSurfaceVariant`|`#C7C8AE`|`#464835`|
|Accent principal|`colorScheme.primary`|`#D9EE43`|`#596400`|
|Texte sur accent|`colorScheme.onPrimary`|`#1A1E00`|`#FFFFFF`|
|Bordure|`colorScheme.outlineVariant`|`#464835`|`#C7C8AE`|
|Erreur|`colorScheme.error`|`#FFB4AB`|`#BA1A1A`|
|Accent vif (extension)|`AppColors.accent`|`#DDF247`|`#DDF247`|
|Succès (extension)|`AppColors.success`|`#4ADE80`|`#4ADE80`|
|Avertissement (extension)|`AppColors.warning`|`#F59E0B`|`#F59E0B`|
|Fond d'avertissement|`AppColors.warningContainer`|`#3B2806`|`#3B2806`|

Sens des couleurs :

- **Vert citron** : action principale, filtre actif, barre de progression, onglet actif.
- **Vert (succès)** : cours terminé, cours publié.
- **Orange (avertissement)** : retrait programmé.
- **Rouge (erreur)** : action impossible (par exemple publier sans instructeur).

Les autres jetons du design system (`secondary`, `tertiary` et leurs conteneurs) sont chargés dans le thème mais ne portent aucun sens métier.

## Typography

Polices chargées avec le paquet `google_fonts`.

|Rôle|Police|Utilisation|
|---|---|---|
|Titres, libellés|Instrument Sans|`display`, `headline`, `title`, `label`|
|Texte courant|Alata|`body`|
|Chiffres et compteurs|Source Code Pro|durées, `4 / 12 leçons`, pourcentages|

|Style|Taille / interligne|Graisse|Police|
|---|---|---|---|
|`displayLarge`|28 / 34 (mobile)|700|Instrument Sans|
|`headlineLarge`|24 / 30|700|Instrument Sans|
|`headlineMedium`|20 / 26|600|Instrument Sans|
|`titleLarge`|18 / 24|600|Instrument Sans|
|`titleMedium`|16 / 22|600|Instrument Sans|
|`bodyLarge`|16 / 24|400|Alata|
|`bodyMedium`|14 / 20|400|Alata|
|`labelLarge`|14 / 18|600|Instrument Sans|
|`labelMedium`|12 / 16|500|Instrument Sans|
|`labelSmall`|12 / 14|500|Source Code Pro|

## Border Radius

|Contexte|Rayon|
|---|---|
|Petits éléments|8|
|Champs de saisie, lignes de module|12|
|Éléments moyens|16|
|Cartes de cours, bannières|20|
|Grandes surfaces|24|
|Boutons, filtres, pastilles, barre de navigation|pilule (9999)|

## Spacing

Échelle de 4 et 8 px : `4`, `8`, `16`, `24`, `32`. Marge de page : `20`. Rythme vertical entre sections : `28`. Marge intérieure d'une carte : `16`.

## Component Library

Flutter **Material 3**, avec un thème unique (`ThemeData`) construit à partir des jetons ci-dessus, dans `lib/core/theme/`. Les composants réutilisables sont dans `lib/shared/`. Ne pas écrire de style local quand le thème le fournit.

Composants à créer, d'après les maquettes :

- **Bouton principal** : pilule citron, texte `onPrimary`, icône facultative dans un rond.
- **Bouton secondaire** : pilule transparente avec bordure `outlineVariant`.
- **Bouton rond** : retour, recherche, notifications.
- **Carte de cours** : rayon 20, fond `surfaceContainer`. Variante mise en avant : fond citron.
- **Puce de filtre** : pilule ; sélectionnée = fond citron, sinon bordure.
- **Pastille de statut** : `En cours`, `Terminé`, `Non terminé`, `Brouillon`, `Publié`.
- **Barre de progression** : piste `surfaceContainerHigh`, remplissage citron.
- **Carte d'avertissement** : fond et bordure orange pour un retrait programmé.
- **Navigation flottante** : voir Layout Patterns.

Le design system cite un dossier `components/` (`button.html`, `card.html`, `chip.html`, `typography.html`) qui n'est pas dans le dossier de maquettes : les composants se construisent donc à partir des captures et du code des écrans (voir Reference Design).

## Layout Patterns

- Base mobile de **390 px**, marges de page de 20 px.
- **Barre de navigation flottante** en pilule, à 16 px du bord bas, avec 4 onglets : `Catalogue`, `Cours` (Mon apprentissage), `Studio`, `Profil`. Le contenu défilant garde 96 px de marge en bas pour ne pas passer dessous.
- **En-tête** : avatar, « Bonjour, [prénom] » et titre de l'écran à gauche ; boutons ronds de recherche et de notifications à droite (un point citron signale une notification non vue).
- **Filtres** : rangée de pilules défilant horizontalement sous l'en-tête.
- **Lecteur de leçon** : bouton retour et position (`Module 2 · Leçon 4/18`) en haut, vidéo en carte, progression du cours, leçon suivante, et bouton fixe en bas « Marquer comme terminée ».
- **Notifications** : liste de cartes avec « Marquer vu » et « Tout marquer vu » ; un retrait programmé utilise la carte d'avertissement.
- Écrans prévus : connexion et inscription, catalogue, fiche cours, mon apprentissage, lecteur de leçon, édition de cours, espace instructeur, espace organisation, profil et compte, notifications.
- Mouvement : 120 ms pour un changement d'état (appui, puce), 220 ms pour une barre qui se remplit ou un module qui s'ouvre. Pas d'autre animation.

## Voice & Content

- Tout le texte de l'interface est en français, naturel et encourageant : « Reprendre », « Marquer comme terminée », « Explorer le catalogue ».
- Majuscule seulement au début des titres, boutons et puces.
- Chiffres en police à chasse fixe : `4 / 12 leçons`, `6h 45min`, `4,8 ★`, `3 / 5 leçons aujourd'hui`.

## Icons

Material Symbols **Outlined** (traits fins), via le paquet `material_symbols_icons`. Icônes déjà utilisées dans les maquettes : `explore`, `menu_book`, `co_present`, `person`, `search`, `notifications`, `arrow_back`, `arrow_forward`, `chevron_right`, `expand_more`, `play_arrow`, `play_circle`, `check`, `check_circle`, `schedule`, `update`, `visibility`, `add`, `add_circle`, `close`, `logout`, `person_add`, `chat_bubble_outline`, `bookmark`, `article`, `menu`. Les tailles suivent celles des maquettes.