import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/round_icon_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../../shared/widgets/warning_card.dart';
import '../../mon_apprentissage/providers/apprentissage_providers.dart';
import '../../mon_apprentissage/widgets/feedback_dialogs.dart';
import '../models/cours.dart';
import '../providers/catalogue_providers.dart';

/// Écran Fiche cours (maquette `fiche_cours/`).
class CourseDetailPage extends ConsumerStatefulWidget {
  const CourseDetailPage({
    super.key,
    required this.coursId,
    this.onBack,
    this.onEnrolled,
    this.onAuthRequired,
  });

  final int coursId;
  final VoidCallback? onBack;
  final ValueChanged<int>? onEnrolled;
  final VoidCallback? onAuthRequired;

  @override
  ConsumerState<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends ConsumerState<CourseDetailPage> {
  bool _enrolling = false;
  String? _enrollError;

  Future<void> _enroll() async {
    if (_enrolling) {
      return;
    }
    setState(() {
      _enrolling = true;
      _enrollError = null;
    });
    try {
      final inscriptionId = await ref
          .read(apprentissageRepositoryProvider)
          .enroll(widget.coursId);
      ref.invalidate(myLearningProvider);
      if (mounted) {
        widget.onEnrolled?.call(inscriptionId);
      }
    } on ApiException catch (error) {
      if (error.statusCode == 401 && widget.onAuthRequired != null) {
        if (mounted) {
          widget.onAuthRequired!();
        }
        return;
      }
      if (mounted) {
        setState(() => _enrollError = error.message);
      }
    } on NetworkException catch (error) {
      if (mounted) {
        setState(() => _enrollError = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _enrolling = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(courseDetailProvider(widget.coursId));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: detailAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    error is ApiException
                        ? error.message
                        : 'Impossible de charger ce cours.',
                    textAlign: TextAlign.center,
                    style:
                        theme.textTheme.bodyLarge?.copyWith(color: scheme.error),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SecondaryButton(
                    label: 'Réessayer',
                    onPressed: () =>
                        ref.invalidate(courseDetailProvider(widget.coursId)),
                  ),
                ],
              ),
            ),
          ),
          data: (detail) => _DetailBody(
            detail: detail,
            enrolling: _enrolling,
            enrollError: _enrollError,
            onBack: widget.onBack,
            onEnroll: _enroll,
            onEditComment: (comment) async {
              final updated = await showEditCommentDialog(
                context: context,
                ref: ref,
                commentaireId: comment.id,
                initialText: comment.texte,
              );
              if (updated && mounted) {
                ref.invalidate(courseDetailProvider(widget.coursId));
              }
            },
          ),
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.detail,
    required this.enrolling,
    required this.enrollError,
    required this.onEnroll,
    required this.onEditComment,
    this.onBack,
  });

  final CoursDetail detail;
  final bool enrolling;
  final String? enrollError;
  final VoidCallback onEnroll;
  final ValueChanged<CommentaireItem> onEditComment;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final summary = detail.summary;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.md,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RoundIconButton(
                icon: Symbols.arrow_back,
                tooltip: 'Retour',
                onPressed: onBack,
              ),
              Text(
                'Fiche cours',
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(width: 40),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              0,
              AppSpacing.pageMargin,
              AppSpacing.lg,
            ),
            children: [
              Text(
                summary.titre,
                style: theme.textTheme.headlineLarge
                    ?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${summary.dureeLabel}${summary.ratingLabel != null ? ' · ${summary.ratingLabel}' : ''}',
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: colors.accent),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                summary.description,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              if (summary.retraitPrevuLe != null) ...[
                const SizedBox(height: AppSpacing.md),
                WarningCard(
                  message: summary.retraitPermanent
                      ? 'Retrait permanent programmé pour ce cours.'
                      : 'Retrait temporaire programmé pour ce cours. Votre progression sera conservée.',
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Instructeurs',
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final inst in summary.instructeurs) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        inst.nom,
                        style: theme.textTheme.labelLarge
                            ?.copyWith(color: scheme.onSurface),
                      ),
                      Text(
                        inst.retire
                            ? 'Retiré'
                            : (inst.role == 'createur'
                                ? 'Auteur'
                                : 'Instructeur'),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: inst.retire
                              ? scheme.onSurfaceVariant
                              : colors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Text(
                'Programme actif (${detail.modules.length} module${detail.modules.length > 1 ? 's' : ''})',
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final module in detail.modules)
                Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: ExpansionTile(
                    title: Text(
                      'Module ${module.ordre} · ${module.titre}',
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: scheme.onSurface),
                    ),
                    children: [
                      for (final lecon in module.lecons)
                        ListTile(
                          leading: Icon(
                            lecon.typeContenu == 'video'
                                ? Symbols.play_circle
                                : Symbols.article,
                            color: lecon.typeContenu == 'video'
                                ? colors.accent
                                : scheme.onSurfaceVariant,
                          ),
                          title: Text(
                            lecon.titre,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: scheme.onSurface),
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Avis des apprenants (${summary.nbAvis})',
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (detail.commentaires.isEmpty)
                Text(
                  'Aucun commentaire pour le moment.',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                )
              else
                for (final comment in detail.commentaires)
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    padding: const EdgeInsets.all(AppSpacing.cardPadding),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              comment.auteurNom,
                              style: theme.textTheme.labelLarge
                                  ?.copyWith(color: scheme.onSurface),
                            ),
                            if (comment.peutModifier)
                              TextButton(
                                onPressed: () => onEditComment(comment),
                                child: const Text('Modifier'),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          comment.texte,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (enrollError != null) ...[
                Text(
                  enrollError!,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.error),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              PrimaryButton(
                label: enrolling ? 'Inscription...' : 'S’inscrire',
                icon: Symbols.arrow_forward,
                onPressed: enrolling ? null : onEnroll,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
