import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/app_state.dart';
import 'package:castle_black/models/password_entry.dart';
import 'package:castle_black/models/credit_card.dart';
import 'package:castle_black/models/identity_entry.dart';
import 'package:castle_black/widgets/common/buttons.dart';

enum ExportCategory { passwords, cards, identities, total }

class ExportDataSheet extends StatefulWidget {
  const ExportDataSheet({super.key});

  @override
  State<ExportDataSheet> createState() => _ExportDataSheetState();
}

class _ExportDataSheetState extends State<ExportDataSheet> {
  ExportCategory _category = ExportCategory.passwords;
  String _searchQuery = '';

  void _copy(Map<String, dynamic> data) {
    final str = const JsonEncoder.withIndent('  ').convert(data);
    Clipboard.setData(ClipboardData(text: str));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      backgroundColor: CB.success,
      content: Text('Ciphertext copied to clipboard'),
      duration: Duration(seconds: 1),
    ));
  }

  void _share(Map<String, dynamic> data, String title) {
    AppState.exportItem(data, 'Export: $title');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: CB.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: CB.border, width: 2),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: CB.surface4, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 24),
          _buildHeader(),
          _buildCategorySelector(),
          _buildSearchBar(),
          Expanded(child: _buildList()),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('EXPORT TERMINAL', style: TextStyle(color: CB.textPrimary, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2)),
              Text('Select specific assets to decrypt and share.', style: TextStyle(color: CB.textMuted, fontSize: 11)),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.close_rounded, color: CB.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          _CatBtn('VAULT', Icons.lock_outline_rounded, _category == ExportCategory.passwords, () => setState(() => _category = ExportCategory.passwords)),
          const SizedBox(width: 8),
          _CatBtn('CARDS', Icons.credit_card_rounded, _category == ExportCategory.cards, () => setState(() => _category = ExportCategory.cards)),
          const SizedBox(width: 8),
          _CatBtn('IDS', Icons.badge_outlined, _category == ExportCategory.identities, () => setState(() => _category = ExportCategory.identities)),
          const SizedBox(width: 8),
          _CatBtn('TOTAL', Icons.security_rounded, _category == ExportCategory.total, () => setState(() => _category = ExportCategory.total)),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    if (_category == ExportCategory.total) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: TextField(
        onChanged: (v) => setState(() => _searchQuery = v),
        style: TextStyle(color: CB.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search available records...',
          hintStyle: TextStyle(color: CB.textMuted),
          prefixIcon: Icon(Icons.search_rounded, color: CB.textMuted, size: 20),
          filled: true,
          fillColor: CB.surface2,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildList() {
    switch (_category) {
      case ExportCategory.passwords:
        return StreamBuilder<List<PasswordEntry>>(
          stream: AppState.passwordsList,
          builder: (context, snap) => _buildDataList(snap.data?.where((e) => e.title.toLowerCase().contains(_searchQuery.toLowerCase())).toList() ?? [], (e) => e.title, (e) => e.username, (e) => e.toJson()),
        );
      case ExportCategory.cards:
        return StreamBuilder<List<CreditCard>>(
          stream: AppState.cardsList,
          builder: (context, snap) => _buildDataList(snap.data?.where((e) => e.bankName.toLowerCase().contains(_searchQuery.toLowerCase())).toList() ?? [], (e) => e.bankName, (e) => e.cardNumber, (e) => e.toJson()),
        );
      case ExportCategory.identities:
        return StreamBuilder<List<IdentityEntry>>(
          stream: AppState.identitiesList,
          builder: (context, snap) => _buildDataList(snap.data?.where((e) => e.title.toLowerCase().contains(_searchQuery.toLowerCase())).toList() ?? [], (e) => e.title, (e) => e.type, (e) => e.toJson()),
        );
      case ExportCategory.total:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shield_rounded, size: 64, color: CB.surface3),
              const SizedBox(height: 16),
              Text('FULL VAULT PACKAGE', style: TextStyle(color: CB.textPrimary, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2)),
              Text('Encapsulating Passwords, Cards, & Identities', style: TextStyle(color: CB.textMuted, fontSize: 11)),
            ],
          ),
        );
    }
  }

  Widget _buildDataList<T>(List<T> items, String Function(T) title, String Function(T) sub, Map<String, dynamic> Function(T) data) {
    if (items.isEmpty) {
      return Center(child: Text('No encrypted matches', style: TextStyle(color: CB.textMuted, fontSize: 12)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final item = items[i];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: CB.surface2, borderRadius: BorderRadius.circular(16), border: Border.all(color: CB.border.withValues(alpha: 0.1))),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title(item).toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    Text(sub(item), style: TextStyle(color: CB.textMuted, fontSize: 10)),
                  ],
                ),
              ),
              _ActionTileBtn(Icons.copy_rounded, () => _copy(data(item))),
              const SizedBox(width: 8),
              _ActionTileBtn(Icons.ios_share_rounded, () => _share(data(item), title(item))),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFooter() {
    String label = '';
    VoidCallback? action;

    switch (_category) {
      case ExportCategory.passwords:
        label = 'EXPORT ALL PASSWORDS';
        action = () async {
          final list = await AppState.passwordsList.first;
          _share({'exportType': 'Passwords Only', 'passwords': list.map((e) => e.toJson()).toList()}, 'Full Password Vault');
        };
        break;
      case ExportCategory.cards:
        label = 'EXPORT ALL CARDS';
        action = () async {
          final list = await AppState.cardsList.first;
          _share({'exportType': 'Cards Only', 'cards': list.map((e) => e.toJson()).toList()}, 'Full Card Wallet');
        };
        break;
      case ExportCategory.identities:
        label = 'EXPORT ALL IDS';
        action = () async {
          final list = await AppState.identitiesList.first;
          _share({'exportType': 'Identities Only', 'identities': list.map((e) => e.toJson()).toList()}, 'Full Identities');
        };
        break;
      case ExportCategory.total:
        label = 'EXPORT EVERYTHING';
        action = () async {
          final pass = await AppState.passwordsList.first;
          final card = await AppState.cardsList.first;
          final id = await AppState.identitiesList.first;
          _share({
            'exportType': 'Total Vault Dump',
            'passwords': pass.map((e) => e.toJson()).toList(),
            'cards': card.map((e) => e.toJson()).toList(),
            'identities': id.map((e) => e.toJson()).toList(),
          }, 'CastelBlack Total Export');
        };
        break;
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 32),
      child: Row(
        children: [
          Expanded(child: CBPrimaryBtn(label: label, icon: Icons.ios_share_rounded, onTap: action)),
          const SizedBox(width: 12),
          CBIconBtn(icon: Icons.copy_all_rounded, onTap: () async {
            Map<String, dynamic> fullData = {'exportDate': DateTime.now().toIso8601String()};
            if (_category == ExportCategory.passwords || _category == ExportCategory.total) {
              fullData['passwords'] = (await AppState.passwordsList.first).map((e) => e.toJson()).toList();
            }
            if (_category == ExportCategory.cards || _category == ExportCategory.total) {
              fullData['cards'] = (await AppState.cardsList.first).map((e) => e.toJson()).toList();
            }
            if (_category == ExportCategory.identities || _category == ExportCategory.total) {
              fullData['identities'] = (await AppState.identitiesList.first).map((e) => e.toJson()).toList();
            }
            _copy(fullData);
          }),
        ],
      ),
    );
  }
}

class _CatBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _CatBtn(this.label, this.icon, this.active, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? CB.cyan.withValues(alpha: 0.1) : CB.surface2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: active ? CB.cyan.withValues(alpha: 0.5) : CB.border.withValues(alpha: 0.1), width: 1.5),
          ),
          child: Column(
            children: [
              Icon(icon, color: active ? CB.cyan : CB.textMuted, size: 20),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(color: active ? CB.cyan : CB.textMuted, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTileBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _ActionTileBtn(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: CB.bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: CB.border.withValues(alpha: 0.1))),
        child: Icon(icon, color: CB.steelMid, size: 16),
      ),
    );
  }
}
