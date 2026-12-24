import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/round_icon_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/instructeur.dart';
import '../providers/instructeur_providers.dart';

/// Écran de création et de modification d'un cours instructeur.
class CourseFormPage extends ConsumerStatefulWidget {
  const CourseFormPage({
    super.key,
    required this.onBack,
    this.coursId,
  });

  final int? coursId;
  final VoidCallback onBack;

  @override
  ConsumerState<CourseFormPage> createState() => _CourseFormPageState();
}

class _CourseFormPageState extends ConsumerState<CourseFormPage> {
  Future<InstructeurCours>? _detailFuture;

  @override
  void initState() {
    super.initState();
    final id = widget.coursId;
    if (id != null) {
      _detailFuture = ref.read(instructeurCoursDetailProvider(id).future);
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.coursId;
    if (id == null) {
      return _CourseForm(initial: null, onBack: widget.onBack);
    }
    return FutureBuilder<InstructeurCours>(
      future: _detailFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _ShellScaffold(
            onBack: widget.onBack,
            title: 'Éditeur de cours',
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          if (error is ApiException && error.statusCode == 404) {
            return _ShellScaffold(
              onBack: widget.onBack,
              title: 'Éditeur de cours',
              child: _FormMessage(
                message: 'Cours introuvable.',
                onRetry: null,
              ),
            );
          }
          return _ShellScaffold(
            onBack: widget.onBack,
            title: 'Éditeur de cours',
            child: _FormMessage(
              message: _messageFor(error),
              onRetry: () {
                setState(() {
                  _detailFuture = ref
                      .read(instructeurCoursDetailProvider(id).future);
                });
              },
            ),
          );
        }
        return _CourseForm(
          initial: snapshot.data,
          onBack: widget.onBack,
        );
      },
    );
  }
}

class _ShellScaffold extends StatelessWidget {
  const _ShellScaffold({
    required this.onBack,
    required this.title,
    required this.child,
  });

  final VoidCallback onBack;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.md,
                AppSpacing.pageMargin,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Symbols.arrow_back,
                    tooltip: 'Retour',
                    onPressed: onBack,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(color: scheme.onSurface),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _FormMessage extends StatelessWidget {
  const _FormMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: scheme.error),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.md),
              SecondaryButton(label: 'Réessayer', onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}

class _CourseForm extends ConsumerStatefulWidget {
  const _CourseForm({required this.initial, required this.onBack});

  final InstructeurCours? initial;
  final VoidCallback onBack;

  @override
  ConsumerState<_CourseForm> createState() => _CourseFormState();
}

class _CourseFormState extends ConsumerState<_CourseForm> {
  late final TextEditingController _titreController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _langueController;
  late final TextEditingController _niveauController;
  late final TextEditingController _dureeController;
  late final TextEditingController _miniatureController;
  late final TextEditingController _tagsController;

  InstructeurCours? _course;
  bool _saving = false;
  bool _publishing = false;
  bool _withdrawing = false;
  bool _withdrawalRequested = false;
  String? _errorMessage;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void initState() {
    super.initState();
    _course = widget.initial;
    _titreController = TextEditingController(text: _course?.titre ?? '');
    _descriptionController =
        TextEditingController(text: _course?.description ?? '');
    _langueController = TextEditingController(text: _course?.langue ?? '');
    _niveauController = TextEditingController(text: _course?.niveau ?? '');
    _dureeController = TextEditingController(
      text: _course?.dureeEstimeeMin?.toString() ?? '',
    );
    _miniatureController =
        TextEditingController(text: _course?.miniature ?? '');
    _tagsController =
        TextEditingController(text: _course?.tags.join(', ') ?? '');
  }

