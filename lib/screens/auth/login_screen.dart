import 'package:flutter/material.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/auth_service.dart';
import 'package:castle_black/widgets/common/brand.dart';
import 'package:castle_black/widgets/common/buttons.dart';
import 'package:castle_black/screens/auth/signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;
  String? _error;

  void _login() async {
    if (_email.text.isEmpty || _pass.text.isEmpty) {
      if (mounted) setState(() => _error = 'Please fill all fields');
      return;
    }
    setState(() { _loading = true; _error = null; });
    final err = await AuthService.signIn(_email.text, _pass.text);
    if (mounted) setState(() { _loading = false; _error = err; });
  }

  void _showResetDialog() {
    final resetEmail = TextEditingController(text: _email.text);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CB.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), 
          side: BorderSide(color: CB.border),
        ),
        title: Text('Reset Password', style: TextStyle(color: CB.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enter your email to receive recovery instructions.', 
              style: TextStyle(color: CB.textMuted, fontSize: 13)),
            const SizedBox(height: 20),
            TextField(
              controller: resetEmail,
              style: TextStyle(color: CB.textPrimary),
              decoration: InputDecoration(
                filled: true, fillColor: CB.surface2,
                hintText: 'Email', hintStyle: TextStyle(color: CB.textMuted),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: Text('Cancel', style: TextStyle(color: CB.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              final err = await AuthService.resetPassword(resetEmail.text);
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  backgroundColor: err == null ? CB.success : CB.danger,
                  content: Text(err ?? 'Recovery email sent! Check your inbox.'),
                ));
              }
            },
            child: Text('Send Link', style: TextStyle(color: CB.cyan, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: CB.castleGrad),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CastleLogo(size: 80),
                  const SizedBox(height: 24),
                  Text('CASTLE BLACK', style: TextStyle(color: CB.textPrimary, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 8)),
                  Text('ENTERPRISE VAULT', style: TextStyle(color: CB.textMuted, fontSize: 12, letterSpacing: 4)),
                  const SizedBox(height: 48),
                  _AuthField(
                    label: 'Email', 
                    icon: Icons.alternate_email_rounded, 
                    controller: _email,
                  ),
                  const SizedBox(height: 16),
                  _AuthField(
                    label: 'Password', 
                    icon: Icons.lock_outline_rounded, 
                    controller: _pass, 
                    isPassword: true,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _showResetDialog,
                      child: Text('Forgot Password?', style: TextStyle(color: CB.textSecondary, fontSize: 12)),
                    ),
                  ),
                  if (_error != null) Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(_error!, style: const TextStyle(color: CB.danger, fontSize: 13), textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: CBPrimaryBtn(
                      label: _loading ? 'AUTHENTICATING...' : 'LOGIN TO VAULT',
                      icon: Icons.shield_rounded,
                      onTap: _loading ? null : _login,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen())),
                    child: Text('Create New Account', style: TextStyle(color: CB.textSecondary)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool isPassword;
  const _AuthField({required this.label, required this.icon, required this.controller, this.isPassword = false});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: TextStyle(color: CB.textPrimary),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: CB.textMuted, size: 20),
        labelText: label,
        labelStyle: TextStyle(color: CB.textMuted),
        filled: true,
        fillColor: CB.surface2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: CB.cyan.withValues(alpha: 0.5))),
      ),
    );
  }
}
