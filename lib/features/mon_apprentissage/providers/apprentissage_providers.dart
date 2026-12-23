import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/apprentissage_repository.dart';
import '../models/apprentissage.dart';

final apprentissageRepositoryProvider =
    Provider<ApprentissageRepository>((ref) {
  return ApprentissageRepository(apiClient: ref.watch(apiClientProvider));
});

/// Filtre actif dans « Mon apprentissage » (`null` = tous).
final myLearningFilterProvider =
    NotifierProvider<MyLearningFilterNotifier, String?>(
  MyLearningFilterNotifier.new,
);

class MyLearningFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? statut) => state = statut;
}

final myLearningProvider = FutureProvider<MyLearningData?>((ref) async {
  final user = await ref.watch(authControllerProvider.future);
  if (user == null) {
    return null;
  }
  final filter = ref.watch(myLearningFilterProvider);
  return ref.watch(apprentissageRepositoryProvider).fetchMyLearning(
        statut: filter,
      );
});

final progressionProvider =
    FutureProvider.family<ProgressionSummary, int>((ref, inscriptionId) async {
  return ref
      .watch(apprentissageRepositoryProvider)
      .fetchProgression(inscriptionId);
});

typedef LessonRequest = ({int inscriptionId, int leconId});

final lessonViewProvider =
    FutureProvider.family<LessonView, LessonRequest>((ref, request) async {
  return ref.watch(apprentissageRepositoryProvider).fetchLesson(
        inscriptionId: request.inscriptionId,
        leconId: request.leconId,
      );
});
