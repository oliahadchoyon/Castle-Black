import 'package:flutter/material.dart';

class CB {
  static bool get isDark => _darkMode;
  static bool _darkMode = true;
  static void setTheme(bool dark) => _darkMode = dark;

  static Color get cyan => const Color(0xFF00F2FF);
  static Color get magenta => const Color(0xFFBC00FF);
  static Color get neonGreen => const Color(0xFF39FF14);

  static Color get bg => isDark ? const Color(0xFF050608) : const Color(0xFFF0F8FF);
  static Color get surface => isDark ? const Color(0xFF0E1218) : Colors.white;
  static Color get surface2 => isDark ? const Color(0xFF141A21) : const Color(0xFFE6F0F8);
  static Color get surface3 => isDark ? const Color(0xFF1D2630) : const Color(0xFFD9E9F5);
  static Color get surface4 => isDark ? const Color(0xFF25303D) : const Color(0xFFCDDEF0);

  static Color get border => isDark ? const Color(0x3300F2FF) : const Color(0x1A0066FF);
  static Color get border2 => isDark ? const Color(0x4D00F2FF) : const Color(0x260066FF);
  static Color get border3 => isDark ? const Color(0x66BC00FF) : const Color(0x330066FF);

  static const steelDark = Color(0xFF334155);
  static const steel = Color(0xFF475569);
  static const steelMid = Color(0xFF64748B);
  static const steelLight = Color(0xFF94A3B8);
  static const silver = Color(0xFFCBD5E1);
  static const silverBright = Color(0xFFF1F5F9);

  static Color get textPrimary => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  static Color get textSecondary => isDark ? const Color(0xFF00F2FF).withValues(alpha: 0.7) : const Color(0xFF334155);
  static Color get textMuted => isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8);

  static const success = Color(0xFF00FF41);
  static const danger = Color(0xFFFF003C);
  static const warning = Color(0xFFFFE600);

  static LinearGradient get castleGrad => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: isDark ? [const Color(0xFF0E1218), const Color(0xFF050608)] : [const Color(0xFFF0F8FF), const Color(0xFFD9E9F5)],
  );

  static LinearGradient get silverGrad => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00F2FF), Color(0xFFBC00FF)],
  );

  static LinearGradient get heroGrad => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: isDark ? [const Color(0xFF141A21), const Color(0xFF050608)] : [const Color(0xFFFFFFFF), const Color(0xFFF5F9FF)],
  );
}
