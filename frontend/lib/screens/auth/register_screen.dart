import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  final void Function(bool onboardingComplete) onRegistered;
  final VoidCallback onGoLogin;
  const RegisterScreen({super.key, required this.onRegistered, required this.onGoLogin});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _register() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your name');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.register(
        _nameCtrl.text.trim(),
        _emailCtrl.text.trim(),
        _passCtrl.text,
      );
      await ApiService.saveToken(data['access_token']);
      widget.onRegistered(data['user']['onboarding_complete'] == true);
    } catch (e) {
      setState(() { _error = e.toString(); });
    } finally {
      setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              // Logo orb
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [MindfulColors.accent100, MindfulColors.accent50]),
                ),
                child: Icon(Icons.spa_rounded, color: MindfulColors.accentDeep, size: 30),
              ),
              const SizedBox(height: 24),
              Text("Let's set\nyou up.", style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: 6),
              Text('Takes about a minute. Everything stays private.',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 28),
              TextField(controller: _nameCtrl, decoration: const InputDecoration(hintText: 'First name')),
              const SizedBox(height: 12),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'Password'),
                onSubmitted: (_) => _register(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loading ? null : _register,
                child: _loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Continue'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: widget.onGoLogin,
                style: TextButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                child: Text('I already have an account',
                    style: TextStyle(color: MindfulColors.accentDeep, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, size: 14, color: MindfulColors.ink3),
                  const SizedBox(width: 6),
                  Text('Your entries are encrypted and never sold.',
                      style: TextStyle(fontSize: 12, color: MindfulColors.ink3)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
