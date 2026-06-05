import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';
import 'services/api_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/onboarding/questionnaire_screen.dart';
import 'screens/home/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const MindfulApp());
}

class MindfulApp extends StatelessWidget {
  const MindfulApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mindful',
      theme: MindfulTheme.theme,
      debugShowCheckedModeBanner: false,
      home: const _AppRouter(),
    );
  }
}

class _AppRouter extends StatefulWidget {
  const _AppRouter();

  @override
  State<_AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends State<_AppRouter> {
  _Screen _screen = _Screen.loading;
  bool _onboardingComplete = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final token = await ApiService.getToken();
    if (token == null) {
      setState(() => _screen = _Screen.register);
      return;
    }
    try {
      final me = await ApiService.getMe();
      _onboardingComplete = me['onboarding_complete'] == true;
      setState(() => _screen = _onboardingComplete ? _Screen.home : _Screen.questionnaire);
    } catch (_) {
      await ApiService.clearToken();
      setState(() => _screen = _Screen.register);
    }
  }

  void _onLogin() async {
    try {
      final me = await ApiService.getMe();
      _onboardingComplete = me['onboarding_complete'] == true;
      setState(() => _screen = _onboardingComplete ? _Screen.home : _Screen.questionnaire);
    } catch (_) {
      setState(() => _screen = _Screen.home);
    }
  }

  void _onRegistered(bool onboardingComplete) {
    setState(() => _screen = onboardingComplete ? _Screen.home : _Screen.questionnaire);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: switch (_screen) {
        _Screen.loading => const Scaffold(body: Center(child: CircularProgressIndicator())),
        _Screen.login   => LoginScreen(
            key: const ValueKey('login'),
            onLogin: _onLogin,
            onGoRegister: () => setState(() => _screen = _Screen.register),
          ),
        _Screen.register => RegisterScreen(
            key: const ValueKey('register'),
            onRegistered: _onRegistered,
            onGoLogin: () => setState(() => _screen = _Screen.login),
          ),
        _Screen.questionnaire => QuestionnaireScreen(
            key: const ValueKey('questionnaire'),
            onComplete: () => setState(() => _screen = _Screen.home),
          ),
        _Screen.home => HomeScreen(
            key: const ValueKey('home'),
            onLogout: () => setState(() => _screen = _Screen.register),
          ),
      },
    );
  }
}

enum _Screen { loading, login, register, questionnaire, home }
