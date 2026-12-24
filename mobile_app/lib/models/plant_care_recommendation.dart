class CareSource {
  final String title;
  final Uri url;

  const CareSource({required this.title, required this.url});
}

class PlantCareRecommendation {
  final String className;
  final String displayName;
  final String status;
  final String priority;
  final List<String> symptoms;
  final List<String> management;
  final List<String> prevention;
  final List<CareSource> sources;
  final String managementHeading;
  final String disclaimer;
  final String chemicalGuidance;
  final String localGuidance;
  final String reviewStatus;
  final String knowledgeBaseId;

  const PlantCareRecommendation._({
    required this.className,
    required this.displayName,
    required this.status,
    required this.priority,
    required this.symptoms,
    required this.management,
    required this.prevention,
    required this.sources,
    required this.managementHeading,
    required this.disclaimer,
    required this.chemicalGuidance,
    required this.localGuidance,
    required this.reviewStatus,
    required this.knowledgeBaseId,
  });

  static String _text(Map<String, dynamic> json, String key) {
    final value = json[key];

    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Invalid recommendation field: $key');
    }

    return value.trim();
  }

  static List<String> _items(Map<String, dynamic> json, String key) {
    final value = json[key];

    if (value is! List || value.isEmpty) {
      throw FormatException('Invalid recommendation list: $key');
    }

    final items = <String>[];

    for (final item in value) {
      if (item is! String || item.trim().isEmpty) {
        throw FormatException('Invalid recommendation item: $key');
      }

      items.add(item.trim());
    }

    return List<String>.unmodifiable(items);
  }

  factory PlantCareRecommendation.fromJson(
    Map<String, dynamic> json, {
    required String expectedClassName,
  }) {
    final className = _text(json, 'class_name');

    if (className != expectedClassName) {
      throw const FormatException(
        'Recommendation class does not match prediction.',
      );
    }

    final local = json['local_guidance'];

    if (local is! Map<String, dynamic>) {
      throw const FormatException('Invalid local guidance.');
    }

    final rawSources = json['sources'];

    if (rawSources is! List || rawSources.isEmpty) {
      throw const FormatException('Invalid source references.');
    }

    final sources = <CareSource>[];

    for (final source in rawSources) {
      if (source is! Map<String, dynamic>) {
        throw const FormatException('Invalid source reference.');
      }

      final url = Uri.tryParse(_text(source, 'url'));

      if (url == null ||
          url.scheme != 'https' ||
          url.host.isEmpty ||
          url.userInfo.isNotEmpty) {
        throw const FormatException('Unsafe source URL.');
      }

      sources.add(CareSource(title: _text(source, 'title'), url: url));
    }

    return PlantCareRecommendation._(
      className: className,
      displayName: _text(json, 'display_name'),
      status: _text(json, 'status'),
      priority: _text(json, 'priority'),
      symptoms: _items(json, 'symptoms'),
      management: _items(json, 'management'),
      prevention: _items(json, 'prevention'),
      sources: List<CareSource>.unmodifiable(sources),
      managementHeading: _text(json, 'management_heading'),
      disclaimer: _text(json, 'disclaimer'),
      chemicalGuidance: _text(json, 'chemical_guidance'),
      localGuidance: _text(local, 'text'),
      reviewStatus: _text(json, 'review_status'),
      knowledgeBaseId: _text(json, 'knowledge_base_id'),
    );
  }
}
