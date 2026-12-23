import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../providers/apprentissage_providers.dart';

/// Dialogue de saisie d'un commentaire sur un cours ou une leçon.
Future<bool> showCommentDialog({
  required BuildContext context,
  required WidgetRef ref,
  required int inscriptionId,
  int? moduleId,
  int? leconId,
  String title = 'Ajouter un commentaire',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _CommentDialog(
      inscriptionId: inscriptionId,
      moduleId: moduleId,
      leconId: leconId,
      title: title,
    ),
  );
  return result == true;
}

/// Dialogue de modification d'un commentaire existant.
Future<bool> showEditCommentDialog({
  required BuildContext context,
  required WidgetRef ref,
  required int commentaireId,
  required String initialText,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _CommentDialog(
      commentaireId: commentaireId,
      initialText: initialText,
      title: 'Modifier le commentaire',
    ),
  );
  return result == true;
}

/// Dialogue de confirmation de désinscription (perte de progression).
Future<bool> showUnenrollConfirmDialog({
  required BuildContext context,
  required String courseTitle,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final scheme = theme.colorScheme;
      return AlertDialog(
        backgroundColor: scheme.surfaceContainer,
        title: Text(
          'Se désinscrire ?',
          style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
        ),
        content: Text(
          'Vous allez vous désinscrire de « $courseTitle ». Votre progression sur ce cours sera perdue. Si vous vous réinscrivez plus tard, vous repartirez de zéro.',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        actions: [
          SecondaryButton(
            label: 'Annuler',
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          PrimaryButton(
            label: 'Se désinscrire',
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      );
    },
  );
  return result == true;
}

/// Dialogue de saisie ou modification d'une note (1 à 5 ★) après complétion.
Future<int?> showRatingDialog({
  required BuildContext context,
  required WidgetRef ref,
  required int inscriptionId,
  int? initialNote,
}) {
  return showDialog<int>(
    context: context,
    builder: (_) => _RatingDialog(
      inscriptionId: inscriptionId,
      initialNote: initialNote,
    ),
  );
}

class _CommentDialog extends ConsumerStatefulWidget {
  const _CommentDialog({
    required this.title,
    this.inscriptionId,
    this.commentaireId,
    this.initialText = '',
    this.moduleId,
    this.leconId,
  });

  final int? inscriptionId;
  final int? commentaireId;
  final String initialText;
  final int? moduleId;
  final int? leconId;
  final String title;

  @override
  ConsumerState<_CommentDialog> createState() => _CommentDialogState();
}

class _CommentDialogState extends ConsumerState<_CommentDialog> {
  late final TextEditingController _controller;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _submitting) {
      setState(() => _error = 'Veuillez saisir un commentaire.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final repo = ref.read(apprentissageRepositoryProvider);
      if (widget.commentaireId != null) {
        await repo.updateComment(
          commentaireId: widget.commentaireId!,
          texte: text,
        );
      } else {
        await repo.addComment(
          inscriptionId: widget.inscriptionId!,
          texte: text,
          moduleId: widget.moduleId,
          leconId: widget.leconId,
        );
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } on NetworkException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AlertDialog(
      backgroundColor: scheme.surfaceContainer,
      title: Text(
        widget.title,
        style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            enabled: !_submitting,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Partagez votre retour…',
              filled: true,
              fillColor: scheme.surfaceContainerHigh,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.field),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
            ),
          ],
        ],
      ),
      actions: [
        SecondaryButton(
          label: 'Annuler',
          onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
        ),
        PrimaryButton(
          label: _submitting ? 'Envoi...' : 'Publier',
          onPressed: _submitting ? null : _submit,
        ),
      ],
    );
  }
}

class _RatingDialog extends ConsumerStatefulWidget {
  const _RatingDialog({
    required this.inscriptionId,
    this.initialNote,
  });

  final int inscriptionId;
  final int? initialNote;

  @override
  ConsumerState<_RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends ConsumerState<_RatingDialog> {
  late int _note;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _note = widget.initialNote ?? 5;
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(apprentissageRepositoryProvider).setNote(
            inscriptionId: widget.inscriptionId,
            note: _note,
          );
      ref.invalidate(myLearningProvider);
      if (mounted) {
        Navigator.of(context).pop(_note);
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } on NetworkException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    return AlertDialog(
      backgroundColor: scheme.surfaceContainer,
      title: Text(
        'Noter ce cours',
        style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Attribuez une note de 1 à 5 étoiles.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var value = 1; value <= 5; value++)
                IconButton(
                  onPressed: _submitting
                      ? null
                      : () => setState(() => _note = value),
                  tooltip: '$value sur 5',
                  icon: Icon(
                    Symbols.star,
                    fill: value <= _note ? 1 : 0,
                    color: value <= _note
                        ? colors.accent
                        : scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
            ),
          ],
        ],
      ),
      actions: [
        SecondaryButton(
          label: 'Annuler',
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
        ),
        PrimaryButton(
          label: _submitting ? 'Envoi...' : 'Enregistrer',
          onPressed: _submitting ? null : _submit,
        ),
      ],
    );
  }
}
