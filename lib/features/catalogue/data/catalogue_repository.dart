import '../../../core/network/api_client.dart';
import '../models/cours.dart';

/// Filtres de recherche du catalogue public.
class CatalogueFilters {
  const CatalogueFilters({
    this.q = '',
    this.langue,
    this.niveau,
    this.tag,
    this.dureeMax,
  });

  final String q;
  final String? langue;
  final String? niveau;
  final String? tag;
  final int? dureeMax;

  CatalogueFilters copyWith({
    String? q,
    String? langue,
    bool clearLangue = false,
    String? niveau,
    bool clearNiveau = false,
    String? tag,
    bool clearTag = false,
    int? dureeMax,
    bool clearDureeMax = false,
  }) {
    return CatalogueFilters(
      q: q ?? this.q,
      langue: clearLangue ? null : (langue ?? this.langue),
      niveau: clearNiveau ? null : (niveau ?? this.niveau),
      tag: clearTag ? null : (tag ?? this.tag),
      dureeMax: clearDureeMax ? null : (dureeMax ?? this.dureeMax),
    );
  }

  String toQueryString() {
    final params = <String, String>{};
    if (q.trim().isNotEmpty) {
      params['q'] = q.trim();
    }
    if (langue != null && langue!.isNotEmpty) {
      params['langue'] = langue!;
    }
    if (niveau != null && niveau!.isNotEmpty) {
      params['niveau'] = niveau!;
    }
    if (tag != null && tag!.isNotEmpty) {
      params['tag'] = tag!;
    }
    if (dureeMax != null) {
      params['duree_max'] = dureeMax.toString();
    }
    if (params.isEmpty) {
      return '';
    }
    return '?${Uri(queryParameters: params).query}';
  }

  @override
  bool operator ==(Object other) {
    return other is CatalogueFilters &&
        other.q == q &&
        other.langue == langue &&
        other.niveau == niveau &&
        other.tag == tag &&
        other.dureeMax == dureeMax;
  }

  @override
  int get hashCode => Object.hash(q, langue, niveau, tag, dureeMax);
}

/// Appels HTTP du catalogue public (sans jeton requis).
class CatalogueRepository {
  CatalogueRepository({required this._apiClient});

  final ApiClient _apiClient;

  Future<List<CoursSummary>> fetchCatalogue(CatalogueFilters filters) async {
    final data = await _apiClient.get('cours${filters.toQueryString()}');
    if (data is! List) {
      throw const FormatException('Réponse catalogue invalide.');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(CoursSummary.fromJson)
        .toList(growable: false);
  }

  Future<CoursDetail> fetchCourseDetail(int coursId) async {
    final data = await _apiClient.get('cours/$coursId');
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Réponse fiche cours invalide.');
    }
    return CoursDetail.fromJson(data);
  }
}
