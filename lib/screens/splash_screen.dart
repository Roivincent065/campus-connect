import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();
  String? _networkError;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    setState(() {
      _checking = true;
      _networkError = null;
    });

    try {
      final token = await _authService.getToken();
      if (!mounted) return;

      if (token == null || token.isEmpty) {
        context.go('/login');
        return;
      }

      await _authService.getMe();
      if (!mounted) return;
      context.go('/home');
    } on AuthException catch (e) {
      if (!mounted) return;
      if (e.isNetworkError) {
        setState(() {
          _networkError = e.message;
          _checking = false;
        });
      } else {
        await _authService.clearAuthData();
        if (!mounted) return;
        context.go('/login');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _networkError = 'Unable to verify session. Please check your connection.';
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.school_rounded,
                size: 72,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'CampusConnect',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              if (_checking)
                const CircularProgressIndicator()
              else if (_networkError != null) ...[
                Icon(Icons.wifi_off, size: 40, color: theme.colorScheme.error),
                const SizedBox(height: 12),
                Text(
                  _networkError!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _checkSession,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Go to Login'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
