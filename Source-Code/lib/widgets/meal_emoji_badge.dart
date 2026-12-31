import 'package:material_ui/material_ui.dart';

class MealEmojiBadge extends StatelessWidget {
  const MealEmojiBadge({
    super.key,
    required this.emoji,
    required this.backgroundColor,
    this.size = 48,
    this.fontSize = 24,
    this.borderRadius = 14,
  });

  final String emoji;
  final Color backgroundColor;
  final double size;
  final double fontSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Text(emoji, style: TextStyle(fontSize: fontSize)),
    );
  }
}
