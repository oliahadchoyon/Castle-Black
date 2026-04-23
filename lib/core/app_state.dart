import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:castle_black/models/password_entry.dart';
import 'package:castle_black/models/credit_card.dart';
import 'package:castle_black/models/identity_entry.dart';
import 'package:castle_black/models/user_profile.dart';
import 'package:castle_black/models/activity_log.dart';
import 'dart:convert';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppState {
  static const _storage = FlutterSecureStorage();
  static bool autoLockEnabled = true;

  static final List<PasswordEntry> passwords = [];
  
  static String? get uid => FirebaseAuth.instance.currentUser?.uid;
  
  // 🔗 Connection to the NEW Realtime Database
  static DatabaseReference get _userRef => FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://castleblack-e10b4-default-rtdb.firebaseio.com/', // Change this if your region is not US
  ).ref().child('users').child(uid!);

  // Streams for real-time sync
  static Stream<List<PasswordEntry>> get passwordsList => _userRef.child('passwords').onValue.map((e) => _mapList(e, PasswordEntry.fromMap));
  static Stream<List<CreditCard>> get cardsList => _userRef.child('cards').onValue.map((e) => _mapList(e, CreditCard.fromMap));
  static Stream<List<IdentityEntry>> get identitiesList => _userRef.child('identities').onValue.map((e) => _mapList(e, IdentityEntry.fromMap));
  static Stream<List<ActivityLog>> get auditLogs => _userRef.child('logs').onValue.map((e) => _mapList(e, ActivityLog.fromMap));

  static Stream<UserProfile> get userProfile => _userRef.child('profile').onValue.map((e) {
    final val = e.snapshot.value;
    if (val is Map) {
      return UserProfile.fromMap(val);
    }
    return UserProfile(id: uid ?? '', email: FirebaseAuth.instance.currentUser?.email ?? '', createdAt: DateTime.now());
  });

  static List<T> _mapList<T>(DatabaseEvent event, T Function(Map) mapper) {
    final val = event.snapshot.value;
    if (val == null) return [];
    final List<T> list = [];
    if (val is Map) {
      val.forEach((k, v) {
        if (v is Map) {
          final m = Map<dynamic, dynamic>.from(v);
          m['id'] = k.toString();
          list.add(mapper(m));
        }
      });
    }
    return list;
  }

  static void logAction(String action, String details) {
    if (uid == null) return;
    final log = ActivityLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      action: action,
      details: details,
      timestamp: DateTime.now(),
    );
    _userRef.child('logs').child(log.id).set(log.toJson());
  }

  static Future<void> addPassword(PasswordEntry p) async {
    await _userRef.child('passwords').child(p.id).set(p.toJson());
    logAction('Add Password', 'Added entry for ${p.title}');
  }

  static Future<void> removePassword(String id) async {
    await _userRef.child('passwords').child(id).remove();
    logAction('Delete Password', 'Removed password entry');
  }

  static Future<void> addCard(CreditCard c) async {
    await _userRef.child('cards').child(c.id).set(c.toJson());
    logAction('Add Card', 'Added credit card: ${c.bankName}');
  }

  static Future<void> removeCard(String id) async {
    await _userRef.child('cards').child(id).remove();
    logAction('Delete Card', 'Removed credit card entry');
  }

  static Future<void> addIdentity(IdentityEntry i) async {
    await _userRef.child('identities').child(i.id).set(i.toJson());
    logAction('Add Identity', 'Added ${i.type}: ${i.title}');
  }

  static Future<void> removeIdentity(String id) async {
    await _userRef.child('identities').child(id).remove();
    logAction('Delete Identity', 'Removed identity entry');
  }

  static Future<void> updateUserProfile(UserProfile profile) async {
    await _userRef.child('profile').set(profile.toMap());
    logAction('Update Profile', 'Modified user profile data');
  }

  static Future<void> exportVault() async {
    // Collect all data
    final passwords = await _userRef.child('passwords').get();
    final cards = await _userRef.child('cards').get();
    final identities = await _userRef.child('identities').get();

    final Map<String, dynamic> data = {
      'exportType': 'Full Vault',
      'exportDate': DateTime.now().toIso8601String(),
      'passwords': passwords.value ?? {},
      'cards': cards.value ?? {},
      'identities': identities.value ?? {},
    };
    await exportItem(data, 'CastelBlack Vault Export');
  }

  static Future<void> exportItem(Map<String, dynamic> data, String subject) async {
    final String jsonString = const JsonEncoder.withIndent('  ').convert(data);
    await Share.share(jsonString, subject: subject);
    logAction('Export Data', 'Shared encrypted data packet: $subject');
  }

  static double calculateSecurityScore(List<PasswordEntry> pList) {
    if (pList.isEmpty) return 0;
    
    double totalPoints = 0;
    for (final p in pList) {
      switch (p.strength) {
        case PasswordStrength.strong:
          totalPoints += 100;
          break;
        case PasswordStrength.medium:
          totalPoints += 50;
          break;
        case PasswordStrength.weak:
          totalPoints += 10;
          break;
      }
    }
    
    return (totalPoints / pList.length).clamp(0, 100);
  }

  static Future<String> runDiagnostics() async {
    if (uid == null) return '❌ ERROR: User not logged in';
    String r = '🔍 DIAGNOSTICS (User: $uid)\n';
    try {
      final snap = await _userRef.child('settings').get().timeout(const Duration(seconds: 5));
      r += '✅ Connected to Firebase\n✅ Data Node: users/$uid/\n📜 Last Settings: ${snap.value}\n';
    } catch (e) { r += '❌ ERROR: $e\n'; }
    return r;
  }

  // --- Persistence Methods ---
  
  static Future<void> loadSettings() async {
    final val = await _storage.read(key: 'auto_lock_enabled');
    autoLockEnabled = val == null ? true : val == 'true';
  }

  static Future<void> setAutoLockSetting(bool value) async {
    autoLockEnabled = value;
    await _storage.write(key: 'auto_lock_enabled', value: value.toString());
  }
}
