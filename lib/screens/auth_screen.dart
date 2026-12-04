import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';

/// Official Google Stitch "Sign In & Sign Up" and "Confirm Verification Code"
/// screens for Daisies & Drills: Bloom LPT.
/// No guest or sample preview mode — learners must sign in or create an account
/// and verify their email address.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.appState,
    required this.onAuthenticated,
  });

  final BloomAppState appState;
  final VoidCallback onAuthenticated;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

enum _AuthStep { credentials, verifyCode }

class _AuthScreenState extends State<AuthScreen> {
  static const int _maxFullNameLength = 36;
  static const int _maxEmailLength = 40;
  static const String _supportedPasswordSymbols = r'!@#$%^&*()-_=+[]{};:,.?/';
  static const Set<String> _supportedEmailDomains = {
    'gmail.com',
    'googlemail.com',
    'yahoo.com',
    'yahoo.com.ph',
    'ymail.com',
    'outlook.com',
    'hotmail.com',
    'live.com',
    'msn.com',
    'icloud.com',
    'me.com',
    'mac.com',
    'proton.me',
    'protonmail.com',
    'zoho.com',
    'deped.gov.ph',
  };
  static final RegExp _emailFormatRegex =
      RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
  static final RegExp _uppercaseRegex = RegExp(r'[A-Z]');
  static final RegExp _alphanumericRegex = RegExp(r'^[A-Za-z0-9]$');

  bool _isSupportedEmail(String email) {
    if (email.isEmpty || email.length > _maxEmailLength) return false;
    if (!_emailFormatRegex.hasMatch(email)) return false;
    final domain = email.split('@').last.toLowerCase();
    return _supportedEmailDomains.contains(domain) ||
        domain.endsWith('.edu.ph') ||
        domain.endsWith('.edu');
  }

  String? _validateStrongPassword(String password) {
    if (password.length < 8) {
      return 'Password must be at least 8 characters long.';
    }
    var hasSupportedSymbol = false;
    for (final codeUnit in password.codeUnits) {
      final ch = String.fromCharCode(codeUnit);
      if (_alphanumericRegex.hasMatch(ch)) continue;
      if (_supportedPasswordSymbols.contains(ch)) {
        hasSupportedSymbol = true;
        continue;
      }
      return 'Password contains unsupported characters. Use letters, numbers, and supported symbols ($_supportedPasswordSymbols).';
    }
    if (!_uppercaseRegex.hasMatch(password)) {
      return 'Password must include at least one uppercase letter.';
    }
    if (!hasSupportedSymbol) {
      return 'Password must include at least one supported symbol ($_supportedPasswordSymbols).';
    }
    return null;
  }

  // Sign In controllers
  final _signInEmailController = TextEditingController();
  final _signInPasswordController = TextEditingController();

  // Sign Up controllers
  final _signUpNameController = TextEditingController();
  final _signUpEmailController = TextEditingController();
  final _signUpPasswordController = TextEditingController();

  // 6-digit OTP controllers & focus nodes
  late final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  late final List<FocusNode> _otpFocusNodes =
      List.generate(6, (_) => FocusNode());

  bool _isSignIn = true; // Matches Stitch default active tab: Sign In
  bool _obscureSignInPassword = true;
  bool _obscureSignUpPassword = true;
  _AuthStep _step = _AuthStep.credentials;
  bool _submitting = false;
  bool _resending = false;
  bool _resendSuccess = false;
  String? _errorText;
  String? _infoText;
  String _pendingEmail = '';
  String _pendingPassword = '';
  String _pendingFullName = '';

