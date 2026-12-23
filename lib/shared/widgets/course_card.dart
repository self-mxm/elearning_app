import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// Carte de cours : rayon 20, fond `surfaceContainer`. Variante mise en
/// avant : fond citron.
///
/// Paramètres d'affichage uniquement, sans modèle d'API.
class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.title,
    this.subtitle,
    this.meta,
    this.rating,
    this.trailing,
    this.highlighted = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;

  /// Ligne d'information (niveau, durée...), en chiffres à chasse fixe.
  final String? meta;

  /// Note (par exemple `4,8 ★`), en chiffres à chasse fixe.
  final String? rating;

  /// Élément de bas de carte (pastille de statut, bouton, progression...).
  final Widget? trailing;

  /// Variante mise en avant : fond citron.
  final bool highlighted;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final foreground = highlighted ? scheme.onPrimary : scheme.onSurface;
    final muted = highlighted ? scheme.onPrimary : scheme.onSurfaceVariant;

    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (meta != null || rating != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    meta ?? '',
                    style: theme.textTheme.labelSmall?.copyWith(color: muted),
                  ),
                ),
                if (rating != null)
                  Text(
                    rating!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: muted,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(color: foreground),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ],
          if (trailing != null) ...[
            const SizedBox(height: AppSpacing.md),
            trailing!,
          ],
        ],
      ),
    );

    return Material(
      color: highlighted ? scheme.primary : scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: highlighted
            ? BorderSide.none
            : BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, child: content),
    );
  }
}
