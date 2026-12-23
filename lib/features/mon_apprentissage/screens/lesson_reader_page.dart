import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/progress_bar.dart';
import '../../../shared/widgets/round_icon_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/apprentissage.dart';
import '../providers/apprentissage_providers.dart';
import '../widgets/feedback_dialogs.dart';

/// Écran Lecteur de leçon (maquette `lecteur_de_le_on/`).
class LessonReaderPage extends ConsumerStatefulWidget {
  const LessonReaderPage({
    super.key,
    required this.inscriptionId,
    required this.leconId,
    this.onBack,
    this.onOpenLesson,
  });

  final int inscriptionId;
  final int leconId;
  final VoidCallback? onBack;
  final ValueChanged<int>? onOpenLesson;

  @override
  ConsumerState<LessonReaderPage> createState() => _LessonReaderPageState();
}

class _LessonReaderPageState extends ConsumerState<LessonReaderPage> {
  bool _completing = false;
  String? _actionError;

  LessonRequest get _request =>
      (inscriptionId: widget.inscriptionId, leconId: widget.leconId);

  Future<void> _complete() async {
    if (_completing) {
      return;
    }
    setState(() {
      _completing = true;
      _actionError = null;
    });
    try {
      await ref.read(apprentissageRepositoryProvider).completeLesson(
            inscriptionId: widget.inscriptionId,
            leconId: widget.leconId,
          );
      ref.invalidate(lessonViewProvider(_request));
      ref.invalidate(myLearningProvider);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _actionError = error.message);
      }
    } on NetworkException catch (error) {
      if (mounted) {
        setState(() => _actionError = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _completing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewAsync = ref.watch(lessonViewProvider(_request));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: viewAsync.when(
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
                        : 'Impossible de charger cette leçon.',
                    textAlign: TextAlign.center,
                    style:
                        theme.textTheme.bodyLarge?.copyWith(color: scheme.error),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SecondaryButton(
                    label: 'Réessayer',
                    onPressed: () =>
                        ref.invalidate(lessonViewProvider(_request)),
                  ),
                ],
              ),
            ),
          ),
          data: (view) => _LessonBody(
            view: view,
            completing: _completing,
            actionError: _actionError,
            onBack: widget.onBack,
            onComplete: _complete,
            onComment: () async {
              final posted = await showCommentDialog(
                context: context,
                ref: ref,
                inscriptionId: widget.inscriptionId,
                leconId: widget.leconId,
                title: 'Commenter cette leçon',
              );
              if (posted && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Commentaire publié.')),
                );
              }
            },
            onRate: view.progression.statut == 'termine'
                ? () => showRatingDialog(
                      context: context,
                      ref: ref,
                      inscriptionId: widget.inscriptionId,
                    )
                : null,
            onOpenNext: view.progression.leconReprise == null ||
                    widget.onOpenLesson == null
                ? null
                : () => widget.onOpenLesson!(view.progression.leconReprise!.id),
          ),
        ),
      ),
    );
  }
}

class _LessonBody extends StatelessWidget {
  const _LessonBody({
    required this.view,
    required this.completing,
    required this.actionError,
    required this.onComplete,
    required this.onComment,
    this.onRate,
    this.onBack,
    this.onOpenNext,
  });

  final LessonView view;
  final bool completing;
  final String? actionError;
  final VoidCallback onComplete;
  final VoidCallback onComment;
  final VoidCallback? onRate;
  final VoidCallback? onBack;
  final VoidCallback? onOpenNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final lecon = view.lecon;
    final prog = view.progression;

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
                'Module ${lecon.moduleOrdre} · Leçon ${lecon.ordre}',
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              RoundIconButton(
                icon: Symbols.chat_bubble_outline,
                tooltip: 'Commenter cette leçon',
                onPressed: onComment,
              ),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    lecon.typeContenu == 'video'
                        ? 'Leçon active · Vidéo'
                        : 'Leçon active · Lecture',
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: colors.accent),
                  ),
                  StatusBadge(
                    label: lecon.terminee ? 'Terminée' : 'À terminer',
                    kind: lecon.terminee
                        ? StatusBadgeKind.termine
                        : StatusBadgeKind.nonTermine,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                lecon.titre,
                style: theme.textTheme.headlineMedium
                    ?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.cardPadding),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Text(
                  lecon.contenu ?? '',
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(color: scheme.onSurface),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.cardPadding),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progression du cours',
                          style: theme.textTheme.labelLarge
                              ?.copyWith(color: scheme.onSurface),
                        ),
                        Text(
                          '${prog.progressionPct}% · ${prog.leconsTerminees} / ${prog.leconsTotales}',
                          style: theme.textTheme.labelSmall
                              ?.copyWith(color: colors.accent),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppProgressBar(value: (prog.progressionPct / 100).clamp(0, 1)),
                  ],
                ),
              ),
              if (prog.leconReprise != null) ...[
                const SizedBox(height: AppSpacing.md),
                SecondaryButton(
                  label: 'Suivante : ${prog.leconReprise!.titre}',
                  onPressed: onOpenNext,
                ),
              ],
              if (onRate != null) ...[
                const SizedBox(height: AppSpacing.md),
                SecondaryButton(
                  label: 'Noter ce cours (1–5 ★)',
                  onPressed: onRate,
                ),
              ],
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
              if (actionError != null) ...[
                Text(
                  actionError!,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.error),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              PrimaryButton(
                label: lecon.terminee
                    ? 'Leçon terminée'
                    : (completing
                        ? 'Enregistrement...'
                        : 'Marquer comme terminée'),
                icon: Symbols.check_circle,
                onPressed: (lecon.terminee || completing) ? null : onComplete,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
