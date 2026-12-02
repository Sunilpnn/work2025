import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart' as web;
import 'package:openapi/openapi.dart';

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

  @override
  void initState() {
    super.initState();
    initializeGoogle();
  }

  Future<void> initializeGoogle() async {
    try {
      await googleAuth.initialize();

      _authSubscription =
          googleAuth.authenticationEvents.listen(
        (event) async {
          if (event is GoogleSignInAuthenticationEventSignIn) {
            try {
              final user =
                  googleAuth.accountToModel(event.user);

              await handleLogin(user);
            } catch (e) {
              debugPrint('User conversion error: $e');
            }
          }
        },
        onError: (error) {
          debugPrint('Google authentication error: $error');
        },
      );

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint('Google initialization error: $e');
    }
  }

  // Android Login.
  Future<void> loginWithGoogle() async {
    setState(() {
      isLoading = true;
    });

    try {
      final user = await googleAuth.signIn();

      if (user != null) {
        await handleLogin(user);
      }
    } catch (e) {
      debugPrint('Login error: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Common Login Handler.
  Future<void> handleLogin(GoogleAuthModel user) async {
    debugPrint('Google Login Successful adn now we are at the login page--aka sunil');

    debugPrint('Name: ${user.name}');
    debugPrint('Email: ${user.email}');
    debugPrint('Google ID: ${user.id}');
    debugPrint('ID Token: ${user.idToken}');

    // TODO: Send ID token to Spring Boot backend.
    //
    // Example:
    // await authRepository.loginWithGoogle(user.idToken);


    GoogleAuthService().syncIdToken('${user.idToken}');

    debugPrint('not shared to backend');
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
      body: Center(
        child: isLoading
            ? const CircularProgressIndicator()
            : kIsWeb
                ? SizedBox(
                    width: 260,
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