import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../models/instructeur.dart';
import '../providers/instructeur_providers.dart';

/// Dialogue de modification du profil public de l'instructeur.
class ProfileEditDialog extends ConsumerStatefulWidget {
  const ProfileEditDialog({super.key, required this.profile});

  final InstructeurProfil profile;

  @override
  ConsumerState<ProfileEditDialog> createState() => _ProfileEditDialogState();
}

class _ProfileEditDialogState extends ConsumerState<ProfileEditDialog> {
  late final TextEditingController _nomController;
  late final TextEditingController _photoController;
  late final TextEditingController _bioController;

  bool _saving = false;
  String? _errorMessage;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.profile.nom);
    _photoController = TextEditingController(text: widget.profile.photo ?? '');
    _bioController = TextEditingController(text: widget.profile.bio ?? '');
  }

  @override
  void dispose() {
    _nomController.dispose();
    _photoController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) {
      return;
    }
    if (_nomController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = null;
        _fieldErrors = const {
          'nom': ['Le nom est obligatoire.'],
        };
      });
      return;
    }
    setState(() {
      _saving = true;
      _errorMessage = null;
      _fieldErrors = const {};
    });

    try {
      await ref.read(instructeurActionsProvider).modifierProfil(
            nom: _nomController.text,
            photo: _photoController.text,
            bio: _bioController.text,
          );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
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

  String? _firstError(String field) {
    final messages = _fieldErrors[field];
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

    return AlertDialog(
      backgroundColor: scheme.surfaceContainer,
      title: Text(
        'Modifier le profil',
        style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(AppRadius.field),
                  border: Border.all(color: scheme.error),
                ),
                child: Text(
                  _errorMessage!,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.onErrorContainer),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            _FieldLabel(label: 'Nom public'),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _nomController,
              enabled: !_saving,
              textInputAction: TextInputAction.next,
              decoration: _decoration(
                theme,
                colors,
                hintText: 'Votre nom public',
                errorText: _firstError('nom'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _FieldLabel(label: 'Photo (URL)'),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _photoController,
              enabled: !_saving,
              keyboardType: TextInputType.url,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              decoration: _decoration(
                theme,
                colors,
                hintText: 'https://…',
                errorText: _firstError('photo'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _FieldLabel(label: 'Bio'),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _bioController,
              enabled: !_saving,
              maxLines: 4,
              textInputAction: TextInputAction.newline,
              decoration: _decoration(
                theme,
                colors,
                hintText: 'Présentez votre parcours…',
                errorText: _firstError('bio'),
              ),
            ),
          ],
        ),
      ),
      actions: [
        SecondaryButton(
          label: 'Annuler',
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
        ),
        PrimaryButton(
          label: _saving ? 'Enregistrement...' : 'Enregistrer',
          onPressed: _saving ? null : _submit,
        ),
      ],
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
