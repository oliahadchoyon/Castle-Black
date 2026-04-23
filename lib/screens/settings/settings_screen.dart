import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/auth_service.dart';
import 'package:castle_black/core/app_state.dart';
import 'package:castle_black/models/user_profile.dart';
import 'package:castle_black/widgets/common/brand.dart';
import 'package:castle_black/widgets/common/buttons.dart';
import 'package:castle_black/widgets/settings/edit_profile_sheet.dart';
import 'package:castle_black/widgets/settings/export_data_sheet.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '1.0.0';

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _version = '${info.version}+${info.buildNumber}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile>(
      stream: AppState.userProfile,
      builder: (context, snapshot) {
        final profile = snapshot.data;
        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    if (profile != null) _buildProfileHero(profile),
                    const SizedBox(height: 32),
                    
                    const SectionHead(title: '🛡️ SECURITY & ACCESS'),
                    _SettingsRow('Auto-Lock Vault', Icons.timer_rounded, 
                      subtitle: AppState.autoLockEnabled ? 'Locked on session end' : 'Continuous access',
                      trailing: Switch(
                        value: AppState.autoLockEnabled, 
                        onChanged: (v) => setState(() => AppState.setAutoLockSetting(v)), 
                        activeThumbColor: CB.cyan
                      )),
                    _SettingsRow('Change Login Password', Icons.lock_reset_rounded, 
                      onTap: () => _showChangePasswordDialog(context)),

                    const SizedBox(height: 32),
                    const SectionHead(title: '☁️ DATA MANAGEMENT'),
                    _SettingsRow('Export Data', Icons.ios_share_rounded, 
                      subtitle: 'Formatted JSON/CSV format',
                      onTap: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const ExportDataSheet(),
                      )),
                    _SettingsRow('Cloud Diagnostics', Icons.analytics_rounded, 
                      onTap: () => _showDiagnostics(context)),

                    const SizedBox(height: 32),
                    const SectionHead(title: '⚙️ SYSTEM'),
                    _SettingsRow('Sign Out', Icons.logout_rounded, 
                      onTap: () => AuthService.signOut(), isDanger: true),
                    
                    const SizedBox(height: 48),
                    Center(
                      child: Column(
                        children: [
                          Text('CASTEL BLACK ENTERPRISE', 
                            style: TextStyle(color: CB.textMuted, fontSize: 10, letterSpacing: 4, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          Text('VERSION $_version', 
                            style: TextStyle(color: CB.steelMid, fontSize: 9, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CONFIGURATION', style: TextStyle(color: CB.textPrimary, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 4)),
          Text('Advanced Cyber-Asset Management', style: TextStyle(color: CB.textMuted, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildProfileHero(UserProfile profile) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: CB.heroGrad,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: CB.border, width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 20, offset: const Offset(0, 10)),
          BoxShadow(color: CB.cyan.withValues(alpha: 0.05), blurRadius: 40, spreadRadius: -10),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: CB.cyan.withValues(alpha: 0.5), width: 2),
              image: (profile.profilePicBase64 != null && profile.profilePicBase64!.isNotEmpty)
                ? DecorationImage(image: MemoryImage(base64Decode(profile.profilePicBase64!)), fit: BoxFit.cover)
                : null,
            ),
            child: (profile.profilePicBase64 == null || profile.profilePicBase64!.isEmpty) ? Icon(Icons.person_outline_rounded, color: CB.textMuted) : null,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name.isEmpty ? 'ANONYMOUS USER' : profile.name.toUpperCase(), 
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1)),
                Text(profile.profession.isEmpty ? 'CYBER AGENT' : profile.profession, 
                  style: TextStyle(color: CB.cyan, fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(profile.email, style: TextStyle(color: CB.textMuted, fontSize: 10)),
              ],
            ),
          ),
          CBIconBtn(
            icon: Icons.edit_note_rounded,
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => EditProfileSheet(profile: profile),
            ),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    bool loading = false;
    bool obscureCurrent = true;
    bool obscureNew = true;
    bool obscureConfirm = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: CB.surface2,
          contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
          title: Text('UPDATE LOGIN PASSWORD', 
            style: TextStyle(color: CB.textPrimary, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDialogField(
                  'CURRENT PASSWORD', 
                  currentController, 
                  obscureCurrent, 
                  () => setDialogState(() => obscureCurrent = !obscureCurrent)
                ),
                const SizedBox(height: 16),
                _buildDialogField(
                  'NEW PASSWORD', 
                  newController, 
                  obscureNew, 
                  () => setDialogState(() => obscureNew = !obscureNew)
                ),
                const SizedBox(height: 16),
                _buildDialogField(
                  'CONFIRM NEW PASSWORD', 
                  confirmController, 
                  obscureConfirm, 
                  () => setDialogState(() => obscureConfirm = !obscureConfirm)
                ),
                if (loading) ...[
                  const SizedBox(height: 20),
                  LinearProgressIndicator(backgroundColor: Colors.transparent, color: CB.cyan),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: Text('CANCEL', style: TextStyle(color: CB.textMuted, fontSize: 12, fontWeight: FontWeight.bold))),
            TextButton(
              onPressed: loading ? null : () async {
                if (!context.mounted) return;
                
                setDialogState(() => loading = true);
                final err = await AuthService.changePassword(currentController.text, newController.text);
                
                if (!context.mounted) return;
                
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(err ?? 'Password updated successfully'),
                  backgroundColor: err == null ? CB.success : CB.danger,
                ));
              }, 
              child: Text(loading ? 'SYNCING...' : 'UPDATE PASSWORD', 
                style: TextStyle(color: CB.cyan, fontSize: 12, fontWeight: FontWeight.w900))),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogField(String label, TextEditingController controller, bool obscure, VoidCallback onToggle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: CB.textMuted, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          style: TextStyle(color: CB.textPrimary, fontSize: 13),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.black26,
            isDense: true,
            suffixIcon: IconButton(
              icon: Icon(obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded, size: 16, color: CB.steelMid),
              onPressed: onToggle,
            ),
            contentPadding: const EdgeInsets.fromLTRB(12, 10, 0, 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }

  void _showDiagnostics(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _DiagnosticsSheet(),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final String label;
  final String? subtitle;
  final IconData icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDanger;
  const _SettingsRow(this.label, this.icon, {this.subtitle, this.trailing, this.onTap, this.isDanger = false});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        width: 42, height: 42,
        decoration: BoxDecoration(color: CB.surface2, borderRadius: BorderRadius.circular(12), border: Border.all(color: CB.border.withValues(alpha: 0.1))),
        child: Icon(icon, color: isDanger ? CB.danger : CB.steelMid, size: 20),
      ),
      title: Text(label, style: TextStyle(color: isDanger ? CB.danger : CB.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
      subtitle: subtitle != null ? Text(subtitle!, style: TextStyle(color: CB.textMuted, fontSize: 11)) : null,
      trailing: trailing ?? Icon(Icons.chevron_right_rounded, color: CB.textMuted, size: 20),
    );
  }
}

class _DiagnosticsSheet extends StatefulWidget {
  const _DiagnosticsSheet();
  @override State<_DiagnosticsSheet> createState() => _DiagnosticsSheetState();
}

class _DiagnosticsSheetState extends State<_DiagnosticsSheet> {
  String _logs = 'Ready to test cloud sync...';
  bool _testing = false;

  void _run() async {
    setState(() { _testing = true; _logs = 'Pinging Firebase Realtime Database...'; });
    final r = await AppState.runDiagnostics();
    setState(() { _logs = r; _testing = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: CB.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(32)), border: Border.all(color: CB.border, width: 2)),
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: CB.surface4, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 24),
          Text('SYSTEM DIAGNOSTICS', style: TextStyle(color: CB.textPrimary, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2)),
          const SizedBox(height: 8),
          Text('Verifying regional database connectivity and permissions.', style: TextStyle(color: CB.textMuted, fontSize: 12)),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            height: 150,
            decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(16), border: Border.all(color: CB.border)),
            child: SingleChildScrollView(child: Text(_logs, style: TextStyle(color: CB.neonGreen, fontSize: 11, fontFamily: 'monospace'))),
          ),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: CBPrimaryBtn(label: _testing ? 'RUNNING...' : 'START DIAGNOSTICS', icon: Icons.play_arrow_rounded, onTap: _testing ? null : _run)),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
