import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

import '../../auth/google_auth/google_auth_api_client.dart';
import '../../auth/google_auth/google_auth_model.dart';
import '../../auth/google_auth/google_auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GoogleAuthService googleAuth = GoogleAuthService(
    apiClient: GoogleAuthApiClient(
      baseUrl: 'http://localhost:8080',
    ),
  );

  StreamSubscription<GoogleSignInAuthenticationEvent>? _authSubscription;

  bool isLoading = false;
  bool isSyncingBackend = false;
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

      if (kIsWeb && _authSubscription == null) {
        _authSubscription = googleAuth.authenticationEvents.listen(
          (event) async {
            debugPrint('Auth event received: ${event.runtimeType}');

            if (event is GoogleSignInAuthenticationEventSignIn) {
              final GoogleSignInAccount account = event.user;
              final String? idToken = account.authentication.idToken;

              debugPrint('Signed-in user email: ${account.email}');
              debugPrint('ID token present: ${idToken != null && idToken.isNotEmpty}');

              if (isSyncingBackend) return;

              FocusManager.instance.primaryFocus?.unfocus();

              final GoogleAuthModel userModel = GoogleAuthModel(
                id: account.id,
                email: account.email,
                name: account.displayName ?? '',
                photoUrl: account.photoUrl,
                idToken: idToken,
              );

              await handleLogin(
                userModel,
                account: account,
                idToken: idToken,
              );
            }
          },
          onError: (Object error) {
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

    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      isLoading = true;
    });

    try {
      final GoogleAuthModel? user = await googleAuth.signIn();

      if (user != null) {
        await handleLogin(user, idToken: user.idToken);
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

  Future<void> handleLogin(
    GoogleAuthModel user, {
    GoogleSignInAccount? account,
    String? idToken,
  }) async {
    if (isSyncingBackend) return;

    if (mounted) {
      setState(() {
        isSyncingBackend = true;
      });
    }

    try {
      debugPrint('Google Login Successful');
      debugPrint('Name: ${user.name}');
      debugPrint('Email: ${user.email}');
      debugPrint('Google ID: ${user.id}');

      final String? tokenToSend =
          (idToken != null && idToken.isNotEmpty) ? idToken : user.idToken;

      if (tokenToSend != null && tokenToSend.isNotEmpty) {
        try {
          await googleAuth.syncIdToken(tokenToSend);
        } catch (e) {
          debugPrint('Backend sync error in UI: $e');
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Backend login failed: $e')),
          );
          return;
        }
      } else if (account != null) {
        try {
          await googleAuth.syncAccountWithBackend(account);
        } catch (e) {
          debugPrint('Backend sync error in UI: $e');
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Backend login failed: $e')),
          );
          return;
        }
      } else {
        debugPrint('No ID token or GoogleSignInAccount available for backend sync');
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome ${user.name}'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSyncingBackend = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _authSubscription = null;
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
            : !isInitialized
                ? const CircularProgressIndicator()
                : kIsWeb
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 280,
                            height: 50,
                            child: web.renderButton(),
                          ),
                          if (isSyncingBackend) ...[
                            const SizedBox(height: 16),
                            const CircularProgressIndicator(),
                          ],
                        ],
                      )
                    : isLoading || isSyncingBackend
                        ? const CircularProgressIndicator()
                        : ElevatedButton.icon(
                            onPressed: loginWithGoogle,
                            icon: const Icon(Icons.login),
                            label: const Text('Sign in with Google'),
                          ),
      ),
    );
  }
}