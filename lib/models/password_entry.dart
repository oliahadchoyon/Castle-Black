import 'package:flutter/material.dart';
import 'package:castle_black/core/theme.dart';

enum PasswordStrength { weak, medium, strong }

class PasswordEntry {
  String id, title, url, username, password, category, notes;
  Color iconColor;
  IconData icon;
  DateTime createdAt;
  bool isFavorite;

  PasswordEntry({
    required this.id, 
    required this.title, 
    this.url = '',
    required this.username, 
    required this.password, 
    this.category = 'General',
    this.notes = '', 
    required this.iconColor, 
    required this.icon,
    DateTime? createdAt, 
    this.isFavorite = false,
  }) : createdAt = createdAt ?? DateTime.now();

  // Strength is computed dynamically based on the password content
  PasswordStrength get strength => _calcStrength();

  PasswordStrength _calcStrength() {
    int score = 0;
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (password.length >= 16) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(password)) score++;
    if (score <= 2) return PasswordStrength.weak;
    if (score <= 4) return PasswordStrength.medium;
    return PasswordStrength.strong;
  }

  factory PasswordEntry.fromMap(Map<dynamic, dynamic> map) {
    return PasswordEntry(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      url: map['url'] ?? '',
      username: map['username'] ?? '',
      password: map['password'] ?? '',
      category: map['category'] ?? 'General',
      notes: map['notes'] ?? '',
      isFavorite: map['isFavorite'] ?? false,
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      iconColor: Color(map['iconColorValue'] ?? CB.steelMid.toARGB32()),
      icon: IconData(map['iconCode'] ?? Icons.lock_rounded.codePoint, fontFamily: 'MaterialIcons'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'url': url, 'username': username,
    'password': password, 'category': category, 'notes': notes,
    'isFavorite': isFavorite, 'createdAt': createdAt.toIso8601String(),
    'iconCode': icon.codePoint, 'iconColorValue': iconColor.toARGB32(),
  };
}
