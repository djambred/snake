import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF2196F3);
  static const Color primaryDark = Color(0xFF1976D2);
  static const Color primaryLight = Color(0xFF64B5F6);
  
  // Secondary Colors
  static const Color secondary = Color(0xFF4CAF50);
  static const Color secondaryDark = Color(0xFF388E3C);
  static const Color secondaryLight = Color(0xFF81C784);
  
  // Accent Colors
  static const Color accent = Color(0xFFFF9800);
  static const Color accentDark = Color(0xFFF57C00);
  static const Color accentLight = Color(0xFFFFB74D);
  
  // Background Colors
  static const Color background = Color(0xFFF5F5F5);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFFE0E0E0);
  
  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);
  
  // Game-specific Colors
  static const Color diceBackground = Color(0xFFFFFFFF);
  static const Color diceBorder = Color(0xFF000000);
  static const Color diceDots = Color(0xFF000000);
  
  // Board Colors
  static const Color boardLight = Color(0xFFE3F2FD);
  static const Color boardDark = Color(0xFF90CAF9);
  static const Color boardBorder = Color(0xFF1976D2);
  
  // Player Colors
  static const Color player1 = Color(0xFFFF5252);
  static const Color player2 = Color(0xFF448AFF);
  static const Color player3 = Color(0xFF69F0AE);
  static const Color player4 = Color(0xFFFFD740);
  
  // Special Cell Colors
  static const Color snakeCell = Color(0xFFFF5252);
  static const Color ladderCell = Color(0xFF4CAF50);
  static const Color infectionCell = Color(0xFFFF7043);
  static const Color treatmentCell = Color(0xFF66BB6A);
  static const Color preventionCell = Color(0xFF42A5F5);
  static const Color normalCell = Color(0xFFFFFFFF);
  
  // Health Bar Colors
  static const Color healthHigh = Color(0xFF4CAF50);
  static const Color healthMedium = Color(0xFFFF9800);
  static const Color healthLow = Color(0xFFF44336);
  static const Color healthCritical = Color(0xFFD32F2F);
  
  // TB Education Colors
  static const Color tbPrimary = Color(0xFF1976D2);
  static const Color tbSecondary = Color(0xFF388E3C);
  static const Color tbWarning = Color(0xFFF57C00);
  static const Color tbDanger = Color(0xFFD32F2F);
  static const Color tbInfo = Color(0xFF0288D1);
  
  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, accentDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient healthGradient = LinearGradient(
    colors: [healthHigh, healthMedium, healthLow],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  
  // Shadow Colors
  static const Color shadow = Color(0x1A000000);
  static const Color shadowDark = Color(0x33000000);
  
  // Overlay Colors
  static const Color overlay = Color(0x80000000);
  static const Color overlayLight = Color(0x40000000);
  
  // Border Colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderDark = Color(0xFF424242);
  
  // Divider Colors
  static const Color divider = Color(0xFFBDBDBD);
  static const Color dividerDark = Color(0xFF424242);
  
  // Disabled Colors
  static const Color disabled = Color(0xFFBDBDBD);
  static const Color disabledDark = Color(0xFF424242);
  
  // Shimmer Colors
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);
  
  // Chart Colors
  static const List<Color> chartColors = [
    Color(0xFF2196F3),
    Color(0xFF4CAF50),
    Color(0xFFFF9800),
    Color(0xFFE91E63),
    Color(0xFF9C27B0),
    Color(0xFF00BCD4),
    Color(0xFFFFEB3B),
    Color(0xFF795548),
  ];
  
  // Utility Methods
  static Color withOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }
  
  static Color getHealthColor(int health) {
    if (health >= 75) return healthHigh;
    if (health >= 50) return healthMedium;
    if (health >= 25) return healthLow;
    return healthCritical;
  }
  
  static Color getPlayerColor(int playerIndex) {
    const colors = [player1, player2, player3, player4];
    return colors[playerIndex % colors.length];
  }
  
  static LinearGradient getHealthGradient(int health) {
    if (health >= 75) {
      return const LinearGradient(
        colors: [healthHigh, Color(0xFF81C784)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    } else if (health >= 50) {
      return const LinearGradient(
        colors: [healthMedium, Color(0xFFFFB74D)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    } else if (health >= 25) {
      return const LinearGradient(
        colors: [healthLow, Color(0xFFE57373)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    } else {
      return const LinearGradient(
        colors: [healthCritical, Color(0xFFD32F2F)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    }
  }
}