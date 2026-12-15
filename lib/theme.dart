import 'package:flutter/material.dart';

class AppColors {
  static const paper = Color(0xFFF3F0E8);
  static const ink = Color(0xFF1B1D22);
  static const muted = Color(0xFF5D5A52);
  static const line = Color(0xFFD6D1C4);
  static const dashed = Color(0xFFC9C3B4);
  static const faded = Color(0xFF8C877B);
  static const blue = Color(0xFF1D47B0);
  static const yellow = Color(0xFFFFD23F);
  static const dark = Color(0xFF111215);
  static const darkCard = Color(0xFF1F2126);
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.paper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.blue,
        primary: AppColors.blue,
        surface: AppColors.paper,
      ),
    );

/// La targa disegnata: bianca con le bande blu ai lati.
class PlateBadge extends StatelessWidget {
  const PlateBadge(this.text, {super.key, this.height = 18});
  final String text;
  final double height;

  @override
  Widget build(BuildContext context) {
    final band = height * 0.3;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(height * 0.15),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: band, color: AppColors.blue),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: height * 0.25),
            child: Text(
              text,
              style: TextStyle(
                fontSize: height * 0.58,
                fontWeight: FontWeight.w800,
                color: Colors.black,
                letterSpacing: height * 0.03,
              ),
            ),
          ),
          Container(width: band, color: AppColors.blue),
        ],
      ),
    );
  }
}
