import 'package:flutter/material.dart';
import 'package:castle_black/core/theme.dart';

class IdentityEntry {
  String id, title, type, number, expiry, notes;
  bool isFavorite;
  DateTime createdAt;
  IconData icon;
  Color iconColor;

  IdentityEntry({
    required this.id, 
    required this.title, 
    required this.type,
    required this.number, 
    required this.expiry, 
    this.notes = '',
    this.isFavorite = false, 
    DateTime? createdAt,
    this.icon = Icons.badge_rounded,
    Color? iconColor,
  }) : createdAt = createdAt ?? DateTime.now(),
       iconColor = iconColor ?? CB.cyan;

  bool get isExpiringSoon {
    if (expiry.isEmpty) return false;
    try {
      final parts = expiry.split('/');
      // Format expected: MM/YY or MM/YYYY
      int month = int.parse(parts[0]);
      int year = int.parse(parts[1]);
      if (year < 100) year += 2000;
      
      final expDate = DateTime(year, month);
      final now = DateTime.now();
      return expDate.isBefore(now.add(const Duration(days: 30)));
    } catch (_) { return false; }
  }

  factory IdentityEntry.fromMap(Map<dynamic, dynamic> map) {
    return IdentityEntry(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      type: map['type'] ?? '',
      number: map['number'] ?? '',
      expiry: map['expiry'] ?? '',
      notes: map['notes'] ?? '',
      isFavorite: map['isFavorite'] ?? false,
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      iconColor: Color(map['iconColorValue'] ?? CB.cyan.value),
      icon: IconData(map['iconCode'] ?? Icons.badge_rounded.codePoint, fontFamily: 'MaterialIcons'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'type': type, 'number': number,
    'expiry': expiry, 'notes': notes, 'isFavorite': isFavorite,
    'createdAt': createdAt.toIso8601String(),
    'iconCode': icon.codePoint, 'iconColorValue': iconColor.toARGB32(),
  };
}
