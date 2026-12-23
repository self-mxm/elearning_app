import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';

/// Sens de la pastille de statut.
enum StatusBadgeKind { enCours, termine, nonTermine, brouillon, publie }

/// Pastille de statut : `En cours`, `Terminé`, `Non terminé`, `Brouillon`,
/// `Publié`.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.kind});

  final String label;
  final StatusBadgeKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    final (Color foreground, Color background) = switch (kind) {
      StatusBadgeKind.enCours => (colors.accent, colors.accent.withValues(alpha: 0.14)),
      StatusBadgeKind.termine ||
      StatusBadgeKind.publie =>
        (colors.success, colors.success.withValues(alpha: 0.16)),
      StatusBadgeKind.nonTermine ||
      StatusBadgeKind.brouillon =>
        (scheme.onSurfaceVariant, scheme.surfaceContainerHigh),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(color: foreground),
        ),
      ),
    );
  }
}
