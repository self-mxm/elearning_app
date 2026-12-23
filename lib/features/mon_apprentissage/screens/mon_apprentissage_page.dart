import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/filter_chip.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/progress_bar.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../catalogue/providers/catalogue_providers.dart';
import '../models/apprentissage.dart';
import '../providers/apprentissage_providers.dart';
import '../widgets/feedback_dialogs.dart';

/// Écran Mon apprentissage (maquette `mon_apprentissage/`).
class MonApprentissagePage extends ConsumerWidget {
  const MonApprentissagePage({
    super.key,
    this.onSignIn,
    this.onOpenCourse,
  });

  final VoidCallback? onSignIn;
  final void Function(int inscriptionId, int? leconId)? onOpenCourse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final activeFilter = ref.watch(myLearningFilterProvider);
    final dataAsync = ref.watch(myLearningProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: dataAsync.when(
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
                        : 'Impossible de charger vos cours.',
                    textAlign: TextAlign.center,
                    style:
                        theme.textTheme.bodyLarge?.copyWith(color: scheme.error),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SecondaryButton(
                    label: 'Réessayer',
                    onPressed: () => ref.invalidate(myLearningProvider),
                  ),
                ],
              ),
            ),
          ),
          data: (data) {
            if (data == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.pageMargin),
                  child: PrimaryButton(
                    label: 'Se connecter pour voir vos cours',
                    icon: Symbols.arrow_forward,
                    onPressed: onSignIn,
                  ),
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.bottomNavClearance,
              ),
              children: [
                Text(
                  'Mon apprentissage',
                  style: theme.textTheme.headlineLarge
                      ?.copyWith(color: scheme.onSurface),
                ),
                const SizedBox(height: AppSpacing.md),
                _DailyGoalCard(goal: data.objectifJour),
                const SizedBox(height: AppSpacing.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      AppFilterChip(
                        label: 'Tous',
                        selected: activeFilter == null,
                        onTap: () => ref
                            .read(myLearningFilterProvider.notifier)
                            .select(null),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppFilterChip(
                        label: 'En cours',
                        selected: activeFilter == 'en_cours',
                        onTap: () => ref
                            .read(myLearningFilterProvider.notifier)
                            .select('en_cours'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppFilterChip(
                        label: 'Terminés',
                        selected: activeFilter == 'termine',
                        onTap: () => ref
                            .read(myLearningFilterProvider.notifier)
                            .select('termine'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppFilterChip(
                        label: 'Non terminés',
                        selected: activeFilter == 'non_termine',
                        onTap: () => ref
                            .read(myLearningFilterProvider.notifier)
                            .select('non_termine'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (data.inscriptions.isEmpty)
                  Text(
                    'Aucun cours inscrit dans cette catégorie.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  )
                else
                  for (final item in data.inscriptions) ...[
                    _EnrollmentCard(
                      item: item,
                      onOpen: onOpenCourse == null
                          ? null
                          : () async {
                              if (item.leconReprise != null) {
                                onOpenCourse!(item.id, item.leconReprise!.id);
                                return;
                              }
                              // Cours terminé : ouvrir la première leçon active pour revoir.
                              try {
                                final detail = await ref
                                    .read(catalogueRepositoryProvider)
                                    .fetchCourseDetail(item.coursId);
                                int? firstLessonId;
                                for (final module in detail.modules) {
                                  if (module.lecons.isNotEmpty) {
                                    firstLessonId = module.lecons.first.id;
                                    break;
                                  }
                                }
                                if (firstLessonId != null && context.mounted) {
                                  onOpenCourse!(item.id, firstLessonId);
                                }
                              } on ApiException catch (error) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(error.message)),
                                  );
                                }
                              } on NetworkException catch (error) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(error.message)),
                                  );
                                }
                              }
                            },
                      onComment: () => showCommentDialog(
                        context: context,
                        ref: ref,
                        inscriptionId: item.id,
                        title: 'Commenter « ${item.titre} »',
                      ),
                      onRate: item.statut == 'termine'
                          ? () => showRatingDialog(
                                context: context,
                                ref: ref,
                                inscriptionId: item.id,
                                initialNote: item.note,
                              )
                          : null,
                      onUnenroll: () async {
                        final confirmed = await showUnenrollConfirmDialog(
                          context: context,
                          courseTitle: item.titre,
                        );
                        if (!confirmed || !context.mounted) {
                          return;
                        }
                        try {
                          await ref
                              .read(apprentissageRepositoryProvider)
                              .unenroll(item.id);
                          ref.invalidate(myLearningProvider);
                        } on ApiException catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(error.message)),
                            );
                          }
                        } on NetworkException catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(error.message)),
                            );
                          }
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DailyGoalCard extends StatelessWidget {
  const _DailyGoalCard({required this.goal});

  final ObjectifJour goal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final target = goal.objectif;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Objectif journalier',
            style: theme.textTheme.labelMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            target != null
                ? '${goal.leconsAujourdhui} / $target leçons aujourd’hui'
                : '${goal.leconsAujourdhui} leçon${goal.leconsAujourdhui > 1 ? 's' : ''} aujourd’hui',
            style: theme.textTheme.titleLarge?.copyWith(color: colors.accent),
          ),
          if (target != null && target > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            AppProgressBar(value: goal.ratio),
          ],
        ],
      ),
    );
  }
}

class _EnrollmentCard extends StatelessWidget {
  const _EnrollmentCard({
    required this.item,
    this.onOpen,
    this.onComment,
    this.onRate,
    this.onUnenroll,
  });

  final InscriptionItem item;
  final VoidCallback? onOpen;
  final VoidCallback? onComment;
  final VoidCallback? onRate;
  final VoidCallback? onUnenroll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    final (String badgeLabel, StatusBadgeKind kind) = switch (item.statut) {
      'termine' => ('Terminé', StatusBadgeKind.termine),
      'en_cours' => ('En cours', StatusBadgeKind.enCours),
      _ => ('Non terminé', StatusBadgeKind.nonTermine),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusBadge(label: badgeLabel, kind: kind),
              Text(
                '${item.progressionPct}% · ${item.leconsTerminees}/${item.leconsTotales}',
                style:
                    theme.textTheme.labelSmall?.copyWith(color: colors.accent),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            item.titre,
            style:
                theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
          ),
          if (item.leconReprise != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Prochaine : ${item.leconReprise!.titre}',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppProgressBar(value: (item.progressionPct / 100).clamp(0, 1)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              if (onComment != null)
                SecondaryButton(
                  label: 'Commenter',
                  onPressed: onComment,
                ),
              if (onRate != null)
                SecondaryButton(
                  label: item.note != null
                      ? 'Note : ${item.note}/5 ★'
                      : 'Noter',
                  onPressed: onRate,
                ),
              if (onUnenroll != null)
                TextButton(
                  onPressed: onUnenroll,
                  style: TextButton.styleFrom(foregroundColor: scheme.error),
                  child: const Text('Se désinscrire'),
                ),
              if (onOpen != null)
                SecondaryButton(
                  label: item.statut == 'termine'
                      ? 'Revoir'
                      : (item.statut == 'en_cours' ? 'Reprendre' : 'Commencer'),
                  onPressed: onOpen,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
