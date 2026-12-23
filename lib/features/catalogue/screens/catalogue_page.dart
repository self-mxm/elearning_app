import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/course_card.dart';
import '../../../shared/widgets/filter_chip.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../models/cours.dart';
import '../providers/catalogue_providers.dart';

/// Écran Catalogue des cours publiés (maquette `catalogue_des_cours/`).
class CataloguePage extends ConsumerStatefulWidget {
  const CataloguePage({super.key, this.onCourseTap});

  final ValueChanged<int>? onCourseTap;

  @override
  ConsumerState<CataloguePage> createState() => _CataloguePageState();
}

class _CataloguePageState extends ConsumerState<CataloguePage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _promptTagFilter(String? currentTag) async {
    final controller = TextEditingController(text: currentTag ?? '');
    final result = await showDialog<String?>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final scheme = theme.colorScheme;
        return AlertDialog(
          backgroundColor: scheme.surfaceContainer,
          title: Text(
            'Filtrer par tag',
            style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
          ),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Ex. flutter, mobile…',
              filled: true,
              fillColor: scheme.surfaceContainerHigh,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.field),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
            ),
          ),
          actions: [
            SecondaryButton(
              label: 'Effacer',
              onPressed: () => Navigator.of(dialogContext).pop(''),
            ),
            SecondaryButton(
              label: 'Appliquer',
              onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (result != null && mounted) {
      ref.read(catalogueFiltersProvider.notifier).setTag(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final filters = ref.watch(catalogueFiltersProvider);
    final catalogue = ref.watch(catalogueProvider);
    final notifier = ref.read(catalogueFiltersProvider.notifier);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(catalogueProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.lg,
              AppSpacing.pageMargin,
              AppSpacing.bottomNavClearance,
            ),
            children: [
              Text(
                'Catalogue',
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _searchController,
                onSubmitted: notifier.setQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Rechercher par titre, tag ou sujet…',
                  prefixIcon: Icon(
                    Symbols.search,
                    color: scheme.onSurfaceVariant,
                  ),
                  filled: true,
                  fillColor: scheme.surfaceContainer,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    AppFilterChip(
                      label: 'Tous',
                      selected: filters.langue == null &&
                          filters.niveau == null &&
                          filters.tag == null &&
                          filters.dureeMax == null,
                      onTap: () {
                        _searchController.clear();
                        notifier.reset();
                      },
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppFilterChip(
                      label: 'Français',
                      selected: filters.langue == 'fr',
                      onTap: () => notifier.toggleLangue('fr'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppFilterChip(
                      label: '< 5h',
                      icon: Symbols.schedule,
                      selected: filters.dureeMax == 300,
                      onTap: () => notifier.toggleDureeMax(300),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppFilterChip(
                      label: 'Débutant',
                      selected: filters.niveau == 'debutant',
                      onTap: () => notifier.toggleNiveau('debutant'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppFilterChip(
                      label: 'Intermédiaire',
                      selected: filters.niveau == 'intermediaire',
                      onTap: () => notifier.toggleNiveau('intermediaire'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppFilterChip(
                      label: filters.tag != null ? 'Tag : ${filters.tag}' : 'Tag',
                      selected: filters.tag != null,
                      onTap: () => _promptTagFilter(filters.tag),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              catalogue.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => Column(
                  children: [
                    Text(
                      _messageFor(error),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(color: scheme.error),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SecondaryButton(
                      label: 'Réessayer',
                      onPressed: () => ref.invalidate(catalogueProvider),
                    ),
                  ],
                ),
                data: (courses) {
                  if (courses.isEmpty) {
                    return Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                      child: Text(
                        'Aucun cours publié ne correspond à vos critères.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  }
                  return _CourseList(
                    courses: courses,
                    onCourseTap: widget.onCourseTap,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _messageFor(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    if (error is NetworkException) {
      return error.message;
    }
    return 'Impossible de charger le catalogue.';
  }
}

class _CourseList extends StatelessWidget {
  const _CourseList({required this.courses, this.onCourseTap});

  final List<CoursSummary> courses;
  final ValueChanged<int>? onCourseTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Cours publiés',
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            Text(
              '${courses.length} disponible${courses.length > 1 ? 's' : ''}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < courses.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          CourseCard(
            title: courses[i].titre,
            subtitle: courses[i].description,
            meta: courses[i].dureeLabel,
            rating: courses[i].ratingLabel,
            highlighted: i == 0,
            onTap: onCourseTap == null
                ? null
                : () => onCourseTap!(courses[i].id),
          ),
        ],
      ],
    );
  }
}
