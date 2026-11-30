import 'package:ecomind_parents/features/learning/domain/educational_material.dart';
import 'package:ecomind_parents/features/learning/domain/learning_repository.dart';
import 'package:ecomind_parents/features/learning/presentation/learning_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

Future<void> downloadLearningMaterial(EducationalMaterial current) =>
    const MethodChannel('ecomind/learning_download')
        .invokeMethod<void>('savePdf', {
          'title': current.title,
          'description': current.description,
          'content': current.content,
          'videoUrl': current.videoUrl,
          'sourceName': current.sourceName,
          'sourceUrl': current.sourceUrl,
          'author': current.author,
          'license': current.license,
        });

class MaterialDetailPage extends StatefulWidget {
  const MaterialDetailPage({
    super.key,
    required this.id,
    required this.repository,
  });
  final int id;
  final LearningRepository repository;
  @override
  State<MaterialDetailPage> createState() => _MaterialDetailPageState();
}

class _MaterialDetailPageState extends State<MaterialDetailPage> {
  EducationalMaterial? material;
  String? error;
  bool busy = false;
  WebViewController? videoController;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final result = await widget.repository.getMaterial(widget.id);
      if (!mounted) return;
      final id = _youtubeId(result.videoUrl);
      if (id != null) {
        videoController = WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..loadRequest(
            Uri.parse(
              'https://www.youtube-nocookie.com/embed/$id?playsinline=1&rel=0&controls=1',
            ),
          );
      }
      setState(() {
        material = result;
        error = null;
      });
    } catch (e) {
      if (mounted) setState(() => error = learningError(e));
    }
  }

  String? _youtubeId(String? url) {
    if (url == null || url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !(uri.host == 'youtube.com' ||
            uri.host == 'www.youtube.com' ||
            uri.host == 'youtu.be' ||
            uri.host == 'www.youtube-nocookie.com'))
      return null;
    final id = uri.host == 'youtu.be'
        ? uri.pathSegments.firstOrNull
        : uri.pathSegments.contains('embed')
        ? uri.pathSegments.lastOrNull
        : uri.queryParameters['v'];
    return id != null && RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(id)
        ? id
        : null;
  }

  Future<void> _favorite() async {
    final current = material!;
    try {
      final value = await widget.repository.toggleFavorite(current.id);
      if (mounted) setState(() => material = current.withFavorite(value));
    } catch (e) {
      _snack(learningError(e));
    }
  }

  Future<void> _download() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await downloadLearningMaterial(material!);
      _snack('Material guardado en Descargas/EcoMind');
    } catch (_) {
      _snack('No se pudo descargar el material');
    }
    if (mounted) setState(() => busy = false);
  }

  void _snack(String message) {
    if (mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
  }

  void _openSource(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) return;
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(uri);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Fuente original')),
          body: WebViewWidget(controller: controller),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final current = material;
    return Scaffold(
      appBar: AppBar(title: const Text('Material educativo')),
      body: current == null
          ? Center(
              child: error == null
                  ? const CircularProgressIndicator()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(error!),
                        TextButton(
                          onPressed: _load,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
            )
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                SizedBox(
                  height: 230,
                  child: current.imageUrl?.isNotEmpty == true
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            current.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.menu_book,
                              size: 80,
                              color: scheme.primary,
                            ),
                          ),
                        )
                      : Icon(Icons.menu_book, size: 80, color: scheme.primary),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        current.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (current.downloadable)
                      IconButton(
                        tooltip: 'Descargar PDF',
                        onPressed: busy ? null : _download,
                        icon: const Icon(Icons.download),
                      ),
                    IconButton(
                      tooltip: current.favorite
                          ? 'Quitar favorito'
                          : 'Agregar favorito',
                      onPressed: _favorite,
                      icon: Icon(
                        current.favorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: current.favorite
                            ? scheme.error
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(label: Text(materialLabel(current.materialType))),
                    Chip(label: Text(materialLabel(current.category))),
                  ],
                ),
                const SizedBox(height: 12),
                Text(current.description),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${current.durationMinutes} min',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                if (videoController != null) ...[
                  const SizedBox(height: 20),
                  Text('Video', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 220,
                    child: WebViewWidget(controller: videoController!),
                  ),
                ],
                const SizedBox(height: 24),
                Text(current.content),
                if (current.sourceName?.isNotEmpty == true) ...[
                  const SizedBox(height: 28),
                  const Divider(),
                  Text(
                    'Fuente y atribución',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: scheme.primary),
                  ),
                  Text(current.sourceName!),
                  if (current.author?.isNotEmpty == true)
                    Text('Autor: ${current.author}'),
                  if (current.license?.isNotEmpty == true)
                    Text(current.license!),
                  if (current.sourceUrl?.isNotEmpty == true)
                    TextButton(
                      onPressed: () => _openSource(current.sourceUrl!),
                      child: const Text('Abrir fuente original'),
                    ),
                ],
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
