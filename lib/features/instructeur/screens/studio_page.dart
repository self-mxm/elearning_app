import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/round_icon_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/instructeur.dart';
import '../providers/instructeur_providers.dart';
import '../widgets/profile_edit_dialog.dart';

/// Espace instructeur indépendant (onglet Studio).
class StudioPage extends ConsumerWidget {
  const StudioPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(instructeurProfilProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: profile.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _ProfileErrorState(error: error),
          data: (profil) => _Dashboard(profile: profil),
        ),
      ),
    );
  }
}

class _ProfileErrorState extends ConsumerWidget {
  const _ProfileErrorState({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (error is ApiException) {
      final apiError = error as ApiException;
      if (apiError.statusCode == 401) {
        return _MessageState(
          icon: Symbols.person,
          title: 'Connectez-vous à votre compte',
          message:
              'Connectez-vous pour accéder à votre espace instructeur et gérer vos cours.',
          actionLabel: 'Se connecter ou s’inscrire',
          onAction: () => context.push(AppRoutes.connexion),
        );
      }
      if (apiError.statusCode == 404) {
        return const _ActivationState();
      }
      if (apiError.statusCode == 403) {
        return _MessageState(
          icon: Symbols.lock,
          title: 'Espace instructeur indisponible',
          message: apiError.message,
          actionLabel: 'Retour au catalogue',
          onAction: () => context.go(AppRoutes.catalogue),
        );
      }
      return _RetryState(
        message: apiError.message,
        onRetry: () => ref.invalidate(instructeurProfilProvider),
      );
    }
    if (error is NetworkException) {
      return _RetryState(
        message: (error as NetworkException).message,
        onRetry: () => ref.invalidate(instructeurProfilProvider),
      );
    }
    return _RetryState(
      message: 'Impossible de charger l’espace instructeur.',
      onRetry: () => ref.invalidate(instructeurProfilProvider),
    );
  }
}

class _ActivationState extends ConsumerStatefulWidget {
  const _ActivationState();

  @override
  ConsumerState<_ActivationState> createState() => _ActivationStateState();
}

class _ActivationStateState extends ConsumerState<_ActivationState> {
  bool _activating = false;
  String? _errorMessage;

  Future<void> _activate() async {
    if (_activating) {
      return;
    }
    setState(() {
      _activating = true;
      _errorMessage = null;
    });
    try {
      await ref.read(instructeurActionsProvider).activerProfil();
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = error.message);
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
        setState(() => _activating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.pageMargin),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Symbols.co_present,
                size: 40,
                color: context.appColors.accent,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Devenir instructeur indépendant',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium
                    ?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Activez votre profil pour créer et gérer vos cours, suivre vos statistiques agrégées et publier votre contenu.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.error),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: _activating
                    ? 'Activation...'
                    : 'Devenir instructeur',
                icon: Symbols.person_add,
                onPressed: _activating ? null : _activate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard({required this.profile});

