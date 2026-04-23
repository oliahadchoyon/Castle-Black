import 'package:flutter/material.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/screens/home/home_screen.dart';
import 'package:castle_black/screens/vault/vault_screen.dart';
import 'package:castle_black/screens/cards/cards_screen.dart';
import 'package:castle_black/screens/identities/identities_screen.dart';
import 'package:castle_black/screens/settings/settings_screen.dart';

import 'dart:async';
import 'package:castle_black/core/app_state.dart';
import 'package:castle_black/core/auth_service.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  int _tab = 0;
  Timer? _lockTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lockTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!AppState.autoLockEnabled) return;

    if (state == AppLifecycleState.resumed) {
      _lockTimer?.cancel();
      debugPrint('Vault Lock Timer Cancelled');
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _lockTimer?.cancel(); // Reset timer if already running
      _lockTimer = Timer(const Duration(seconds: 30), () {
        debugPrint('Vault Auto-Lock Triggered after 30s');
        AuthService.signOut();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      const HomeScreen(),
      const VaultScreen(),
      const CardsScreen(),
      const IdentitiesScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: CB.bg,
      body: IndexedStack(index: _tab, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: CB.surface,
          border: Border(top: BorderSide(color: CB.border, width: 0.5)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(0, Icons.home_filled, 'Home', _tab == 0, () => setState(() => _tab = 0)),
                _NavItem(1, Icons.lock_rounded, 'Vault', _tab == 1, () => setState(() => _tab = 1)),
                _NavItem(2, Icons.credit_card_rounded, 'Cards', _tab == 2, () => setState(() => _tab = 2)),
                _NavItem(3, Icons.badge_rounded, 'IDs', _tab == 3, () => setState(() => _tab = 3)),
                _NavItem(4, Icons.settings_rounded, 'Settings', _tab == 4, () => setState(() => _tab = 4)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem(this.index, this.icon, this.label, this.active, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: active ? CB.cyan : CB.textMuted),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: active ? CB.cyan : CB.textMuted,
                fontSize: 10,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
