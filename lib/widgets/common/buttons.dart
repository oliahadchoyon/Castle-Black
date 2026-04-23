import 'package:flutter/material.dart';
import 'package:castle_black/core/theme.dart';

class CBPrimaryBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  const CBPrimaryBtn({super.key, required this.label, required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: CB.silverGrad,
            boxShadow: [
              BoxShadow(
                color: CB.cyan.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 8),
              )
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.black, size: 20),
              const SizedBox(width: 12),
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CBSecondaryBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const CBSecondaryBtn({super.key, required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: CB.surface3,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: CB.border2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: CB.textPrimary, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: CB.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CBIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  final String? tooltip;
  const CBIconBtn({super.key, required this.icon, required this.onTap, this.primary = false, this.tooltip});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            gradient: primary ? CB.silverGrad : null,
            color: primary ? null : CB.surface2,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: primary ? Colors.transparent : CB.border),
          ),
          child: Icon(
            icon,
            color: primary ? Colors.black : CB.textPrimary,
            size: 20,
          ),
        ),
      ),
    );
  }
}
