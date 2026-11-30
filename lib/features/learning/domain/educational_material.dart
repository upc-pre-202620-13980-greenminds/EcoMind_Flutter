class EducationalMaterial {
  const EducationalMaterial({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.materialType,
    required this.category,
    this.imageUrl,
    this.videoUrl,
    required this.durationMinutes,
    required this.downloadable,
    required this.favorite,
    this.sourceName,
    this.sourceUrl,
    this.author,
    this.license,
    this.recommendedAge,
  });

  final int id;
  final String title, description, content, materialType, category;
  final String? imageUrl,
      videoUrl,
      sourceName,
      sourceUrl,
      author,
      license,
      recommendedAge;
  final int durationMinutes;
  final bool downloadable, favorite;

  factory EducationalMaterial.fromJson(Map<String, dynamic> json) =>
      EducationalMaterial(
        id: (json['id'] as num).toInt(),
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        content: json['content'] as String? ?? '',
        materialType: json['materialType'] as String? ?? 'TEXT',
        category: json['category'] as String? ?? 'ENVIRONMENT',
        imageUrl: json['imageUrl'] as String?,
        videoUrl: json['videoUrl'] as String?,
        durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
        downloadable: json['downloadable'] as bool? ?? false,
        favorite: json['favorite'] as bool? ?? false,
        sourceName: json['sourceName'] as String?,
        sourceUrl: json['sourceUrl'] as String?,
        author: json['author'] as String?,
        license: json['license'] as String?,
        recommendedAge: json['recommendedAge'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'content': content,
    'materialType': materialType,
    'category': category,
    'imageUrl': imageUrl,
    'videoUrl': videoUrl,
    'durationMinutes': durationMinutes,
    'downloadable': downloadable,
    'favorite': favorite,
    'sourceName': sourceName,
    'sourceUrl': sourceUrl,
    'author': author,
    'license': license,
    'recommendedAge': recommendedAge,
  };

  EducationalMaterial withFavorite(bool value) => EducationalMaterial(
    id: id,
    title: title,
    description: description,
    content: content,
    materialType: materialType,
    category: category,
    imageUrl: imageUrl,
    videoUrl: videoUrl,
    durationMinutes: durationMinutes,
    downloadable: downloadable,
    favorite: value,
    sourceName: sourceName,
    sourceUrl: sourceUrl,
    author: author,
    license: license,
    recommendedAge: recommendedAge,
  );
}

class LearningFilter {
  const LearningFilter({
    this.query = '',
    this.category,
    this.materialType,
    this.recommendedAge,
    this.minDurationMinutes,
    this.maxDurationMinutes,
    this.favoritesOnly = false,
    this.recentOnly = false,
  });
  final String query;
  final String? category, materialType, recommendedAge;
  final int? minDurationMinutes, maxDurationMinutes;
  final bool favoritesOnly, recentOnly;

  Map<String, String> get queryParameters => {
    'language': 'es',
    if (query.trim().isNotEmpty) 'query': query.trim(),
    if (category != null) 'category': category!,
    if (materialType != null) 'materialType': materialType!,
    if (recommendedAge != null) 'recommendedAge': recommendedAge!,
    if (minDurationMinutes != null) 'minDurationMinutes': '$minDurationMinutes',
    if (maxDurationMinutes != null) 'maxDurationMinutes': '$maxDurationMinutes',
  };
}

class TutorialProgress {
  const TutorialProgress({
    required this.currentStep,
    required this.totalSteps,
    required this.completed,
  });
  final int currentStep, totalSteps;
  final bool completed;
  factory TutorialProgress.fromJson(Map<String, dynamic> json) =>
      TutorialProgress(
        currentStep: (json['currentStep'] as num?)?.toInt() ?? 1,
        totalSteps: (json['totalSteps'] as num?)?.toInt() ?? 7,
        completed: json['completed'] as bool? ?? false,
      );
}
