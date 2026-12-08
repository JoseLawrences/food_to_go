
import 'package:flutter/material.dart';

class LowFiCard extends StatelessWidget {
  final Widget child;

  const LowFiCard({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(
          color: colors.outline,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: child,
    );
  }
}

class WireframeImage extends StatelessWidget {
  const WireframeImage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: 65,
      height: 65,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        border: Border.all(
          color: colors.outline,
        ),
      ),
      child: Icon(
        Icons.image_outlined,
        color: colors.onSurfaceVariant,
        size: 30,
      ),
    );
  }
}

class WireframeButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const WireframeButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.onSurface,
        side: BorderSide(
          color: colors.outline,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
      ),
      child: Text(label),
    );
  }
}
