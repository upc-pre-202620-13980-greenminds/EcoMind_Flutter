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
      if (mounted) {
        setState(() {
          progress = value;
          confirmation = value.completed;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'No se pudo guardar el avance. Inténtalo otra vez.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = progress;
    if (value == null || value.completed && !confirmation) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final step = steps[(value.currentStep - 1).clamp(0, steps.length - 1)];

    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.76),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Material(
                  elevation: 24,
                  color: scheme.surfaceContainerHigh,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 26),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.eco, size: 22, color: scheme.primary),
                            const SizedBox(width: 7),
                            Text(
                              'EcoMind',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.primary,
                              ),
                            ),
                            const Spacer(),
                            if (!confirmation)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '\${value.currentStep} / \${value.totalSteps}',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        if (!confirmation) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: value.currentStep / value.totalSteps,
                              minHeight: 6,
                              backgroundColor: scheme.outlineVariant,
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(height: 26),
                        ],
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          switchInCurve: Curves.easeOut,
                          transitionBuilder: (child, animation) =>
                              FadeTransition(opacity: animation, child: child),
                          child: confirmation
                              ? Column(
                                  key: const ValueKey('confirmation'),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _iconBadge(Icons.check_rounded, scheme),
                                    const SizedBox(height: 20),
                                    Text(
                                      '¡Tutorial completado!',
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: scheme.primary,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Ya conoces las funciones principales de EcoMind.',
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            height: 1.5,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 26),
                                    _actionButton(
                                      label: 'Comenzar',
                                      onPressed: () =>
                                          setState(() => confirmation = false),
                                    ),
                                  ],
                                )
                              : Column(
                                  key: ValueKey(value.currentStep),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _iconBadge(step.$1, scheme),
                                    const SizedBox(height: 22),
                                    Text(
                                      step.$2,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontSize: 23,
                                            fontWeight: FontWeight.w700,
                                            color: scheme.onSurface,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      step.$3,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontSize: 14,
                                            height: 1.55,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                    if (error != null) ...[
                                      const SizedBox(height: 14),
                                      Text(
                                        error!,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: scheme.error),
                                      ),
                                    ],
                                    const SizedBox(height: 26),
                                    _actionButton(
                                      label:
                                          value.currentStep >= value.totalSteps
                                          ? 'Finalizar'
                                          : 'Siguiente',
                                      onPressed: busy ? null : _next,
                                      loading: busy,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Completa los pasos en orden para continuar',
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconBadge(IconData icon, ColorScheme scheme) => Container(
    width: 104,
    height: 104,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: scheme.primaryContainer,
      border: Border.all(color: scheme.primary.withValues(alpha: 0.45)),
    ),
    child: Center(
      child: Container(
        width: 78,
        height: 78,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.primary.withValues(alpha: 0.14),
        ),
        child: Icon(icon, size: 44, color: scheme.primary),
      ),
    ),
  );

  Widget _actionButton({
    required String label,
    required VoidCallback? onPressed,
    bool loading = false,
  }) => SizedBox(
    width: double.infinity,
    height: 52,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    ),
  );
}
