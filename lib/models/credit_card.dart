import 'package:flutter/material.dart';
import 'package:castle_black/core/theme.dart';

class CreditCard {
  String id, cardHolder, cardNumber, expiry, cvv, bankName, cardType, notes;
  Color color1, color2;
  bool isFavorite;

  CreditCard({
    required this.id, required this.cardHolder, required this.cardNumber,
    required this.expiry, required this.cvv, required this.bankName,
    required this.cardType, required this.color1, required this.color2,
    this.notes = '', this.isFavorite = false,
  });

  factory CreditCard.fromMap(Map<dynamic, dynamic> map) {
    return CreditCard(
      id: map['id'] ?? '',
      cardHolder: map['cardHolder'] ?? '',
      cardNumber: map['cardNumber'] ?? '',
      expiry: map['expiry'] ?? '',
      cvv: map['cvv'] ?? '',
      bankName: map['bankName'] ?? '',
      cardType: map['cardType'] ?? '',
      color1: Color(map['color1'] ?? CB.surface2.toARGB32()),
      color2: Color(map['color2'] ?? CB.surface3.toARGB32()),
      notes: map['notes'] ?? '',
      isFavorite: map['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'cardHolder': cardHolder, 'cardNumber': cardNumber,
    'expiry': expiry, 'cvv': cvv, 'bankName': bankName,
    'cardType': cardType, 'color1': color1.toARGB32(), 'color2': color2.toARGB32(),
    'notes': notes, 'isFavorite': isFavorite,
  };
}
