import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Modal bottom sheet for Email + Password Sign-In / Sign-Up with Supabase.
Future<bool?> showBloomAuthSheet(
  BuildContext context, {
  required BloomAppState appState,
  bool initialSignUp = false,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: BloomColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _BloomAuthSheet(
      appState: appState,
      initialSignUp: initialSignUp,
    ),
  );
}

class _BloomAuthSheet extends StatefulWidget {
  const _BloomAuthSheet({
    required this.appState,
    required this.initialSignUp,
  });

  final BloomAppState appState;
  final bool initialSignUp;

  @override
  State<_BloomAuthSheet> createState() => _BloomAuthSheetState();
}

class _BloomAuthSheetState extends State<_BloomAuthSheet> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late bool _isSignUp = widget.initialSignUp;
  bool _submitting = false;
  String? _errorText;
  String? _infoText;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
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

    setState(() {
      _submitting = true;
      _errorText = null;
      _infoText = null;
    });

    try {
      if (_isSignUp) {
        final message = await widget.appState.signUpWithEmail(
          email: email,
          password: password,
        );
        if (!mounted) return;
        if (message != null) {
          setState(() {
            _infoText = message;
            _isSignUp = false;
          });
        } else {
          Navigator.of(context).pop(true);
        }
      } else {
        await widget.appState.signInWithEmail(
          email: email,
          password: password,
        );
        if (!mounted) return;
        Navigator.of(context).pop(true);
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (e) {
      if (mounted) {
        setState(() => _errorText = 'Could not connect to Supabase: $e');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        BloomSpacing.xl,
        BloomSpacing.md,
        BloomSpacing.xl,
        BloomSpacing.xl + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: BloomColors.outlineVariant,
                  borderRadius: BorderRadius.circular(BloomRadius.full),
                ),
              ),
            ),
            const SizedBox(height: BloomSpacing.lg),
            Text(
              _isSignUp ? 'Create Bloom LPT Account' : 'Sign In to Cloud Sync',
              style: BloomTypography.headlineMd(),
            ),
            const SizedBox(height: BloomSpacing.xs),
            Text(
              _isSignUp
                  ? 'Back up your LPT streak, drills, and bookmarks safely to Supabase.'
                  : 'Sign in to restore and sync your LPT progress across devices.',
              style: BloomTypography.bodyMd(),
            ),
            const SizedBox(height: BloomSpacing.lg),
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
            if (_errorText != null) ...[
              const SizedBox(height: BloomSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(BloomSpacing.md),
                decoration: BoxDecoration(
                  color: BloomColors.errorContainer,
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                ),
                child: Text(
                  _errorText!,
                  style: BloomTypography.labelMd(
                    color: BloomColors.onErrorContainer,
                  ),
                ),
              ),
            ],
            if (_infoText != null) ...[
              const SizedBox(height: BloomSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(BloomSpacing.md),
                decoration: BoxDecoration(
                  color: BloomColors.successContainer,
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                ),
                child: Text(
                  _infoText!,
                  style: BloomTypography.labelMd(
                    color: BloomColors.onSuccessContainer,
                  ),
                ),
              ),
            ],
            const SizedBox(height: BloomSpacing.lg),
            BloomPrimaryButton(
              label: _submitting
                  ? 'Please wait...'
                  : (_isSignUp ? 'Create Account & Sync' : 'Sign In & Sync'),
              icon: _isSignUp ? Icons.person_add_outlined : Icons.cloud_done,
              onPressed: _submitting ? null : _submit,
            ),
            const SizedBox(height: BloomSpacing.md),
            Center(
              child: TextButton(
                onPressed: _submitting
                    ? null
                    : () => setState(() {
                          _isSignUp = !_isSignUp;
                          _errorText = null;
                        }),
                child: Text(
                  _isSignUp
                      ? 'Already have an account? Sign In'
                      : 'New here? Create an Account',
                  style: BloomTypography.labelLg(color: BloomColors.secondary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
