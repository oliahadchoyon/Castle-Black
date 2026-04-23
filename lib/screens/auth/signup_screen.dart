import 'package:flutter/material.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/auth_service.dart';
import 'package:castle_black/widgets/common/buttons.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;
  String? _error;

  void _signup() async {
    if (_email.text.isEmpty || _pass.text.isEmpty) {
      if (mounted) setState(() => _error = 'Please fill all fields');
      return;
    }
    if (_pass.text.length < 6) {
      if (mounted) setState(() => _error = 'Password must be at least 6 characters.');
      return;
    }
    
    setState(() { _loading = true; _error = null; });
    final err = await AuthService.signUp(_email.text, _pass.text);
    if (mounted) {
      if (err == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: CB.success,
          content: Text('Account initialized successfully!'),
        ));
        Navigator.pop(context); // Go back to login
      } else {
        setState(() { _loading = false; _error = err; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: CB.castleGrad),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CBIconBtn(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      children: [
                        Text('JOIN THE FORTRESS',
                          style: TextStyle(color: CB.textPrimary, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 2)),
                        const SizedBox(height: 8),
                        Text('Setup your private encryption environment',
                          style: TextStyle(color: CB.textMuted, fontSize: 13)),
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
                        if (_error != null) Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(_error!, style: const TextStyle(color: CB.danger, fontSize: 13), textAlign: TextAlign.center),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: CBPrimaryBtn(
                            label: _loading ? 'CREATING...' : 'INITIALIZE ACCOUNT',
                            icon: Icons.person_add_rounded,
                            onTap: _loading ? null : _signup,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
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
