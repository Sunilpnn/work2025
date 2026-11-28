import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

import '../../auth/google_auth/google_auth_service.dart';
import '../../auth/google_auth/google_auth_model.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GoogleAuthService googleAuth = GoogleAuthService();

  StreamSubscription<GoogleSignInAuthenticationEvent>?
      _authSubscription;

  bool isLoading = false;
  bool isInitialized = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    initializeGoogle();
  }

  Future<void> initializeGoogle() async {
    try {
      await googleAuth.initialize();

      if (kIsWeb) {
        _authSubscription =
            googleAuth.authenticationEvents.listen(
          (event) async {
            if (event is GoogleSignInAuthenticationEventSignIn) {
              if (isLoading) return;

              try {
                final user =
                    googleAuth.accountToModel(event.user);

                await handleLogin(user);
              } catch (e) {
                debugPrint('Google user error: $e');
              }
            }
          },
          onError: (error) {
            debugPrint('Google authentication error: $error');
          },
        );
      }

      if (!mounted) return;

      setState(() {
        isInitialized = true;
        errorMessage = null;
      });

      debugPrint('Google Login Page Ready');
    } catch (e) {
      debugPrint('Google initialization error: $e');

      if (!mounted) return;

      setState(() {
        errorMessage = 'Google Sign-In initialization failed.';
      });
    }
  }

  Future<void> loginWithGoogle() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      final GoogleAuthModel? user =
          await googleAuth.signIn();

      if (user != null) {
        await handleLogin(user);
      }
    } catch (e) {
      debugPrint('Google Login Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> handleLogin(GoogleAuthModel user) async {
    debugPrint('Google Login Successful');
    debugPrint('Name: ${user.name}');
    debugPrint('Email: ${user.email}');
    debugPrint('Google ID: ${user.id}');

    // Send user.idToken to Spring Boot backend.
    // Do not print production ID tokens in logs.

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Welcome ${user.name}'),
      ),
    );
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spot Fix Login'),
        centerTitle: true,
      ),
      body: Center(
        child: errorMessage != null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errorMessage!),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: initializeGoogle,
                    child: const Text('Retry'),
                  ),
                ],
              )
            : !isInitialized || isLoading
                ? const CircularProgressIndicator()
                : kIsWeb
                    ? SizedBox(
                        width: 280,
                        height: 50,
                        child: web.renderButton(),
                      )
                    : ElevatedButton.icon(
                        onPressed: loginWithGoogle,
                        icon: const Icon(Icons.login),
                        label: const Text('Sign in with Google'),
                      ),
      ),
    );
  }
}