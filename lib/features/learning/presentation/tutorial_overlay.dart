import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/features/learning/domain/educational_material.dart';
import 'package:ecomind_parents/features/learning/domain/learning_repository.dart';
import 'package:flutter/material.dart';

class TutorialOverlay extends StatefulWidget {
  const TutorialOverlay({super.key});
  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<TutorialOverlay> {
  final LearningRepository repository = getIt<LearningRepository>();
  TutorialProgress? progress;
  bool busy = false, confirmation = false;
  String? error;

  static const steps = <(IconData, String, String)>[
    (
      Icons.eco,
      '¡Bienvenido a EcoMind!',
      'Hagamos un recorrido rápido para mostrarte el camino.',
    ),
    (
      Icons.flag,
      'Misiones',
      'Completa desafíos y gana recompensas mientras ayudas al planeta.',
    ),
    (
      Icons.person,
      'Perfil',
      'Sigue tu progreso, tus logros y tu impacto ecológico.',
    ),
    (
      Icons.groups,
      'Comunidad',
      'Conecta con otras personas y comparte tu viaje sostenible.',
    ),
    (
      Icons.store,
      'Tienda',
      'Personaliza tu experiencia con avatares, cosméticos y potenciadores.',
    ),
    (
      Icons.menu_book,
      'Aprendizaje',
      'Explora materiales educativos sobre sostenibilidad y guarda tus favoritos.',
    ),
    (
      Icons.eco,
      '¡Estás listo!',
      'Comienza tu recorrido y marca la diferencia para nuestro planeta.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final value = await repository.getTutorialProgress();
      if (mounted) setState(() => progress = value);
    } catch (_) {
      /* The tutorial must not block the app on network failure. */
    }
  }

  Future<void> _next() async {
    if (busy || progress == null) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final value = progress!.currentStep >= progress!.totalSteps
          ? await repository.completeTutorial()
          : await repository.nextTutorialStep();
      if (mounted)
        setState(() {
          progress = value;
          confirmation = value.completed;
        });
    } catch (_) {
      if (mounted)
        setState(
          () => error = 'No se pudo guardar el avance. Inténtalo otra vez.',
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = progress;
    if (value == null || value.completed && !confirmation)
      return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final step = steps[(value.currentStep - 1).clamp(0, steps.length - 1)];
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black54,
        child: Center(
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (confirmation) ...[
                    Icon(Icons.check_circle, color: scheme.primary, size: 64),
                    const SizedBox(height: 16),
                    Text(
                      '¡Tutorial completado!',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ya conoces las funciones principales de EcoMind.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => setState(() => confirmation = false),
                      child: const Text('Comenzar'),
                    ),
                  ] else ...[
                    Text('${value.currentStep} / ${value.totalSteps}'),
                    const SizedBox(height: 18),
                    Icon(step.$1, size: 70, color: scheme.primary),
                    const SizedBox(height: 18),
                    Text(
                      step.$2,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(color: scheme.primary),
                    ),
                    const SizedBox(height: 10),
                    Text(step.$3, textAlign: TextAlign.center),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          error!,
                          style: TextStyle(color: scheme.error),
                        ),
                      ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: busy ? null : _next,
                        child: Text(
                          value.currentStep >= value.totalSteps
                              ? 'Finalizar'
                              : 'Siguiente',
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Completa los pasos en orden para continuar',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