  @override
  void dispose() {
    _signInEmailController.dispose();
    _signInPasswordController.dispose();
    _signUpNameController.dispose();
    _signUpEmailController.dispose();
    _signUpPasswordController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otpCode => _otpControllers.map((c) => c.text.trim()).join();

  void _clearOtp() {
    for (final c in _otpControllers) {
      c.clear();
    }
  }

  Future<void> _saveSignUpProfileIfProvided() async {
    if (_pendingFullName.isEmpty) return;
    await widget.appState.updateProfile(
      learnerName: _pendingFullName,
    );
  }

  Future<void> _submitSignIn() async {
    final email = _signInEmailController.text.trim();
    final password = _signInPasswordController.text;

    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorText = 'Please enter a valid email address.');
      return;
    }
    if (password.length < 6) {
      setState(
        () => _errorText = 'Password must be at least 6 characters long.',
      );
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
      _infoText = null;
    });

    try {
      await widget.appState.signInWithEmail(email: email, password: password);
      if (!mounted) return;
      widget.onAuthenticated();
    } on AuthException catch (e) {
      if (!mounted) return;
      final lower = e.message.toLowerCase();
      if (lower.contains('not confirmed') || lower.contains('confirm')) {
        setState(() {
          _pendingEmail = email;
          _pendingPassword = password;
          _step = _AuthStep.verifyCode;
          _resendSuccess = false;
          _clearOtp();
          _errorText = null;
          _infoText = null;
        });
      } else {
        setState(() => _errorText = e.message);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorText = 'Connection error: $e');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitSignUp() async {
    final fullName = _signUpNameController.text.trim();
    final email = _signUpEmailController.text.trim();
    final password = _signUpPasswordController.text;

    if (fullName.isEmpty) {
      setState(() => _errorText = 'Please enter your full name.');
      return;
    }
    if (fullName.length > _maxFullNameLength) {
      setState(
        () => _errorText = 'Please enter a shorter full name.',
      );
      return;
    }
    if (!_isSupportedEmail(email)) {
      setState(
        () => _errorText =
            'Please use a supported email provider (e.g., Gmail, Yahoo, Outlook, iCloud, Proton, or .edu.ph).',
      );
      return;
    }
    final passwordError = _validateStrongPassword(password);
    if (passwordError != null) {
      setState(() => _errorText = passwordError);
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
      _infoText = null;
    });

    try {
      _pendingFullName = fullName;
      final needsOtp = await widget.appState.signUpWithEmail(
        email: email,
        password: password,
        fullName: fullName,
      );
      if (!mounted) return;
      if (needsOtp && SupabaseConfig.requireEmailConfirmation) {
        setState(() {
          _pendingEmail = email;
          _pendingPassword = password;
          _step = _AuthStep.verifyCode;
          _resendSuccess = false;
          _clearOtp();
        });
      } else if (needsOtp && !SupabaseConfig.requireEmailConfirmation) {
        // Server-side Supabase "Confirm email" is still enabled, so no session
        // was returned yet. Surface a clear testing hint without deleting OTP UI.
        setState(() {
          _errorText =
              'Account created, but Supabase still requires email confirmation. Turn off "Confirm email" in Supabase → Authentication → Providers → Email for instant sign-up.';
        });
      } else {
        await _saveSignUpProfileIfProvided();
        if (!mounted) return;
        widget.onAuthenticated();
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (e) {
      if (mounted) setState(() => _errorText = 'Connection error: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitOtpCode() async {
    final code = _otpCode;
    if (code.length < 6) {
      setState(() => _errorText = 'Please enter all 6 digits of your code.');
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    try {
      await widget.appState.verifySignupCode(email: _pendingEmail, code: code);
      await _saveSignUpProfileIfProvided();
      if (!mounted) return;
      widget.onAuthenticated();
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (e) {
      if (mounted) setState(() => _errorText = 'Verification failed: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _checkLinkConfirmedAndSignIn() async {
    if (_pendingPassword.isEmpty) {
      setState(() {
        _step = _AuthStep.credentials;
        _isSignIn = true;
        _infoText = 'Please sign in with your confirmed email and password.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    try {
      await widget.appState.signInWithEmail(
        email: _pendingEmail,
        password: _pendingPassword,
      );
      await _saveSignUpProfileIfProvided();
      if (!mounted) return;
      widget.onAuthenticated();
    } on AuthException catch (e) {
      if (!mounted) return;
      final lower = e.message.toLowerCase();
      if (lower.contains('not confirmed') || lower.contains('confirm')) {
        setState(() {
          _errorText =
              'Email not confirmed yet. Click the confirmation link in your email, then try again.';
        });
      } else {
        setState(() => _errorText = e.message);
      }
    } catch (e) {
      if (mounted) setState(() => _errorText = 'Could not verify status: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resendCode() async {
    setState(() {
      _resending = true;
      _errorText = null;
      _resendSuccess = false;
    });

    try {
      await widget.appState.resendSignupCode(email: _pendingEmail);
      if (mounted) {
        setState(() => _resendSuccess = true);
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (e) {
      if (mounted) setState(() => _errorText = 'Could not resend code: $e');
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _signInEmailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(
        () => _errorText =
            'Enter your email address above first, then tap Forgot password.',
      );
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
      _infoText = null;
    });

    try {
      await widget.appState.sendPasswordReset(email: email);
      if (mounted) {
        setState(
          () => _infoText = 'Password reset instructions sent to $email.',
        );
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (e) {
      if (mounted) setState(() => _errorText = 'Could not send reset email: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _submitting = true;
      _errorText = null;
      _infoText = null;
    });
    try {
      await widget.appState.signInWithGoogle();
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorText =
              'Google Sign-In is not enabled yet. Please sign in with email and password.',
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _onOtpDigitChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 1) {
      // Handle pasting a full 6-digit code
      for (var i = 0; i < 6; i++) {
        _otpControllers[i].text = i < digits.length ? digits[i] : '';
      }
      final nextIndex = digits.length.clamp(0, 5);
      _otpFocusNodes[nextIndex].requestFocus();
      setState(() {});
      return;
    }

    if (digits.isNotEmpty) {
      _otpControllers[index].text = digits;
      _otpControllers[index].selection = const TextSelection.collapsed(offset: 1);
      if (index < 5) {
        _otpFocusNodes[index + 1].requestFocus();
      } else {
        _otpFocusNodes[index].unfocus();
      }
    } else if (index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  InputDecoration _stitchInputDecoration(
    BuildContext context, {
    required String hint,
    Widget? suffixIcon,
  }) {
    final cs = Theme.of(context).colorScheme;
    return InputDecoration(
      hintText: hint,
      hintStyle: BloomTypography.bodyMd(color: cs.outline),
      filled: true,
      fillColor: cs.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        borderSide: BorderSide(color: cs.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        borderSide: BorderSide(color: cs.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        borderSide: BorderSide(color: cs.secondary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: _step == _AuthStep.credentials
            ? _buildSignInSignUpScreen(context)
            : _buildConfirmCodeScreen(context),
      ),
    );
  }

  /// Exact Stitch "Sign In & Sign Up" Screen
  Widget _buildSignInSignUpScreen(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: BloomSpacing.pageMargin,
            vertical: BloomSpacing.xl,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 48).clamp(0, double.infinity),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 384),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Centered Brand Emblem & Welcome Header
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cs.surfaceContainerLowest,
                        border: Border.all(color: cs.outlineVariant, width: 2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0F3A1D0C),
                            blurRadius: 16,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/app_logo.jpg',
                          fit: BoxFit.cover,
                          cacheWidth: 192,
                          cacheHeight: 192,
                        ),
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.md),
                    Text(
                      'Bloom LPT',
                      style: BloomTypography.displayLgMobile(
                        color: cs.secondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: BloomSpacing.xs),
                    Text(
                      _isSignIn
                          ? 'Sign in to continue your daily LPT drills.'
                          : 'Create your study profile and start blooming.',
                      style: BloomTypography.bodyMd(
                        color: cs.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: BloomSpacing.xl),

                    // Auth Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(BloomSpacing.lg),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(BloomRadius.xl),
                        border: Border.all(color: cs.outlineVariant),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0A3A1D0C),
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Mode Switcher Tabs (Sign In | Sign Up)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainer,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.lg),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _StitchModeTab(
                                    label: 'Sign In',
                                    selected: _isSignIn,
                                    onTap: () => setState(() {
                                      _isSignIn = true;
                                      _errorText = null;
                                      _infoText = null;
                                    }),
                                  ),
                                ),
                                const SizedBox(width: BloomSpacing.xs),
                                Expanded(
                                  child: _StitchModeTab(
                                    label: 'Sign Up',
                                    selected: !_isSignIn,
                                    onTap: () => setState(() {
                                      _isSignIn = false;
                                      _errorText = null;
                                      _infoText = null;
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: BloomSpacing.lg),

                          if (_isSignIn)
                            _buildSignInForm(context)
                          else
                            _buildSignUpForm(context),

                          if (_errorText != null) ...[
                            const SizedBox(height: BloomSpacing.md),
                            _AuthBanner(text: _errorText!, isError: true),
                          ],
                          if (_infoText != null) ...[
                            const SizedBox(height: BloomSpacing.md),
                            _AuthBanner(text: _infoText!, isError: false),
                          ],

                          const SizedBox(height: BloomSpacing.lg),

                          // Divider ("or")
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  height: 1,
                                  color: cs.outlineVariant,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: BloomSpacing.md,
                                ),
                                child: Text(
                                  'or',
                                  style: BloomTypography.labelMd(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  height: 1,
                                  color: cs.outlineVariant,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: BloomSpacing.lg),

                          // Continue with Google button (exact Stitch secondary spec)
                          OutlinedButton.icon(
                            onPressed: _submitting ? null : _handleGoogleSignIn,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: cs.surfaceContainerLowest,
                              foregroundColor: cs.secondary,
                              side: BorderSide(color: cs.outlineVariant),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.md),
                              ),
                            ),
                            icon: const Icon(
                              Icons.account_circle_outlined,
                              size: 18,
                            ),
                            label: Text(
                              'Continue with Google',
                              style: BloomTypography.labelLg(
                                color: cs.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSignInForm(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Email Address',
          style: BloomTypography.labelMd(color: cs.secondary),
        ),
        const SizedBox(height: BloomSpacing.xs),
        TextField(
          controller: _signInEmailController,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            LengthLimitingTextInputFormatter(_maxEmailLength),
            FilteringTextInputFormatter.deny(RegExp(r'\s')),
          ],
          decoration: _stitchInputDecoration(
            context,
            hint: 'mariaclara@gmail.com',
          ),
        ),
        const SizedBox(height: BloomSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Password',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BloomTypography.labelMd(color: cs.secondary),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: _submitting ? null : _handleForgotPassword,
                child: Text(
                  'Forgot password?',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BloomTypography.labelMd(color: cs.onSurfaceVariant),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: BloomSpacing.xs),
        TextField(
          controller: _signInPasswordController,
          obscureText: _obscureSignInPassword,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submitting ? null : _submitSignIn(),
          decoration: _stitchInputDecoration(
            context,
            hint: 'Enter your password',
            suffixIcon: IconButton(
              onPressed: () => setState(
                () => _obscureSignInPassword = !_obscureSignInPassword,
              ),
              icon: Icon(
                _obscureSignInPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 18,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
        ),
        const SizedBox(height: BloomSpacing.md),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _submitting ? null : _submitSignIn,
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomColors.primary,
              foregroundColor: BloomColors.onPrimary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(BloomRadius.md),
              ),
            ),
            child: Text(
              _submitting ? 'Signing in...' : 'Sign In',
              style: BloomTypography.labelLg(color: BloomColors.onPrimary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignUpForm(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Full Name',
          style: BloomTypography.labelMd(color: cs.secondary),
        ),
        const SizedBox(height: BloomSpacing.xs),
        TextField(
          controller: _signUpNameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            LengthLimitingTextInputFormatter(_maxFullNameLength),
          ],
          decoration: _stitchInputDecoration(
            context,
            hint: 'Maria Clara Santos',
          ),
        ),
        const SizedBox(height: BloomSpacing.md),
        Text(
          'Email Address',
          style: BloomTypography.labelMd(color: cs.secondary),
        ),
        const SizedBox(height: BloomSpacing.xs),
        TextField(
          controller: _signUpEmailController,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            LengthLimitingTextInputFormatter(_maxEmailLength),
            FilteringTextInputFormatter.deny(RegExp(r'\s')),
          ],
          decoration: _stitchInputDecoration(
            context,
            hint: 'mariaclara@gmail.com',
          ),
        ),
        const SizedBox(height: BloomSpacing.md),
        Text(
          'Create Password',
          style: BloomTypography.labelMd(color: cs.secondary),
        ),
        const SizedBox(height: BloomSpacing.xs),
        TextField(
          controller: _signUpPasswordController,
          obscureText: _obscureSignUpPassword,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'\s')),
          ],
          onSubmitted: (_) => _submitting ? null : _submitSignUp(),
          decoration: _stitchInputDecoration(
            context,
            hint: '8+ chars, 1 uppercase & 1 symbol',
            suffixIcon: IconButton(
              onPressed: () => setState(
                () => _obscureSignUpPassword = !_obscureSignUpPassword,
              ),
              icon: Icon(
                _obscureSignUpPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 18,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
        ),
        const SizedBox(height: BloomSpacing.md),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _submitting ? null : _submitSignUp,
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomColors.primary,
              foregroundColor: BloomColors.onPrimary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(BloomRadius.md),
              ),
            ),
            child: Text(
              _submitting ? 'Creating account...' : 'Create Account',
              style: BloomTypography.labelLg(color: BloomColors.onPrimary),
            ),
          ),
        ),
      ],
    );
  }

  /// Exact Stitch "Confirm Verification Code" Screen
  Widget _buildConfirmCodeScreen(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Contextual Back Header
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.lg,
            BloomSpacing.pageMargin,
            0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(BloomRadius.full),
                onTap: () => setState(() {
                  _step = _AuthStep.credentials;
                  _errorText = null;
                }),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cs.surfaceContainerLowest,
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.arrow_back,
                    size: 18,
                    color: cs.secondary,
                  ),
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cs.surfaceContainerLowest,
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/app_logo.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Main Verification Content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.pageMargin,
              BloomSpacing.xl,
              BloomSpacing.pageMargin,
              BloomSpacing.section,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 384),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cs.primaryContainer,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.mark_email_read,
                        size: 28,
                        color: cs.secondary,
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.md),
                    Text(
                      'Confirm your email',
                      style: BloomTypography.displayLgMobile(
                        color: cs.secondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: BloomSpacing.xs),
                    Text(
                      'We sent a 6-digit verification code to',
                      style: BloomTypography.bodyMd(
                        color: cs.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _pendingEmail,
                      style: BloomTypography.titleMd(color: cs.secondary),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: BloomSpacing.xl),

                    // OTP Verification Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(BloomSpacing.lg),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(BloomRadius.xl),
                        border: Border.all(color: cs.outlineVariant),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0A3A1D0C),
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Enter 6-digit code',
                            style: BloomTypography.labelMd(color: cs.secondary),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: BloomSpacing.sm),

                          // 6 individual OTP digit boxes (exact Stitch grid-cols-6)
                          Row(
                            children: List.generate(6, (i) {
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: i < 5 ? BloomSpacing.sm : 0,
                                  ),
                                  child: SizedBox(
                                    height: 48,
                                    child: TextField(
                                      controller: _otpControllers[i],
                                      focusNode: _otpFocusNodes[i],
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      maxLength: 6,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      style: BloomTypography.headlineMd(
                                        color: cs.secondary,
                                      ).copyWith(
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                      decoration: InputDecoration(
                                        counterText: '',
                                        hintText: '•',
                                        hintStyle: BloomTypography.headlineMd(
                                          color: cs.outline,
                                        ),
                                        filled: true,
                                        fillColor: cs.surfaceContainerLow,
                                        contentPadding: EdgeInsets.zero,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            BloomRadius.md,
                                          ),
                                          borderSide: BorderSide(
                                            color: cs.outlineVariant,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            BloomRadius.md,
                                          ),
                                          borderSide: BorderSide(
                                            color: cs.outlineVariant,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            BloomRadius.md,
                                          ),
                                          borderSide: const BorderSide(
                                            color: BloomColors.primary,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                      onChanged: (val) =>
                                          _onOtpDigitChanged(i, val),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),

                          if (_errorText != null) ...[
                            const SizedBox(height: BloomSpacing.md),
                            _AuthBanner(text: _errorText!, isError: true),
                          ],

                          const SizedBox(height: BloomSpacing.lg),

                          ElevatedButton(
                            onPressed: _submitting ? null : _submitOtpCode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: BloomColors.primary,
                              foregroundColor: BloomColors.onPrimary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.md),
                              ),
                            ),
                            child: Text(
                              _submitting
                                  ? 'Verifying...'
                                  : 'Verify & Continue',
                              style: BloomTypography.labelLg(
                                color: BloomColors.onPrimary,
                              ),
                            ),
                          ),

                          const SizedBox(height: BloomSpacing.sm),

                          // Free-tier Supabase email confirmation link fallback
                          TextButton(
                            onPressed: _submitting
                                ? null
                                : _checkLinkConfirmedAndSignIn,
                            child: Text(
                              'Confirmed via email link? Continue',
                              style: BloomTypography.labelMd(
                                color: cs.secondary,
                              ),
                            ),
                          ),

                          const SizedBox(height: BloomSpacing.xs),

                          // Resend code row
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 4,
                            children: [
                              Text(
                                "Didn't receive the code?",
                                style: BloomTypography.bodyMd(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              InkWell(
                                onTap: _resending ? null : _resendCode,
                                child: Text(
                                  _resending ? 'Sending...' : 'Resend code',
                                  style: BloomTypography.labelMd(
                                    color: cs.secondary,
                                  ).copyWith(
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          if (_resendSuccess) ...[
                            const SizedBox(height: BloomSpacing.xs),
                            Text(
                              'New code sent to $_pendingEmail',
                              style: BloomTypography.labelMd(
                                color: BloomColors.success,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: BloomSpacing.xl),

                    InkWell(
                      onTap: () => setState(() {
                        _step = _AuthStep.credentials;
                        _isSignIn = false;
                        _errorText = null;
                      }),
                      child: Text(
                        'Use a different email address',
                        style: BloomTypography.labelMd(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StitchModeTab extends StatelessWidget {
  const _StitchModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: selected ? BloomColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(BloomRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: BloomTypography.labelLg(
              color: selected ? BloomColors.onPrimary : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthBanner extends StatelessWidget {
  const _AuthBanner({required this.text, required this.isError});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final bg = isError
        ? BloomColors.errorContainer
        : BloomColors.successContainer;
    final fg = isError
        ? BloomColors.onErrorContainer
        : BloomColors.onSuccessContainer;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(BloomSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(BloomRadius.md),
      ),
      child: Text(
        text,
        style: BloomTypography.bodyMd(color: fg),
      ),
    );
  }
}
