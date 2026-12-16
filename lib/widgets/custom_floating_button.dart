// lib/widgets/gradient_fab.dart
import 'package:material_ui/material_ui.dart';

class GradientFAB extends StatelessWidget {
  final VoidCallback onPressed;

  const GradientFAB({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      width: 56,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF22B5B6), // Teal
            Color(0xFF1E6AA8), // Ocean Blue
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x6622B5B6),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: const Center(
            child: Icon(Icons.add, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}
