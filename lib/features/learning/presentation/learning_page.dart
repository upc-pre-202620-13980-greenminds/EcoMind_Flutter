import 'dart:async';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/features/learning/domain/educational_material.dart';
import 'package:ecomind_parents/features/learning/domain/learning_repository.dart';
import 'package:ecomind_parents/features/learning/presentation/material_detail_page.dart';
import 'package:ecomind_parents/features/learning/presentation/learning_filters_page.dart';
import 'package:ecomind_parents/features/learning/presentation/cached_learning_image.dart';
import 'package:flutter/material.dart';

String learningError(Object error) =>
    error is ApiException && error.message.isNotEmpty
    ? error.message
    : error is StateError
    ? error.message
    : 'No se pudieron cargar los materiales.';

String materialLabel(String value) => switch (value) {
  'TEXT' => 'Texto',
  'VIDEO' => 'Video',
  'INFOGRAPHIC' => 'Infografía',
  'RECYCLE' => 'Reciclaje',
  'ENERGY' => 'Energía',
  'WATER' => 'Agua',
  'ENVIRONMENT' => 'Ambiente',
  _ => value,
};

class LearningPage extends StatefulWidget {
  const LearningPage({super.key, this.favoritesOnly = false});
  final bool favoritesOnly;
  @override
  State<LearningPage> createState() => _LearningPageState();
}

class _LearningPageState extends State<LearningPage> {
  final LearningRepository repository = getIt<LearningRepository>();
  final TextEditingController searchController = TextEditingController();
  Timer? debounce;
  int requestId = 0;
  List<EducationalMaterial> materials = [];
  late bool favoritesOnly = widget.favoritesOnly;
  bool recentOnly = false, loading = true;
  String? category, type, age, error;
  int? minDuration, maxDuration;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  LearningFilter get filter => LearningFilter(
    query: searchController.text,
    category: category,
    materialType: type,
    recommendedAge: age,
    minDurationMinutes: minDuration,
    maxDurationMinutes: maxDuration,
    favoritesOnly: favoritesOnly,
    recentOnly: recentOnly,
  );

  Future<void> _load() async {
    final id = ++requestId;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await repository.getMaterials(filter);
      if (mounted && id == requestId)
        setState(() {
          materials = result;
          loading = false;
        });
    } catch (e) {
      if (mounted && id == requestId) {
        setState(() {
          loading = false;
          error = learningError(e);
        });
        if (materials.isNotEmpty)
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error!)));
      }
    }
  }

  Future<void> _favorite(EducationalMaterial material) async {
    try {
      final value = await repository.toggleFavorite(material.id);
      if (!mounted) return;
      setState(() {
        materials = materials
            .map(
              (item) =>
                  item.id == material.id ? item.withFavorite(value) : item,
            )
            .where((item) => !favoritesOnly || item.favorite)
            .toList();
      });
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(learningError(e))));
    }
  }

  Future<void> _open(EducationalMaterial material) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            MaterialDetailPage(id: material.id, repository: repository),
      ),
    );
    if (mounted) _load();
  }

  Future<void> _download(EducationalMaterial material) async {
    try {
      await downloadLearningMaterial(material);
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Material guardado en Descargas/EcoMind'),
          ),
        );
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo descargar el material')),
        );
    }
  }

  Future<void> _filters() async {
    final selected = await Navigator.of(context).push<LearningFilter>(
      MaterialPageRoute(builder: (_) => LearningFiltersPage(initial: filter)),
    );
    if (selected == null || !mounted) return;
    searchController.text = selected.query;
    setState(() {
      favoritesOnly = selected.favoritesOnly;
      recentOnly = selected.recentOnly;
      category = selected.category;
      type = selected.materialType;
      age = selected.recommendedAge;
      minDuration = selected.minDurationMinutes;
      maxDuration = selected.maxDurationMinutes;
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.favoritesOnly ? 'Materiales favoritos' : 'Aprendizaje',
        ),
      ),
      body: Column(
        children: [
          if (!widget.favoritesOnly)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: searchController,
                onChanged: (_) {
                  debounce?.cancel();
                  debounce = Timer(const Duration(milliseconds: 250), _load);
                },
                decoration: InputDecoration(
                  hintText: 'Buscar materiales',
                  prefixIcon: IconButton(
                    icon: const Icon(Icons.tune),
                    tooltip: 'Filtros',
                    onPressed: _filters,
                  ),
                  suffixIcon: loading && materials.isNotEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : const Icon(Icons.search),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          Expanded(
            child: loading && materials.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : error != null && materials.isEmpty
                ? _message(error!, retry: _load)
                : materials.isEmpty
                ? _message(
                    widget.favoritesOnly || favoritesOnly
                        ? 'Aún no tienes materiales favoritos.'
                        : 'No se encontraron materiales',
                  )
                : RefreshIndicator(
                    onRefresh: _load,
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: materials.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            mainAxisExtent: 285,
                          ),
                      itemBuilder: (context, index) {
                        final material = materials[index];
                        return MaterialCard(
                          material: material,
                          onOpen: () => _open(material),
                          onFavorite: () => _favorite(material),
                          onDownload: () => _download(material),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _message(String value, {VoidCallback? retry}) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, textAlign: TextAlign.center),
        if (retry != null)
          TextButton(onPressed: retry, child: const Text('Reintentar')),
      ],
    ),
  );
}

class MaterialCard extends StatelessWidget {
  const MaterialCard({
    super.key,
    required this.material,
    required this.onOpen,
    required this.onFavorite,
    required this.onDownload,
  });
  final EducationalMaterial material;
  final VoidCallback onOpen, onFavorite, onDownload;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 110,
              width: double.infinity,
              child: CachedLearningImage(
                key: ValueKey(material.id),
                material: material,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            material.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (material.downloadable)
                          IconButton(
                            tooltip: 'Descargar PDF',
                            onPressed: onDownload,
                            iconSize: 20,
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.download),
                          ),
                        IconButton(
                          onPressed: onFavorite,
                          iconSize: 20,
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            material.favorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: material.favorite
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${materialLabel(material.materialType)} · ${materialLabel(material.category)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: scheme.primary),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        material.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${material.durationMinutes} min',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
}
