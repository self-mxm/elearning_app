import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// Barre de progression : piste `surfaceContainerHigh`, remplissage citron.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value})
      : assert(value >= 0 && value <= 1);

  /// Valeur entre 0 et 1.
  final double value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: AppMotion.surfaceEnter,
      curve: AppMotion.surfaceEnterCurve,
      builder: (context, animated, child) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Container(
            height: 8,
            color: scheme.surfaceContainerHigh,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: animated.clamp(0, 1),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );
      },
    );
  }
}
