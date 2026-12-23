import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/catalogue_repository.dart';
import '../models/cours.dart';

final catalogueRepositoryProvider = Provider<CatalogueRepository>((ref) {
  return CatalogueRepository(apiClient: ref.watch(apiClientProvider));
});

final catalogueFiltersProvider =
    NotifierProvider<CatalogueFiltersNotifier, CatalogueFilters>(
  CatalogueFiltersNotifier.new,
);

class CatalogueFiltersNotifier extends Notifier<CatalogueFilters> {
  @override
  CatalogueFilters build() => const CatalogueFilters();

  void setQuery(String q) => state = state.copyWith(q: q);

  void toggleLangue(String langue) {
    state = state.langue == langue
        ? state.copyWith(clearLangue: true)
        : state.copyWith(langue: langue);
  }

  void toggleNiveau(String niveau) {
    state = state.niveau == niveau
        ? state.copyWith(clearNiveau: true)
        : state.copyWith(niveau: niveau);
  }

  void toggleDureeMax(int minutes) {
    state = state.dureeMax == minutes
        ? state.copyWith(clearDureeMax: true)
        : state.copyWith(dureeMax: minutes);
  }

  void setTag(String? tag) {
    final cleaned = tag?.trim() ?? '';
    state = cleaned.isEmpty
        ? state.copyWith(clearTag: true)
        : state.copyWith(tag: cleaned);
  }

  void reset() => state = const CatalogueFilters();
}

final catalogueProvider = FutureProvider<List<CoursSummary>>((ref) async {
  final filters = ref.watch(catalogueFiltersProvider);
  return ref.watch(catalogueRepositoryProvider).fetchCatalogue(filters);
});

final courseDetailProvider =
    FutureProvider.family<CoursDetail, int>((ref, coursId) async {
  return ref.watch(catalogueRepositoryProvider).fetchCourseDetail(coursId);
});