  @override
  void dispose() {
    _titreController.dispose();
    _descriptionController.dispose();
    _langueController.dispose();
    _niveauController.dispose();
    _dureeController.dispose();
    _miniatureController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  CoursSaisie _saisie({int? duree}) {
    final tags = _tagsController.text
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList(growable: false);
    return CoursSaisie(
      titre: _titreController.text,
      description: _descriptionController.text,
      langue: _langueController.text,
      niveau: _niveauController.text,
      dureeEstimeeMin: duree,
      miniature: _miniatureController.text,
      tags: tags,
    );
  }

  bool _validateLocally() {
    final errors = <String, List<String>>{};
    if (_titreController.text.trim().isEmpty) {
      errors['titre'] = const ['Le titre est obligatoire.'];
    }
    if (_descriptionController.text.trim().isEmpty) {
      errors['description'] = const ['La description est obligatoire.'];
    }
    int? duree;
    final rawDuree = _dureeController.text.trim();
    if (rawDuree.isNotEmpty) {
      duree = int.tryParse(rawDuree);
      if (duree == null || duree < 0) {
        errors['duree_estimee_min'] = const [
          'Entrez une durée valide en minutes.',
        ];
      }
    }
    if (errors.isNotEmpty) {
      setState(() {
        _errorMessage = null;
        _fieldErrors = errors;
      });
      return false;
    }
    return true;
  }

  Future<void> _save() async {
    if (_saving || _publishing || _withdrawing) {
      return;
    }
    if (!_validateLocally()) {
      return;
    }
    final duree = int.tryParse(_dureeController.text.trim());
    setState(() {
      _saving = true;
      _errorMessage = null;
      _fieldErrors = const {};
    });

    try {
      final actions = ref.read(instructeurActionsProvider);
      final current = _course;
      final result = current == null
          ? await actions.creerCours(_saisie(duree: duree))
          : await actions.modifierCours(current.id, _saisie(duree: duree));
      if (!mounted) {
        return;
      }
      setState(() {
        _course = result;
        _withdrawalRequested = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            current == null ? 'Cours créé.' : 'Cours enregistré.',
          ),
        ),
      );
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = error.message;
          _fieldErrors = error.errors;
        });
      }
    } on NetworkException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = error.message);
      }
    } on FormatException {
      if (mounted) {
        setState(() => _errorMessage = 'Réponse du serveur invalide.');
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _publish() async {
    final current = _course;
    if (current == null || _publishing || _saving || _withdrawing) {
      return;
    }
    setState(() {
      _publishing = true;
      _errorMessage = null;
      _fieldErrors = const {};
    });
    try {
      final result =
          await ref.read(instructeurActionsProvider).publierCours(current.id);
      if (!mounted) {
        return;
      }
      setState(() => _course = result);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cours publié.')),
      );
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = error.message;
          _fieldErrors = error.errors;
        });
      }
    } on NetworkException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = error.message);
      }
    } on FormatException {
      if (mounted) {
        setState(() => _errorMessage = 'Réponse du serveur invalide.');
      }
    } finally {
      if (mounted) {
        setState(() => _publishing = false);
      }
    }
  }

  Future<void> _requestWithdrawal() async {
    final current = _course;
    if (current == null || _withdrawing || _saving || _publishing) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final scheme = theme.colorScheme;
        return AlertDialog(
          backgroundColor: scheme.surfaceContainer,
          title: Text(
            'Demander le retrait ?',
            style: theme.textTheme.titleLarge
                ?.copyWith(color: scheme.onSurface),
          ),
          content: Text(
            'L’API enregistre une demande de retrait pour ce cours. Le cours n’est pas supprimé.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          actions: [
            SecondaryButton(
              label: 'Annuler',
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            PrimaryButton(
              label: 'Demander le retrait',
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() {
      _withdrawing = true;
      _errorMessage = null;
    });
    try {
      await ref
          .read(instructeurActionsProvider)
          .demanderRetrait(current.id);
      if (!mounted) {
        return;
      }
      setState(() => _withdrawalRequested = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demande de retrait enregistrée.')),
      );
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = error.message);
      }
    } on NetworkException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _withdrawing = false);
      }
    }
  }

  String? _firstError(String field) {
    final messages = _fieldErrors[field] ??
        (field == 'tags' ? _fieldErrors['tags.0'] : null);
    if (messages == null || messages.isEmpty) {
      return null;
    }
    return messages.first;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final course = _course;
    final busy = _saving || _publishing || _withdrawing;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.md,
                AppSpacing.pageMargin,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Symbols.arrow_back,
                    tooltip: 'Retour',
                    onPressed: busy ? null : widget.onBack,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course == null
                              ? 'Nouveau cours'
                              : 'Éditeur de cours',
                          style: theme.textTheme.labelMedium
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        Text(
                          course?.titre ?? 'Créer un cours',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge
                              ?.copyWith(color: scheme.onSurface),
                        ),
                      ],
                    ),
                  ),
                  if (course != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    _CourseStatusBadge(cours: course),
                  ],
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.sm,
                  AppSpacing.pageMargin,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_withdrawalRequested) ...[
                      _NoticeCard(
                        text: 'Demande de retrait enregistrée.',
                        warning: true,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (_errorMessage != null) ...[
                      _NoticeCard(
                        text: _errorMessage!,
                        warning: false,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    Text(
                      'Informations générales',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(color: scheme.onSurface),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _FieldLabel(label: 'Titre du cours'),
                          const SizedBox(height: AppSpacing.xs),
                          TextField(
                            controller: _titreController,
                            enabled: !busy,
                            textInputAction: TextInputAction.next,
                            decoration: _decoration(
                              theme,
                              colors,
                              hintText: 'Ex. Design Systems Mobiles',
                              errorText: _firstError('titre'),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _FieldLabel(label: 'Description'),
                          const SizedBox(height: AppSpacing.xs),
                          TextField(
                            controller: _descriptionController,
                            enabled: !busy,
                            minLines: 3,
                            maxLines: 5,
                            textInputAction: TextInputAction.newline,
                            decoration: _decoration(
                              theme,
                              colors,
                              hintText: 'Présentez le contenu et les objectifs…',
                              errorText: _firstError('description'),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _FieldLabel(label: 'Langue'),
                                    const SizedBox(height: AppSpacing.xs),
                                    TextField(
                                      controller: _langueController,
                                      enabled: !busy,
                                      textInputAction: TextInputAction.next,
                                      decoration: _decoration(
                                        theme,
                                        colors,
                                        hintText: 'fr',
                                        errorText: _firstError('langue'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _FieldLabel(label: 'Niveau'),
                                    const SizedBox(height: AppSpacing.xs),
                                    TextField(
                                      controller: _niveauController,
                                      enabled: !busy,
                                      textInputAction: TextInputAction.next,
                                      decoration: _decoration(
                                        theme,
                                        colors,
                                        hintText: 'debutant',
                                        errorText: _firstError('niveau'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _FieldLabel(label: 'Durée estimée (minutes)'),
                          const SizedBox(height: AppSpacing.xs),
                          TextField(
                            controller: _dureeController,
                            enabled: !busy,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            decoration: _decoration(
                              theme,
                              colors,
                              hintText: '240',
                              errorText: _firstError('duree_estimee_min'),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _FieldLabel(label: 'Miniature (URL)'),
                          const SizedBox(height: AppSpacing.xs),
                          TextField(
                            controller: _miniatureController,
                            enabled: !busy,
                            keyboardType: TextInputType.url,
                            autocorrect: false,
                            textInputAction: TextInputAction.next,
                            decoration: _decoration(
                              theme,
                              colors,
                              hintText: 'https://…',
                              errorText: _firstError('miniature'),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _FieldLabel(label: 'Tags'),
                          const SizedBox(height: AppSpacing.xs),
                          TextField(
                            controller: _tagsController,
                            enabled: !busy,
                            textInputAction: TextInputAction.done,
                            decoration: _decoration(
                              theme,
                              colors,
                              hintText: 'design, mobile, ui',
                              errorText: _firstError('tags'),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Séparez les tags par des virgules.',
                            style: theme.textTheme.labelSmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      label: _saving
                          ? 'Enregistrement...'
                          : course == null
                              ? 'Créer le cours'
                              : 'Enregistrer',
                      icon: Symbols.check,
                      onPressed: busy ? null : _save,
                    ),
                    if (course != null && !course.estPublie) ...[
                      const SizedBox(height: AppSpacing.sm),
                      SecondaryButton(
                        label: _publishing
                            ? 'Publication...'
                            : 'Publier le cours',
                        icon: Symbols.check_circle,
                        onPressed: busy ? null : _publish,
                      ),
                    ],
                    if (course != null && !_withdrawalRequested) ...[
                      const SizedBox(height: AppSpacing.sm),
                      OutlinedButton(
                        onPressed: busy ? null : _requestWithdrawal,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: scheme.error,
                          side: BorderSide(color: scheme.outlineVariant),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: 12,
                          ),
                          textStyle: theme.textTheme.labelLarge,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Symbols.close, size: 18, color: scheme.error),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              _withdrawing
                                  ? 'Demande en cours...'
                                  : 'Demander le retrait',
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: SecondaryButton(
                            label: 'Retour',
                            onPressed: busy ? null : widget.onBack,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _decoration(
    ThemeData theme,
    AppColors colors, {
    required String hintText,
    String? errorText,
  }) {
    final scheme = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.field),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );
    return InputDecoration(
      hintText: hintText,
      hintStyle: theme.textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      errorText: errorText,
      filled: true,
      fillColor: scheme.surfaceContainerHigh,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: colors.accent),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: scheme.error),
      ),
    );
  }
}

class _CourseStatusBadge extends StatelessWidget {
  const _CourseStatusBadge({required this.cours});

  final InstructeurCours cours;

  @override
  Widget build(BuildContext context) {
    final (String label, StatusBadgeKind kind) = switch (cours.statut) {
      'publie' => ('Publié', StatusBadgeKind.publie),
      'brouillon' => ('Brouillon', StatusBadgeKind.brouillon),
      _ => ('Retiré', StatusBadgeKind.nonTermine),
    };
    return StatusBadge(label: label, kind: kind);
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.text, required this.warning});

  final String text;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: warning ? colors.warningContainer : scheme.errorContainer,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(
          color: warning ? colors.warning : scheme.error,
        ),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: warning ? colors.onWarningContainer : scheme.onErrorContainer,
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

String _messageFor(Object? error) {
  if (error is ApiException) {
    return error.message;
  }
  if (error is NetworkException) {
    return error.message;
  }
  return 'Impossible de charger ce cours.';
}
