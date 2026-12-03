import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

import 'google_auth_api_client.dart';
import 'google_auth_model.dart';
import 'google_auth_service.dart';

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

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  StreamSubscription<GoogleSignInAuthenticationEvent>? _authSubscription;

  bool isSignInMode = true;
  bool rememberMe = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;
  bool isSubmittingCredentials = false;
  bool isSyncingBackend = false;
  bool isInitialized = false;
  String? errorMessage;

  static const Color _bgTop = Color(0xFF070913);
  static const Color _bgBottom = Color(0xFF0A0D1A);
  static const Color _cardBg = Color(0xFF0E1322);
  static const Color _fieldBg = Color(0xFF141B2E);
  static const Color _borderColor = Color(0xFF222B45);
  static const Color _purplePrimary = Color(0xFF7C3AED);
  static const Color _purpleLight = Color(0xFF8B5CF6);
  static const Color _textMuted = Color(0xFF8D99AE);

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
              debugPrint(
                'ID token present: ${idToken != null && idToken.isNotEmpty}',
              );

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
        isInitialized = true;
        errorMessage = 'Google Sign-In initialization failed.';
      });
    }
  }

  Future<void> loginWithGoogle() async {
    if (isLoading || isSyncingBackend) return;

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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Google Sign-In failed: $e')),
        );
      }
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
      debugPrint('Google Login Successful  {im login page}');
      debugPrint('Name: ${user.name}');
      debugPrint('Email: ${user.email}');
      debugPrint('Google ID: ${user.id}');

      final String? tokenToSend =
          (idToken != null && idToken.isNotEmpty) ? idToken : user.idToken;

      if (tokenToSend == null || tokenToSend.isEmpty) {
        debugPrint(
          'ID token is null or empty; cannot call /api/auth/google. '
          'Account present: ${account != null}',
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google ID token was not returned on Web.'),
          ),
        );
        return;
      }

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

  Future<void> _submitCredentials() async {
    if (isSubmittingCredentials) return;
    if (!_formKey.currentState!.validate()) return;

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => isSubmittingCredentials = true);

    try {
      final usernameOrEmail = _usernameController.text.trim();
      final password = _passwordController.text;

      if (isSignInMode) {
        // TODO: Wire to your Spring Boot username/password login endpoint
        debugPrint(
          'Sign In -> user: $usernameOrEmail, rememberMe: $rememberMe',
        );
      } else {
        final fullName = _nameController.text.trim();
        // TODO: Wire to your Spring Boot account registration endpoint
        debugPrint(
          'Create Account -> name: $fullName, user: $usernameOrEmail',
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSignInMode
                ? 'Signed in as $usernameOrEmail'
                : 'Account created for $usernameOrEmail',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSubmittingCredentials = false);
      }
    }
  }

  void _switchMode(bool signIn) {
    if (isSignInMode == signIn) return;
    setState(() {
      isSignInMode = signIn;
      _formKey.currentState?.reset();
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _authSubscription = null;
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgBottom,
      body: Stack(
        children: [
          Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.75),
            radius: 1.25,
            colors: [
              Color(0xFF1A1438),
              _bgTop,
              _bgBottom,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Column(
                  children: [
                    // Lock Badge
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [_purpleLight, _purplePrimary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _purplePrimary.withValues(alpha: 0.45),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.lock_outline_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Title & Subtitle
                    Text(
                      isSignInMode ? 'Welcome back' : 'Create your account',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isSignInMode
                          ? 'Sign in to your account to continue'
                          : 'Register with your details or continue with Google',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _textMuted,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Main Auth Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: _cardBg.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: _borderColor),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 30,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Sign In / Create Account Segmented Switch
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: _fieldBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _borderColor),
                            ),
                            child: Row(
                              children: [
                                _buildModeTab('Sign In', true),
                                _buildModeTab('Create Account', false),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Google Sign-In Section (Web GSI button + Mobile/Fallback button)
                          _buildGoogleSection(),

                          if (isSyncingBackend) ...[
                            const SizedBox(height: 12),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: _purpleLight,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'Syncing with backend...',
                                  style: TextStyle(
                                    color: _textMuted,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ],

                          // Divider
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Divider(color: _borderColor, height: 1),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(
                                    'OR CONTINUE WITH CREDENTIALS',
                                    style: TextStyle(
                                      color: Color(0xFF5C677D),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(color: _borderColor, height: 1),
                                ),
                              ],
                            ),
                          ),

                          // Username & Password Form
                          Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (!isSignInMode) ...[
                                  _fieldLabel('FULL NAME'),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _nameController,
                                    style: const TextStyle(color: Colors.white),
                                    textInputAction: TextInputAction.next,
                                    decoration: _inputDecoration(
                                      hint: 'Alex Morgan',
                                      prefixIcon: Icons.badge_outlined,
                                    ),
                                    validator: (value) {
                                      if (!isSignInMode &&
                                          (value == null ||
                                              value.trim().isEmpty)) {
                                        return 'Please enter your full name';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                _fieldLabel('USERNAME OR EMAIL'),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _usernameController,
                                  style: const TextStyle(color: Colors.white),
                                  textInputAction: TextInputAction.next,
                                  decoration: _inputDecoration(
                                    hint: 'alex.morgan or alex@example.com',
                                    prefixIcon: Icons.mail_outline_rounded,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Username or email is required';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _fieldLabel('PASSWORD'),
                                    if (isSignInMode)
                                      InkWell(
                                        onTap: () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Password reset flow not wired yet.',
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          'Forgot password?',
                                          style: TextStyle(
                                            color: _purpleLight,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: obscurePassword,
                                  style: const TextStyle(color: Colors.white),
                                  textInputAction: isSignInMode
                                      ? TextInputAction.done
                                      : TextInputAction.next,
                                  decoration: _inputDecoration(
                                    hint: '••••••••',
                                    prefixIcon: Icons.lock_outline_rounded,
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(
                                        () => obscurePassword = !obscurePassword,
                                      ),
                                      icon: Icon(
                                        obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        color: _textMuted,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Password is required';
                                    }
                                    if (!isSignInMode && value.length < 6) {
                                      return 'Use at least 6 characters';
                                    }
                                    return null;
                                  },
                                ),

                                if (!isSignInMode) ...[
                                  const SizedBox(height: 16),
                                  _fieldLabel('CONFIRM PASSWORD'),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _confirmPasswordController,
                                    obscureText: obscureConfirmPassword,
                                    style: const TextStyle(color: Colors.white),
                                    textInputAction: TextInputAction.done,
                                    decoration: _inputDecoration(
                                      hint: '••••••••',
                                      prefixIcon: Icons.lock_reset_rounded,
                                      suffixIcon: IconButton(
                                        onPressed: () => setState(
                                          () => obscureConfirmPassword =
                                              !obscureConfirmPassword,
                                        ),
                                        icon: Icon(
                                          obscureConfirmPassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          color: _textMuted,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (!isSignInMode &&
                                          value != _passwordController.text) {
                                        return 'Passwords do not match';
                                      }
                                      return null;
                                    },
                                  ),
                                ],

                                if (isSignInMode) ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: Checkbox(
                                          value: rememberMe,
                                          onChanged: (val) => setState(
                                            () => rememberMe = val ?? false,
                                          ),
                                          activeColor: _purplePrimary,
                                          side: const BorderSide(
                                            color: Color(0xFF475569),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      const Text(
                                        'Remember me for 30 days',
                                        style: TextStyle(
                                          color: _textMuted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],

                                const SizedBox(height: 20),

                                // Primary Submit Button
                                SizedBox(
                                  height: 48,
                                  child: ElevatedButton(
                                    onPressed: isSubmittingCredentials
                                        ? null
                                        : _submitCredentials,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _purplePrimary,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 6,
                                      shadowColor:
                                          _purplePrimary.withValues(alpha: 0.5),
                                    ),
                                    child: isSubmittingCredentials
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                isSignInMode
                                                    ? 'Sign In'
                                                    : 'Create Account',
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              const Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 18,
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Bottom Switch Link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isSignInMode
                                    ? "Don't have an account yet? "
                                    : 'Already have an account? ',
                                style: const TextStyle(
                                  color: _textMuted,
                                  fontSize: 13,
                                ),
                              ),
                              InkWell(
                                onTap: () => _switchMode(!isSignInMode),
                                child: Text(
                                  isSignInMode ? 'Create one now' : 'Sign in',
                                  style: const TextStyle(
                                    color: _purpleLight,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(
                            text: 'Google OAuth endpoint configured: ',
                          ),
                          TextSpan(
                            text: '/oauth2/authorization/google',
                            style: const TextStyle(
                              color: Color(0xFF8D99AE),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF56627A),
                        fontSize: 10.5,
                      ),
                    ),

                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: initializeGoogle,
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: Text(
                          '$errorMessage Tap to retry',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: SafeArea(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF11182A).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _borderColor),
                ),
                child: IconButton(
                  tooltip: 'Dark theme',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Dark theme is currently enabled.'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.wb_sunny_outlined,
                    color: Color(0xFFB8C2D6),
                    size: 19,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoogleSection() {
    if (!isInitialized) {
      return Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _fieldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borderColor),
        ),
        child: const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: _purpleLight,
          ),
        ),
      );
    }

    if (kIsWeb) {
      return SizedBox(
        height: 48,
        child: web.renderButton(),
      );
    }

    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: isLoading ? null : loginWithGoogle,
        style: OutlinedButton.styleFrom(
          backgroundColor: _fieldBg,
          foregroundColor: Colors.white,
          side: const BorderSide(color: _borderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _purpleLight,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'G',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFEA4335),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Continue with Google',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildModeTab(String title, bool targetSignIn) {
    final active = isSignInMode == targetSignIn;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchMode(targetSignIn),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF232C44) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            border: active
                ? Border.all(color: Colors.white.withValues(alpha: 0.08))
                : null,
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? Colors.white : _textMuted,
              fontSize: 13.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFFB8C2D6),
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF56627A), fontSize: 13.5),
      filled: true,
      fillColor: _fieldBg,
      prefixIcon: Icon(prefixIcon, color: _textMuted, size: 19),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _purpleLight, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.4),
      ),
    );
  }
}