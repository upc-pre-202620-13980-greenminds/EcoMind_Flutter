import 'package:ecomind_parents/features/learning/domain/educational_material.dart';
import 'package:flutter/material.dart';

/// Mirrors Android's dedicated Learning filters screen while using Flutter's theme.
class LearningFiltersPage extends StatefulWidget {
  const LearningFiltersPage({super.key, required this.initial});
  final LearningFilter initial;

  @override
  State<LearningFiltersPage> createState() => _LearningFiltersPageState();
}

class _LearningFiltersPageState extends State<LearningFiltersPage> {
  late final TextEditingController query = TextEditingController(
    text: widget.initial.query,
  );
  late bool favoritesOnly = widget.initial.favoritesOnly;
  late bool recentOnly = widget.initial.recentOnly;
  late String? category = widget.initial.category;
  late String? type = widget.initial.materialType;
  late String? age = widget.initial.recommendedAge;
  late int? minDuration = widget.initial.minDurationMinutes;
  late int? maxDuration = widget.initial.maxDurationMinutes;

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  void _apply() => Navigator.of(context).pop(
    LearningFilter(
      query: query.text,
      category: category,
      materialType: type,
      recommendedAge: age,
      minDurationMinutes: minDuration,
      maxDurationMinutes: maxDuration,
      favoritesOnly: favoritesOnly,
      recentOnly: recentOnly,
    ),
  );

  Widget _choice(String label, bool selected, VoidCallback onTap) => ListTile(
    dense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
    title: Text(label),
    trailing: Icon(
      selected ? Icons.check_circle : Icons.radio_button_unchecked,
      size: 21,
      color: selected
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).colorScheme.onSurfaceVariant,
    ),
    onTap: onTap,
  );

  Widget _section(
    String title,
    bool initiallyExpanded,
    List<Widget> children,
  ) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ExpansionTile(
      key: PageStorageKey(title),
      initiallyExpanded: initiallyExpanded,
      title: Text(title),
      childrenPadding: const EdgeInsets.only(bottom: 8),
      children: children,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filtros')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  TextField(
                    controller: query,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _apply(),
                    decoration: InputDecoration(
                      hintText: 'Buscar materiales',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _choice(
                    'Favoritos',
                    favoritesOnly,
                    () => setState(() {
                      favoritesOnly = !favoritesOnly;
                      if (favoritesOnly) recentOnly = false;
                    }),
                  ),
                  _choice(
                    'Vistos recientemente',
                    recentOnly,
                    () => setState(() {
                      recentOnly = !recentOnly;
                      if (recentOnly) favoritesOnly = false;
                    }),
                  ),
                  const SizedBox(height: 12),
                  _section('Categorías temáticas', category != null, [
                    _choice(
                      'Todas',
                      category == null,
                      () => setState(() => category = null),
                    ),
                    for (final item in const {
                      'RECYCLE': 'Reciclaje',
                      'ENERGY': 'Energía',
                      'WATER': 'Agua',
                      'ENVIRONMENT': 'Ambiente',
                    }.entries)
                      _choice(
                        item.value,
                        category == item.key,
                        () => setState(
                          () =>
                              category = category == item.key ? null : item.key,
                        ),
                      ),
                  ]),
                  _section('Tipo', true, [
                    for (final item in const {
                      'VIDEO': 'Video',
                      'TEXT': 'Texto',
                      'INFOGRAPHIC': 'Infografía',
                    }.entries)
                      _choice(
                        item.value,
                        type == item.key,
                        () => setState(
                          () => type = type == item.key ? null : item.key,
                        ),
                      ),
                  ]),
                  _section('Edad recomendada', age != null, [
                    for (final item in const {
                      'CHILDREN': 'Niños',
                      'TEENS': 'Adolescentes',
                      'ALL': 'Todas las edades',
                    }.entries)
                      _choice(
                        item.value,
                        age == item.key,
                        () => setState(
                          () => age = age == item.key ? null : item.key,
                        ),
                      ),
                  ]),
                  _section(
                    'Tiempo estimado',
                    minDuration != null || maxDuration != null,
                    [
                      _choice(
                        'Menos de 5 minutos',
                        maxDuration == 4,
                        () => setState(() {
                          minDuration = null;
                          maxDuration = maxDuration == 4 ? null : 4;
                        }),
                      ),
                      _choice(
                        '5 a 10 minutos',
                        minDuration == 5 && maxDuration == 10,
                        () => setState(() {
                          final selected =
                              minDuration == 5 && maxDuration == 10;
                          minDuration = selected ? null : 5;
                          maxDuration = selected ? null : 10;
                        }),
                      ),
                      _choice(
                        'Más de 10 minutos',
                        minDuration == 11,
                        () => setState(() {
                          minDuration = minDuration == 11 ? null : 11;
                          maxDuration = null;
                        }),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _apply,
                  child: const Text('Aplicar'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
