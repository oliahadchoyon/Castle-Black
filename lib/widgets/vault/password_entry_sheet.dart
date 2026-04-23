import 'dart:math';
import 'package:flutter/material.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/app_state.dart';
import 'package:castle_black/models/password_entry.dart';
import 'package:castle_black/widgets/common/buttons.dart';

class PasswordEntrySheet extends StatefulWidget {
  final PasswordEntry? existingEntry;
  const PasswordEntrySheet({super.key, this.existingEntry});

  @override
  State<PasswordEntrySheet> createState() => _PasswordEntrySheetState();
}

class _PasswordEntrySheetState extends State<PasswordEntrySheet> {
  final _titleCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  
  PasswordStrength _strength = PasswordStrength.weak;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    if (widget.existingEntry != null) {
      final e = widget.existingEntry!;
      _titleCtrl.text = e.title;
      _userCtrl.text = e.username;
      _passCtrl.text = e.password;
      _urlCtrl.text = e.url;
      _updateStrength(e.password);
    }
  }

  void _generate() {
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%^&*()';
    final pass = List.generate(16, (index) => chars[Random().nextInt(chars.length)]).join();
    setState(() {
      _passCtrl.text = pass;
      _updateStrength(pass);
    });
  }

  void _updateStrength(String pass) {
    int score = 0;
    if (pass.length >= 8) { score++; }
    if (pass.length >= 12) { score++; }
    if (pass.length >= 16) { score++; }
    if (RegExp(r'[A-Z]').hasMatch(pass)) { score++; }
    if (RegExp(r'[0-9]').hasMatch(pass)) { score++; }
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(pass)) { score++; }
    
    if (score <= 2) {
      _strength = PasswordStrength.weak;
    } else if (score <= 4) {
      _strength = PasswordStrength.medium;
    } else {
      _strength = PasswordStrength.strong;
    }
    
    setState(() {});
  }

  void _save() {
    if (_titleCtrl.text.isEmpty || _passCtrl.text.isEmpty) return;

    final entry = PasswordEntry(
      id: widget.existingEntry?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleCtrl.text,
      username: _userCtrl.text,
      password: _passCtrl.text,
      url: _urlCtrl.text,
      icon: widget.existingEntry?.icon ?? Icons.vpn_key_rounded,
      iconColor: widget.existingEntry?.iconColor ?? CB.cyan,
      isFavorite: widget.existingEntry?.isFavorite ?? false,
      createdAt: widget.existingEntry?.createdAt,
    );

    AppState.addPassword(entry);
    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: CB.success,
      content: Text(widget.existingEntry == null ? 'Secret added to vault' : 'Secret updated'),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.existingEntry != null;
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: CB.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: CB.border, width: 2),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: CB.surface4, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 24),
            Text(isEdit ? 'UPDATE SECRET' : 'ADD NEW SECRET', 
              style: TextStyle(color: CB.textPrimary, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2)),
            const SizedBox(height: 24),
            _buildField('Account Title (e.g. Google)', _titleCtrl, Icons.title_rounded),
            const SizedBox(height: 16),
            _buildField('Username / Email', _userCtrl, Icons.person_rounded),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildField('Password', _passCtrl, Icons.lock_rounded, 
                  onChanged: _updateStrength,
                  isPassword: true,
                  obscure: _obscure,
                  onToggle: () => setState(() => _obscure = !_obscure),
                )),
                const SizedBox(width: 12),
                CBIconBtn(icon: Icons.refresh_rounded, onTap: _generate, tooltip: 'Generate Strong Password'),
              ],
            ),
            const SizedBox(height: 12),
            _buildStrengthBar(),
            const SizedBox(height: 16),
            _buildField('Website URL (Optional)', _urlCtrl, Icons.link_rounded),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: CBPrimaryBtn(
                label: isEdit ? 'ENCRYPT UPDATES' : 'SECURE NOW', 
                icon: isEdit ? Icons.sync_lock_rounded : Icons.shield_rounded, 
                onTap: _save
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String hint, TextEditingController ctrl, IconData icon, {bool isPassword = false, bool obscure = false, VoidCallback? onToggle, Function(String)? onChanged}) {
    return TextField(
      controller: ctrl,
      onChanged: onChanged,
      obscureText: obscure,
      enableSuggestions: false,
      autocorrect: false,
      style: TextStyle(color: CB.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: CB.textMuted, size: 20),
        suffixIcon: isPassword ? IconButton(
          icon: Icon(obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: CB.textMuted, size: 18),
          onPressed: onToggle,
        ) : null,
        hintText: hint,
        hintStyle: TextStyle(color: CB.textMuted),
        filled: true,
        fillColor: CB.surface2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildStrengthBar() {
    Color color;
    double width;
    switch (_strength) {
      case PasswordStrength.weak: color = CB.danger; width = 0.3; break;
      case PasswordStrength.medium: color = CB.warning; width = 0.6; break;
      case PasswordStrength.strong: color = CB.success; width = 1.0; break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('STRENGTH', style: TextStyle(color: CB.textMuted, fontSize: 9, fontWeight: FontWeight.bold)),
            Text(_strength.name.toUpperCase(), style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: width,
            backgroundColor: CB.surface3,
            color: color,
            minHeight: 4,
          ),
        ),
      ],
    );
  }
}
