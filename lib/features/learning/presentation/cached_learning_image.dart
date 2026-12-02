import 'dart:typed_data';

import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/features/learning/domain/educational_material.dart';
import 'package:ecomind_parents/features/learning/domain/learning_repository.dart';
import 'package:flutter/material.dart';

class CachedLearningImage extends StatefulWidget {
  const CachedLearningImage({
    super.key,
    required this.material,
    this.iconSize = 48,
  });
  final EducationalMaterial material;
  final double iconSize;

  @override
  State<CachedLearningImage> createState() => _CachedLearningImageState();
}

class _CachedLearningImageState extends State<CachedLearningImage> {
  late Future<Uint8List?> image = getIt<LearningRepository>().getImage(
    widget.material,
  );

  @override
  void didUpdateWidget(CachedLearningImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.material.id != widget.material.id) {
      image = getIt<LearningRepository>().getImage(widget.material);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
    future: image,
    builder: (context, snapshot) {
      final bytes = snapshot.data;
      if (bytes != null) {
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _placeholder(context),
        );
      }
      return _placeholder(context);
    },
  );

  Widget _placeholder(BuildContext context) => Center(
    child: Icon(
      Icons.menu_book,
      size: widget.iconSize,
      color: Theme.of(context).colorScheme.primary,
    ),
  );
}
