import 'package:material_ui/material_ui.dart';

enum AppButtonVariant { primary, tonal, outlined }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    const padding = EdgeInsets.symmetric(horizontal: 18, vertical: 13);

    Widget button;
    switch (variant) {
      case AppButtonVariant.primary:
        button = icon != null
            ? FilledButton.icon(
                onPressed: onPressed,
                style: FilledButton.styleFrom(shape: shape, padding: padding),
                icon: Icon(icon, size: 18),
                label: Text(label),
              )
            : FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(shape: shape, padding: padding),
                child: Text(label),
              );
      case AppButtonVariant.tonal:
        button = icon != null
            ? FilledButton.tonalIcon(
                onPressed: onPressed,
                style: FilledButton.styleFrom(shape: shape, padding: padding),
                icon: Icon(icon, size: 18),
                label: Text(label),
              )
            : FilledButton.tonal(
                onPressed: onPressed,
                style: FilledButton.styleFrom(shape: shape, padding: padding),
                child: Text(label),
              );
      case AppButtonVariant.outlined:
        button = icon != null
            ? OutlinedButton.icon(
                onPressed: onPressed,
                style: OutlinedButton.styleFrom(shape: shape, padding: padding),
                icon: Icon(icon, size: 18),
                label: Text(label),
              )
            : OutlinedButton(
                onPressed: onPressed,
                style: OutlinedButton.styleFrom(shape: shape, padding: padding),
                child: Text(label),
              );
    }

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