  final InstructeurProfil profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stats = ref.watch(instructeurStatistiquesProvider);
    final courses = ref.watch(instructeurCoursProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(instructeurCoursProvider);
        ref.invalidate(instructeurStatistiquesProvider);
        ref.invalidate(instructeurProfilProvider);
        try {
          await ref.read(instructeurCoursProvider.future);
          await ref.read(instructeurStatistiquesProvider.future);
        } catch (_) {
          // Les états d'erreur sont affichés par les sections concernées.
        }
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.lg,
          AppSpacing.pageMargin,
          AppSpacing.bottomNavClearance,
        ),
        children: [
          Row(
            children: [
              _InitialsAvatar(initiales: profile.initiales, size: 40),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Instructeur indépendant',
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    Text(
                      'Studio',
                      style: theme.textTheme.headlineMedium
                          ?.copyWith(color: scheme.onSurface),
                    ),
                  ],
                ),
              ),
              RoundIconButton(
                icon: Symbols.edit,
                tooltip: 'Modifier le profil',
                onPressed: () => _openProfileDialog(context, profile),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Statistiques',
                style: theme.textTheme.titleLarge
                    ?.copyWith(color: scheme.onSurface),
              ),
              Text(
                'Cours publiés uniquement',
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          stats.when(
            loading: () => const _SectionLoader(),
            error: (error, _) => _SectionError(
              message: _messageFor(error),
              onRetry: () => ref.invalidate(instructeurStatistiquesProvider),
            ),
            data: (lignes) =>
                _StatsGrid(global: StatistiquesGlobales.fromList(lignes)),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Mes cours',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(color: scheme.onSurface),
                ),
              ),
              PrimaryButton(
                label: 'Créer un cours',
                icon: Symbols.add,
                onPressed: () => context.push(AppRoutes.studioNouveauCours),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          courses.when(
            loading: () => const _SectionLoader(),
            error: (error, _) => _SectionError(
              message: _messageFor(error),
              onRetry: () => ref.invalidate(instructeurCoursProvider),
            ),
            data: (items) {
              if (items.isEmpty) {
                return _EmptyCourses(
                  onCreate: () => context.push(AppRoutes.studioNouveauCours),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.sm),
                    _CourseCard(
                      cours: items[i],
                      onOpen: () => context.push(
                        AppRoutes.studioModifierCoursPath(items[i].id),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Profil instructeur',
            style:
                theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ProfileCard(
            profile: profile,
            onEdit: () => _openProfileDialog(context, profile),
          ),
        ],
      ),
    );
  }

  Future<void> _openProfileDialog(
    BuildContext context,
    InstructeurProfil profile,
  ) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => ProfileEditDialog(profile: profile),
    );
    if (updated == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil mis à jour.')),
      );
    }
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.global});

  final StatistiquesGlobales global;

  @override
  Widget build(BuildContext context) {
    final note = global.noteMoyenne;
    final noteLabel = note == null ? '—' : '${_formatNumber(note)} ★';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Inscriptions actives',
                value: '${global.inscriptionsActives}',
                highlight: true,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StatCard(
                label: 'Taux de complétion',
                value: '${_formatNumber(global.tauxCompletionPourcent)} %',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Progression moy.',
                value:
                    '${_formatNumber(global.progressionMoyennePourcent)} %',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StatCard(
                label: 'Note · Abandon',
                value: '$noteLabel · —',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: highlight ? colors.accent : scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.cours, required this.onOpen});

  final InstructeurCours cours;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final (String label, StatusBadgeKind kind) = switch (cours.statut) {
      'publie' => ('Publié', StatusBadgeKind.publie),
      'brouillon' => ('Brouillon', StatusBadgeKind.brouillon),
      _ => ('Retiré', StatusBadgeKind.nonTermine),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusBadge(label: label, kind: kind),
          const SizedBox(height: AppSpacing.sm),
          Text(
            cours.titre,
            style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            cours.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            cours.metaLabel,
            style: theme.textTheme.labelSmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: SecondaryButton(
              label: cours.estPublie ? 'Gérer' : 'Éditer',
              onPressed: onOpen,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCourses extends StatelessWidget {
  const _EmptyCourses({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            'Vous n’avez pas encore de cours.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'Créer un cours',
            icon: Symbols.add,
            onPressed: onCreate,
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, required this.onEdit});

  final InstructeurProfil profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _InitialsAvatar(initiales: profile.initiales, size: 44),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  profile.nom,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: scheme.onSurface),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            profile.bio == null || profile.bio!.trim().isEmpty
                ? 'Aucune bio renseignée.'
                : profile.bio!,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (profile.photo != null && profile.photo!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              profile.photo!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: SecondaryButton(
              label: 'Modifier le profil',
              onPressed: onEdit,
            ),
          ),
        ],
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.initiales, required this.size});

  final String initiales;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.outlineVariant),
      ),
      alignment: Alignment.center,
      child: Text(
        initiales,
        style: theme.textTheme.titleMedium?.copyWith(
          color: context.appColors.accent,
        ),
      ),
    );
  }
}

class _SectionLoader extends StatelessWidget {
  const _SectionLoader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _SectionError extends StatelessWidget {
  const _SectionError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
        ),
        const SizedBox(height: AppSpacing.sm),
        SecondaryButton(label: 'Réessayer', onPressed: onRetry),
      ],
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.pageMargin),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: context.appColors.accent),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium
                    ?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(label: actionLabel, onPressed: onAction),
            ],
          ),
        ),
      ),
    );
  }
}

class _RetryState extends StatelessWidget {
  const _RetryState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.pageMargin),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: scheme.error),
            ),
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(label: 'Réessayer', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}

String _messageFor(Object error) {
  if (error is ApiException) {
    return error.message;
  }
  if (error is NetworkException) {
    return error.message;
  }
  return 'Impossible de charger les données.';
}

String _formatNumber(double value) {
  final rounded = (value * 10).round() / 10;
  if (rounded == rounded.roundToDouble()) {
    return rounded.toInt().toString();
  }
  return rounded.toStringAsFixed(1).replaceAll('.', ',');
}
