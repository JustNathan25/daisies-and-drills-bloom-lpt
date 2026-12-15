import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'legal_documents_screen.dart';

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

enum _AuthStep { credentials, verifyCode, changeEmail }

class _AuthScreenState extends State<AuthScreen> {
  static const int _maxFullNameLength = 36;
  static const int _maxEmailLength = 254;
  static const String _supportedPasswordSymbols = r'!@#$%^&*()-_=+[]{};:,.?/';
  static final RegExp _emailFormatRegex =
      RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
  static final RegExp _uppercaseRegex = RegExp(r'[A-Z]');
  static final RegExp _alphanumericRegex = RegExp(r'^[A-Za-z0-9]$');

  bool _isValidEmail(String email) {
    if (email.isEmpty || email.length > _maxEmailLength) return false;
    if (email.contains('..')) return false;
    return _emailFormatRegex.hasMatch(email);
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
  final _signUpEmailFocusNode = FocusNode();
  final _signUpPasswordController = TextEditingController();
  final _changeEmailController = TextEditingController();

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
  Timer? _resendCooldownTimer;
  int _resendCooldownSeconds = 0;
  String? _errorText;
  String? _infoText;
  String _pendingEmail = '';
  String _pendingPassword = '';
  String _pendingFullName = '';
  int? _liveLearnerCount;
  DateTime? _lastBackPressedAt;

  @override
  void initState() {
    super.initState();
    final displaced = widget.appState.sessionDisplacedNotice;
    if (displaced != null && displaced.isNotEmpty) {
      _infoText = displaced;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.appState.clearSessionDisplacedNotice();
      });
    }
    _loadLiveLearnerCount();
  }

  Future<void> _loadLiveLearnerCount() async {
    final count = await widget.appState.fetchTotalLearnerCount();
    if (!mounted || count == null || count <= 0) return;
    setState(() => _liveLearnerCount = count);
  }

  String _formatCount(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final posFromRight = s.length - i;
      if (i > 0 && posFromRight % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  @override
  void dispose() {
    _resendCooldownTimer?.cancel();
    _signInEmailController.dispose();
    _signInPasswordController.dispose();
    _signUpNameController.dispose();
    _signUpEmailController.dispose();
    _signUpEmailFocusNode.dispose();
    _signUpPasswordController.dispose();
    _changeEmailController.dispose();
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

  void _startResendCooldown([int seconds = 60]) {
    _resendCooldownTimer?.cancel();
    setState(() => _resendCooldownSeconds = seconds);
    _resendCooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _resendCooldownSeconds = 0);
      } else {
        setState(() => _resendCooldownSeconds--);
      }
    });
  }

  String _friendlyAuthError(Object error, {required String fallback}) {
    if (error is AuthException) {
      final lower = error.message.toLowerCase();
      if (lower.contains('invalid login credentials')) {
        return 'Incorrect email or password. Please try again.';
      }
      if (lower.contains('already registered') ||
          lower.contains('already been registered')) {
        return 'An account with this email already exists. Try signing in instead.';
      }
      if (lower.contains('token has expired') ||
          (lower.contains('otp') && lower.contains('invalid'))) {
        return 'That verification code is invalid or expired. Request a new code and try again.';
      }
      if (lower.contains('rate limit') ||
          lower.contains('for security purposes') ||
          lower.contains('too many requests')) {
        return 'Too many requests. Please wait a moment before trying again.';
      }
      if (lower.contains('provider is not enabled')) {
        return 'Google Sign-In is not enabled yet. Please sign in with email and password.';
      }
      return error.message;
    }
    final raw = error.toString().toLowerCase();
    if (raw.contains('socketexception') ||
        raw.contains('failed host lookup') ||
        raw.contains('clientexception') ||
        raw.contains('timed out') ||
        raw.contains('network')) {
      return 'You appear to be offline. Please check your internet connection and try again.';
    }
    return fallback;
  }

  Future<void> _submitSignIn() async {
    final email = _signInEmailController.text.trim();
    final password = _signInPasswordController.text;

    if (!_isValidEmail(email)) {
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
        setState(
          () => _errorText = _friendlyAuthError(
            e,
            fallback: 'Could not sign in. Please try again.',
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorText = _friendlyAuthError(
            e,
            fallback: 'Could not sign in right now. Please try again.',
          ),
        );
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
    if (!_isValidEmail(email)) {
      setState(
        () => _errorText = 'Please enter a valid email address.',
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
      if (needsOtp) {
        if (!SupabaseConfig.requireEmailConfirmation) {
          // Enter the app immediately in Verify-Later mode when email confirmation is off
          await widget.appState.continueWithoutEmailVerification(
            email: email,
            fullName: fullName,
          );
          if (!mounted) return;
          widget.onAuthenticated();
          return;
        }
        setState(() {
          _pendingEmail = email;
          _pendingPassword = password;
          _step = _AuthStep.verifyCode;
          _resendSuccess = false;
          _clearOtp();
        });
      } else {
        await _saveSignUpProfileIfProvided();
        if (!mounted) return;
        widget.onAuthenticated();
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorText = _friendlyAuthError(
            e,
            fallback: 'Could not create your account right now. Please try again.',
          ),
        );
      }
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
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorText = _friendlyAuthError(
            e,
            fallback: 'Verification failed. Please check your code and try again.',
          ),
        );
      }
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
        setState(
          () => _errorText = _friendlyAuthError(
            e,
            fallback: 'Could not verify your email status right now.',
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorText = _friendlyAuthError(
            e,
            fallback: 'Could not verify your email status right now. Please try again.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resendCode() async {
    if (_resending || _resendCooldownSeconds > 0) return;
    setState(() {
      _resending = true;
      _errorText = null;
      _resendSuccess = false;
    });

    try {
      await widget.appState.resendSignupCode(email: _pendingEmail);
      if (mounted) {
        setState(() => _resendSuccess = true);
        _startResendCooldown(60);
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorText = _friendlyAuthError(
            e,
            fallback: 'Could not resend the code right now. Please try again.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _signInEmailController.text.trim();
    if (!_isValidEmail(email)) {
      setState(
        () => _errorText =
            'Enter a valid email address above first, then tap Forgot password.',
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
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorText = _friendlyAuthError(
            e,
            fallback: 'Could not send reset email right now. Please try again.',
          ),
        );
      }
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
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorText = _friendlyAuthError(
            e,
            fallback:
                'Could not complete Google Sign-In. Please try again or use email and password.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _onOtpDigitChanged(int index, String value) {
    if (_errorText != null) {
      _errorText = null;
    }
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
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    final cs = Theme.of(context).colorScheme;
    return InputDecoration(
      hintText: hint,
      hintStyle: BloomTypography.bodyMd(color: cs.outline),
      filled: true,
      fillColor: cs.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 19, color: cs.onSurfaceVariant)
          : null,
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

  Future<void> _submitChangeEmail() async {
    final newEmail = _changeEmailController.text.trim();
    if (!_isValidEmail(newEmail)) {
      setState(
        () => _errorText = 'Please enter a valid email address.',
      );
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
      _infoText = null;
    });

    try {
      if (_pendingPassword.isNotEmpty) {
        final needsOtp = await widget.appState.signUpWithEmail(
          email: newEmail,
          password: _pendingPassword,
          fullName: _pendingFullName,
        );
        if (!mounted) return;
        if (!needsOtp) {
          await _saveSignUpProfileIfProvided();
          if (!mounted) return;
          widget.onAuthenticated();
          return;
        }
      } else {
        await widget.appState.resendSignupCode(email: newEmail);
        if (!mounted) return;
      }

      _clearOtp();
      setState(() {
        _pendingEmail = newEmail;
        _signUpEmailController.text = newEmail;
        _step = _AuthStep.verifyCode;
        _resendSuccess = true;
        _errorText = null;
      });
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorText = _friendlyAuthError(
            e,
            fallback: 'Could not update email right now. Please try again.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _handleSystemBack() {
    if (_step == _AuthStep.changeEmail) {
      setState(() {
        _step = _AuthStep.verifyCode;
        _errorText = null;
      });
      return;
    }
    if (_step == _AuthStep.verifyCode) {
      setState(() {
        _step = _AuthStep.credentials;
        _errorText = null;
      });
      return;
    }
    final now = DateTime.now();
    if (_lastBackPressedAt != null &&
        now.difference(_lastBackPressedAt!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBackPressedAt = now;
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Press back again to exit'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleSystemBack();
        }
      },
      child: Scaffold(
        backgroundColor: cs.surface,
        body: switch (_step) {
          _AuthStep.credentials => _buildSignInSignUpScreen(context),
          _AuthStep.verifyCode => SafeArea(child: _buildConfirmCodeScreen(context)),
          _AuthStep.changeEmail => SafeArea(child: _buildChangeEmailScreen(context)),
        },
      ),
    );
  }

  /// Exact Stitch "Sign In & Sign Up (Lively)" Screen
  Widget _buildSignInSignUpScreen(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: BloomSpacing.xl),
      child: Column(
        children: [
          BloomLivelyHeader(
            topPadding: BloomSpacing.lg,
            bottomPadding: BloomSpacing.xl,
            child: Column(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cs.surfaceContainerLowest,
                    border: Border.all(
                      color: cs.surfaceContainerLowest,
                      width: 4,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x243A1D0C),
                        blurRadius: 20,
                        offset: Offset(0, 6),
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
                  'Ready to Bloom, Future LPT?',
                  style: BloomTypography.displayLgMobile(color: headerFg),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: BloomSpacing.xs),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Text(
                    _isSignIn
                        ? 'Sign in and keep your daily LPT drill streak shining.'
                        : 'Join future Filipino teachers blooming one drill at a time.',
                    style: BloomTypography.bodyMd(color: headerSubFg),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: BloomSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(BloomRadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_florist,
                        size: 16,
                        color: cs.secondary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          _liveLearnerCount != null
                              ? '${_formatCount(_liveLearnerCount!)} ${_liveLearnerCount == 1 ? 'teacher' : 'teachers'} drilling'
                              : 'Bloom LPT • PRC LET Reviewer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BloomTypography.labelMd(
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.pageMargin,
              BloomSpacing.lg,
              BloomSpacing.pageMargin,
              0,
            ),
            child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 384),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Overlapping Elevated Auth Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(BloomSpacing.lg),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(BloomRadius.xl),
                          border: Border.all(color: cs.outlineVariant),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x103A1D0C),
                              blurRadius: 18,
                              offset: Offset(0, 6),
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
      ],
    ),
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
            prefixIcon: Icons.mail_outline,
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
            prefixIcon: Icons.lock_outline,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _submitting ? 'Signing in...' : 'Sign In',
                  style: BloomTypography.labelLg(color: BloomColors.onPrimary),
                ),
                if (!_submitting) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward,
                    size: 18,
                    color: BloomColors.onPrimary,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: BloomSpacing.sm),
        Text.rich(
          TextSpan(
            style: BloomTypography.labelSm(color: cs.onSurfaceVariant)
                .copyWith(height: 1.4),
            children: [
              const TextSpan(text: 'By signing in, you agree to our '),
              TextSpan(
                text: 'Terms & User Agreement',
                style: BloomTypography.labelSm(color: cs.secondary).copyWith(
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () => openLegalDocument(
                        context,
                        type: LegalDocType.terms,
                      ),
              ),
              const TextSpan(text: ' and '),
              TextSpan(
                text: 'Privacy Policy',
                style: BloomTypography.labelSm(color: cs.secondary).copyWith(
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () => openLegalDocument(
                        context,
                        type: LegalDocType.privacy,
                      ),
              ),
              const TextSpan(text: '.'),
            ],
          ),
          textAlign: TextAlign.center,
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
            prefixIcon: Icons.person_outline,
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
          focusNode: _signUpEmailFocusNode,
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
            prefixIcon: Icons.mail_outline,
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
            prefixIcon: Icons.lock_outline,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _submitting ? 'Creating account...' : 'Create Account',
                  style: BloomTypography.labelLg(color: BloomColors.onPrimary),
                ),
                if (!_submitting) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward,
                    size: 18,
                    color: BloomColors.onPrimary,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: BloomSpacing.sm),
        Text.rich(
          TextSpan(
            style: BloomTypography.labelSm(color: cs.onSurfaceVariant)
                .copyWith(height: 1.4),
            children: [
              const TextSpan(text: 'By creating an account, you agree to our '),
              TextSpan(
                text: 'Terms & User Agreement',
                style: BloomTypography.labelSm(color: cs.secondary).copyWith(
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () => openLegalDocument(
                        context,
                        type: LegalDocType.terms,
                      ),
              ),
              const TextSpan(text: ' and '),
              TextSpan(
                text: 'Privacy Policy',
                style: BloomTypography.labelSm(color: cs.secondary).copyWith(
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () => openLegalDocument(
                        context,
                        type: LegalDocType.privacy,
                      ),
              ),
              const TextSpan(text: '.'),
            ],
          ),
          textAlign: TextAlign.center,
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
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 50,
                                    ),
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

                          // Verify later option so learners can start reviewing immediately
                          OutlinedButton(
                            onPressed: _submitting
                                ? null
                                : () async {
                                    setState(() => _submitting = true);
                                    try {
                                      await widget.appState
                                          .continueWithoutEmailVerification(
                                        email: _pendingEmail,
                                        fullName: _pendingFullName,
                                      );
                                      if (!mounted) return;
                                      widget.onAuthenticated();
                                    } finally {
                                      if (mounted) {
                                        setState(() => _submitting = false);
                                      }
                                    }
                                  },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: cs.secondary,
                              side: BorderSide(color: cs.outlineVariant),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 11,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.md),
                              ),
                            ),
                            child: Text(
                              'Verify later',
                              style: BloomTypography.labelLg(
                                color: cs.secondary,
                              ),
                            ),
                          ),

                          const SizedBox(height: BloomSpacing.sm),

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
                                onTap: (_resending || _resendCooldownSeconds > 0)
                                    ? null
                                    : _resendCode,
                                child: Text(
                                  _resending
                                      ? 'Sending...'
                                      : _resendCooldownSeconds > 0
                                          ? 'Resend in ${_resendCooldownSeconds}s'
                                          : 'Resend code',
                                  style: BloomTypography.labelMd(
                                    color: _resendCooldownSeconds > 0
                                        ? cs.onSurfaceVariant
                                        : cs.secondary,
                                  ).copyWith(
                                    decoration: _resendCooldownSeconds > 0
                                        ? TextDecoration.none
                                        : TextDecoration.underline,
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
                      onTap: () {
                        _changeEmailController.clear();
                        setState(() {
                          _step = _AuthStep.changeEmail;
                          _errorText = null;
                          _infoText = null;
                        });
                      },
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

  /// Dedicated "Use a different email" view that saves and returns to Verify Code
  Widget _buildChangeEmailScreen(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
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
                  _step = _AuthStep.verifyCode;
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
                        Icons.alternate_email_rounded,
                        size: 28,
                        color: cs.secondary,
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.md),
                    Text(
                      'Enter a new email',
                      style: BloomTypography.displayLgMobile(
                        color: cs.secondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: BloomSpacing.xs),
                    Text(
                      'We will send a fresh 6-digit verification code to your new email address.',
                      style: BloomTypography.bodyMd(
                        color: cs.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_pendingEmail.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Current: $_pendingEmail',
                        style: BloomTypography.labelMd(color: cs.secondary),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: BloomSpacing.xl),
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
                            'New Email Address',
                            style: BloomTypography.labelMd(color: cs.secondary),
                          ),
                          const SizedBox(height: BloomSpacing.xs),
                          TextField(
                            controller: _changeEmailController,
                            autofocus: true,
                            keyboardType: TextInputType.emailAddress,
                            autocorrect: false,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(_maxEmailLength),
                              FilteringTextInputFormatter.deny(RegExp(r'\s')),
                            ],
                            onSubmitted: (_) =>
                                _submitting ? null : _submitChangeEmail(),
                            decoration: _stitchInputDecoration(
                              context,
                              hint: 'mariaclara@gmail.com',
                              prefixIcon: Icons.mail_outline,
                            ),
                          ),
                          if (_errorText != null) ...[
                            const SizedBox(height: BloomSpacing.md),
                            _AuthBanner(text: _errorText!, isError: true),
                          ],
                          const SizedBox(height: BloomSpacing.lg),
                          ElevatedButton(
                            onPressed: _submitting ? null : _submitChangeEmail,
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
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _submitting
                                      ? 'Saving...'
                                      : 'Save & Send Code',
                                  style: BloomTypography.labelLg(
                                    color: BloomColors.onPrimary,
                                  ),
                                ),
                                if (!_submitting) ...[
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward,
                                    size: 18,
                                    color: BloomColors.onPrimary,
                                  ),
                                ],
                              ],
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
