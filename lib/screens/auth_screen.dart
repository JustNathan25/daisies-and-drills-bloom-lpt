import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Required authentication gate for Daisies&Drills: Bloom LPT.
/// No guest mode — learners must sign in or create an account and confirm
/// their email address using the verification code sent by Supabase.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.appState,
    required this.onAuthenticated,
    this.onExplorePreview,
  });

  final BloomAppState appState;
  final VoidCallback onAuthenticated;
  final VoidCallback? onExplorePreview;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

enum _AuthStep { credentials, verifyCode }

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _codeController = TextEditingController();

  bool _isSignUp = true;
  _AuthStep _step = _AuthStep.credentials;
  bool _submitting = false;
  bool _resending = false;
  String? _errorText;
  String? _infoText;
  String _pendingEmail = '';
  String _pendingPassword = '';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submitCredentials() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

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
    if (_isSignUp && password != _confirmPasswordController.text) {
      setState(() => _errorText = 'Passwords do not match.');
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
      _infoText = null;
    });

    try {
      if (_isSignUp) {
        final needsOtp = await widget.appState.signUpWithEmail(
          email: email,
          password: password,
        );
        if (!mounted) return;
        if (needsOtp) {
          setState(() {
            _pendingEmail = email;
            _pendingPassword = password;
            _step = _AuthStep.verifyCode;
            _codeController.clear();
            _infoText =
                'Confirmation email sent to $email. Click the link in your email (or enter the code if shown), then continue below.';
          });
        } else {
          widget.onAuthenticated();
        }
      } else {
        await widget.appState.signInWithEmail(
          email: email,
          password: password,
        );
        if (!mounted) return;
        widget.onAuthenticated();
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      final lower = e.message.toLowerCase();
      if (lower.contains('not confirmed') || lower.contains('confirm')) {
        setState(() {
          _pendingEmail = email;
          _pendingPassword = password;
          _step = _AuthStep.verifyCode;
          _errorText = null;
          _infoText =
              'Your email is not confirmed yet. Click the confirmation link sent to $email, then tap "I\'ve Confirmed — Continue" below.';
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

  Future<void> _checkLinkConfirmedAndSignIn() async {
    if (_pendingPassword.isEmpty) {
      setState(() {
        _step = _AuthStep.credentials;
        _isSignUp = false;
        _infoText = 'Please sign in with your confirmed email and password.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
      _infoText = null;
    });

    try {
      await widget.appState.signInWithEmail(
        email: _pendingEmail,
        password: _pendingPassword,
      );
      if (!mounted) return;
      widget.onAuthenticated();
    } on AuthException catch (e) {
      if (!mounted) return;
      final lower = e.message.toLowerCase();
      if (lower.contains('not confirmed') || lower.contains('confirm')) {
        setState(() {
          _errorText =
              'Email not confirmed yet. Open the Supabase email in your inbox (or Spam), click the confirmation link, then tap again.';
        });
      } else {
        setState(() => _errorText = e.message);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorText = 'Could not verify status: $e');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitOtpCode() async {
    final code = _codeController.text.trim();
    if (code.length < 6) {
      setState(
        () => _errorText = 'Please enter the confirmation code from your email.',
      );
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
      _infoText = null;
    });

    try {
      await widget.appState.verifySignupCode(
        email: _pendingEmail,
        code: code,
      );
      if (!mounted) return;
      widget.onAuthenticated();
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (e) {
      if (mounted) {
        setState(() => _errorText = 'Verification failed: $e');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resendCode() async {
    setState(() {
      _resending = true;
      _errorText = null;
      _infoText = null;
    });

    try {
      await widget.appState.resendSignupCode(email: _pendingEmail);
      if (mounted) {
        setState(() {
          _infoText = 'A new confirmation code was sent to $_pendingEmail.';
        });
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (e) {
      if (mounted) setState(() => _errorText = 'Could not resend code: $e');
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BloomColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.xl,
            BloomSpacing.xl,
            BloomSpacing.xl,
            BloomSpacing.section,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Brand header
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: BloomColors.primary, width: 1.5),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/app_logo.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daisies&Drills',
                        style: BloomTypography.titleLg(
                          color: BloomColors.secondary,
                        ),
                      ),
                      Text(
                        'Bloom LPT • Account Required',
                        style: BloomTypography.labelMd(),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.xl),

              if (_step == _AuthStep.credentials)
                _buildCredentialsStep()
              else
                _buildVerifyCodeStep(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCredentialsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isSignUp ? 'Create your LPT account' : 'Welcome back, future LPT!',
          style: BloomTypography.headlineLg(),
        ),
        const SizedBox(height: BloomSpacing.xs),
        Text(
          _isSignUp
              ? 'Sign up with your email and verify using a confirmation code to save your PRC review progress.'
              : 'Sign in with your verified account to continue your LPT drills.',
          style: BloomTypography.bodyMd(),
        ),
        const SizedBox(height: BloomSpacing.xl),

        // Segmented toggle
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: BloomColors.surfaceContainer,
            borderRadius: BorderRadius.circular(BloomRadius.md),
          ),
          child: Row(
            children: [
              Expanded(
                child: _AuthTabButton(
                  label: 'Create Account',
                  selected: _isSignUp,
                  onTap: () => setState(() {
                    _isSignUp = true;
                    _errorText = null;
                    _infoText = null;
                  }),
                ),
              ),
              Expanded(
                child: _AuthTabButton(
                  label: 'Sign In',
                  selected: !_isSignUp,
                  onTap: () => setState(() {
                    _isSignUp = false;
                    _errorText = null;
                    _infoText = null;
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: BloomSpacing.xl),

        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'Email Address',
            hintText: 'future.lpt@example.com',
            prefixIcon: Icon(Icons.email_outlined),
          ),
        ),
        const SizedBox(height: BloomSpacing.md),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password',
            hintText: 'At least 6 characters',
            prefixIcon: Icon(Icons.lock_outline),
          ),
        ),
        if (_isSignUp) ...[
          const SizedBox(height: BloomSpacing.md),
          TextField(
            controller: _confirmPasswordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Confirm Password',
              hintText: 'Re-enter your password',
              prefixIcon: Icon(Icons.lock_reset_outlined),
            ),
          ),
        ],

        if (_errorText != null) ...[
          const SizedBox(height: BloomSpacing.md),
          _MessageBanner(text: _errorText!, isError: true),
        ],
        if (_infoText != null) ...[
          const SizedBox(height: BloomSpacing.md),
          _MessageBanner(text: _infoText!, isError: false),
        ],

        const SizedBox(height: BloomSpacing.xl),
        BloomPrimaryButton(
          label: _submitting
              ? 'Please wait...'
              : (_isSignUp ? 'Create Account' : 'Sign In'),
          icon: _isSignUp ? Icons.mark_email_read_outlined : Icons.login,
          onPressed: _submitting ? null : _submitCredentials,
        ),
        if (widget.onExplorePreview != null) ...[
          const SizedBox(height: BloomSpacing.md),
          BloomSecondaryButton(
            label: 'Explore Sample Preview',
            icon: Icons.visibility_outlined,
            onPressed: _submitting ? null : widget.onExplorePreview,
          ),
          const SizedBox(height: BloomSpacing.xs),
          Center(
            child: Text(
              'Try 3 sample reviewers & a 5-item drill before registering.',
              style: BloomTypography.labelSm(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVerifyCodeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Confirm your email',
          style: BloomTypography.headlineLg(),
        ),
        const SizedBox(height: BloomSpacing.xs),
        Text(
          'We sent a confirmation email to $_pendingEmail. Click the confirmation link in your inbox, then tap the button below.',
          style: BloomTypography.bodyMd(),
        ),
        const SizedBox(height: BloomSpacing.xl),

        BloomPrimaryButton(
          label: _submitting ? 'Checking...' : "I've Confirmed — Continue",
          icon: Icons.verified_outlined,
          onPressed: _submitting ? null : _checkLinkConfirmedAndSignIn,
        ),
        const SizedBox(height: BloomSpacing.md),
        BloomSecondaryButton(
          label: _resending ? 'Sending email...' : 'Resend Confirmation Email',
          icon: Icons.refresh,
          onPressed: _resending || _submitting ? null : _resendCode,
        ),
        const SizedBox(height: BloomSpacing.xl),

        BloomCard(
          radius: BloomRadius.xl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Have a 6-digit code instead?',
                style: BloomTypography.labelLg(),
              ),
              const SizedBox(height: BloomSpacing.xs),
              Text(
                'If your email includes a verification code, enter it here.',
                style: BloomTypography.bodyMd().copyWith(fontSize: 13),
              ),
              const SizedBox(height: BloomSpacing.md),
              TextField(
                controller: _codeController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 8,
                style: BloomTypography.metricLg(color: BloomColors.secondary)
                    .copyWith(letterSpacing: 6),
                decoration: const InputDecoration(
                  hintText: '000000',
                  counterText: '',
                ),
              ),
              const SizedBox(height: BloomSpacing.md),
              BloomSecondaryButton(
                label: _submitting ? 'Verifying...' : 'Verify with Code',
                icon: Icons.pin_outlined,
                onPressed: _submitting ? null : _submitOtpCode,
              ),
            ],
          ),
        ),

        if (_errorText != null) ...[
          const SizedBox(height: BloomSpacing.md),
          _MessageBanner(text: _errorText!, isError: true),
        ],
        if (_infoText != null) ...[
          const SizedBox(height: BloomSpacing.md),
          _MessageBanner(text: _infoText!, isError: false),
        ],

        const SizedBox(height: BloomSpacing.md),
        Center(
          child: TextButton(
            onPressed: _submitting
                ? null
                : () => setState(() {
                      _step = _AuthStep.credentials;
                      _errorText = null;
                      _infoText = null;
                    }),
            child: Text(
              'Use a different email',
              style: BloomTypography.labelLg(color: BloomColors.secondary),
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthTabButton extends StatelessWidget {
  const _AuthTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(BloomRadius.sm),
      onTap: onTap,
      child: AnimatedContainer(
        duration: BloomMotion.stateChange,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? BloomColors.surfaceContainerLowest
              : Colors.transparent,
          borderRadius: BorderRadius.circular(BloomRadius.sm),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: BloomTypography.labelLg(
            color: selected
                ? BloomColors.secondary
                : BloomColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _MessageBanner extends StatelessWidget {
  const _MessageBanner({required this.text, required this.isError});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(BloomSpacing.md),
      decoration: BoxDecoration(
        color: isError
            ? BloomColors.errorContainer
            : BloomColors.successContainer,
        borderRadius: BorderRadius.circular(BloomRadius.md),
      ),
      child: Text(
        text,
        style: BloomTypography.labelMd(
          color: isError
              ? BloomColors.onErrorContainer
              : BloomColors.onSuccessContainer,
        ),
      ),
    );
  }
}
