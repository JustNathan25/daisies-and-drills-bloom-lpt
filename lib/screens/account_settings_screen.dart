import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Facebook-style Account Center & Security Screen powered by live Supabase Auth:
/// - Personal Details: Display Name, Email Address, Verification Status & Resend
/// - Password & Security: Change Password, Send Password Reset Email, Single-Device Guard
class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({
    super.key,
    required this.appState,
    required this.onExitPreviewToAuth,
  });

  final BloomAppState appState;
  final VoidCallback onExitPreviewToAuth;

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  bool _busy = false;

  BloomAppState get appState => widget.appState;

  User? get _currentUser {
    try {
      return Supabase.instance.client.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _refreshAuthUser() async {
    try {
      await Supabase.instance.client.auth.getUser();
      if (mounted) setState(() {});
    } catch (_) {
      // Ignore offline refresh errors
    }
  }

  Future<void> _editDisplayName() async {
    final controller = TextEditingController(
      text: appState.learnerName == 'Future Teacher' ||
              appState.learnerName == 'Guro'
          ? ''
          : appState.learnerName,
    );
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          appState.tr('Edit Display Name', 'Palitan ang Pangalan'),
          style: BloomTypography.titleLg(
            color: Theme.of(ctx).colorScheme.secondary,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: appState.tr('Display Name', 'Pangalan'),
            hintText: 'e.g. Nathan',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(appState.tr('Cancel', 'Kanselahin')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(appState.tr('Save', 'I-save')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (saved != null && saved.isNotEmpty) {
      await appState.updateProfile(learnerName: saved);
      _showSnack(
        appState.tr('Display name updated!', 'Na-update ang iyong pangalan!'),
      );
    }
  }

  Future<void> _changeEmailDialog() async {
    final user = _currentUser;
    if (user == null) {
      _showSnack(
        appState.tr(
          'Sign in to update your email address.',
          'Mag-sign in muna para palitan ang email.',
        ),
      );
      return;
    }

    final controller = TextEditingController(text: user.email ?? '');
    final newEmail = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          appState.tr('Update Email Address', 'Palitan ang Email'),
          style: BloomTypography.titleLg(
            color: Theme.of(ctx).colorScheme.secondary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appState.tr(
                'We will send a confirmation link to your new email address before the change takes effect.',
                'Magpapadala kami ng confirmation link sa bagong email bago ito magkabisa.',
              ),
              style: BloomTypography.bodyMd(
                color: Theme.of(ctx).colorScheme.onSurfaceVariant,
              ).copyWith(fontSize: 13),
            ),
            const SizedBox(height: BloomSpacing.md),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: appState.tr('New Email Address', 'Bagong Email'),
                hintText: 'you@example.com',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(appState.tr('Cancel', 'Kanselahin')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(appState.tr('Update', 'I-update')),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newEmail == null || newEmail.isEmpty) return;
    if (!newEmail.contains('@') || !newEmail.contains('.')) {
      _showSnack(
        appState.tr(
          'Please enter a valid email address.',
          'Maglagay ng wastong email address.',
        ),
      );
      return;
    }
    if (newEmail.toLowerCase() == (user.email ?? '').toLowerCase()) {
      _showSnack(
        appState.tr(
          'That is already your current email address.',
          'Iyan na ang kasalukuyan mong email address.',
        ),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(email: newEmail),
      );
      await _refreshAuthUser();
      _showSnack(
        appState.tr(
          'Confirmation email sent to $newEmail! Check your inbox to verify.',
          'Nagpadala ng confirmation sa $newEmail! Tingnan ang iyong inbox.',
        ),
      );
    } on AuthException catch (e) {
      _showSnack(e.message);
    } catch (_) {
      _showSnack(
        appState.tr(
          'Could not update email right now. Check your connection.',
          'Hindi ma-update ang email ngayon. Suriin ang iyong internet.',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resendVerificationEmail() async {
    final user = _currentUser;
    final targetEmail = user?.newEmail ?? user?.email;
    if (user == null || targetEmail == null || targetEmail.isEmpty) return;

    setState(() => _busy = true);
    try {
      await Supabase.instance.client.auth.resend(
        type: user.newEmail != null ? OtpType.emailChange : OtpType.signup,
        email: targetEmail,
      );
      _showSnack(
        appState.tr(
          'Verification email resent to $targetEmail.',
          'Naipadala muli ang verification email sa $targetEmail.',
        ),
      );
    } on AuthException catch (e) {
      _showSnack(e.message);
    } catch (_) {
      _showSnack(
        appState.tr(
          'Could not resend verification right now.',
          'Hindi maipadala muli ang verification ngayon.',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changePasswordDialog() async {
    final user = _currentUser;
    if (user == null) {
      _showSnack(
        appState.tr(
          'Sign in to change your password.',
          'Mag-sign in muna para palitan ang password.',
        ),
      );
      return;
    }

    final newPass = TextEditingController();
    final confirmPass = TextEditingController();
    var obscureNew = true;
    var obscureConfirm = true;
    String? errorText;

    final confirmedPassword = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            appState.tr('Change Password', 'Palitan ang Password'),
            style: BloomTypography.titleLg(
              color: Theme.of(ctx).colorScheme.secondary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: newPass,
                obscureText: obscureNew,
                decoration: InputDecoration(
                  labelText: appState.tr('New Password', 'Bagong Password'),
                  hintText: 'At least 6 characters',
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureNew
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () =>
                        setDialogState(() => obscureNew = !obscureNew),
                  ),
                ),
              ),
              const SizedBox(height: BloomSpacing.sm),
              TextField(
                controller: confirmPass,
                obscureText: obscureConfirm,
                decoration: InputDecoration(
                  labelText:
                      appState.tr('Confirm Password', 'Kumpirmahin ang Password'),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () =>
                        setDialogState(() => obscureConfirm = !obscureConfirm),
                  ),
                ),
              ),
              if (errorText != null) ...[
                const SizedBox(height: BloomSpacing.sm),
                Text(
                  errorText!,
                  style: BloomTypography.labelSm(
                    color: Theme.of(ctx).colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(appState.tr('Cancel', 'Kanselahin')),
            ),
            ElevatedButton(
              onPressed: () {
                final p1 = newPass.text;
                final p2 = confirmPass.text;
                if (p1.length < 6) {
                  setDialogState(
                    () => errorText = appState.tr(
                      'Password must be at least 6 characters.',
                      'Dapat hindi bababa sa 6 na karakter ang password.',
                    ),
                  );
                  return;
                }
                if (p1 != p2) {
                  setDialogState(
                    () => errorText = appState.tr(
                      'Passwords do not match.',
                      'Hindi magkatugma ang mga password.',
                    ),
                  );
                  return;
                }
                Navigator.pop(ctx, p1);
              },
              child: Text(appState.tr('Save Password', 'I-save ang Password')),
            ),
          ],
        ),
      ),
    );

    newPass.dispose();
    confirmPass.dispose();
    if (confirmedPassword == null) return;

    setState(() => _busy = true);
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: confirmedPassword),
      );
      _showSnack(
        appState.tr(
          'Password updated successfully!',
          'Matagumpay na napalitan ang iyong password!',
        ),
      );
    } on AuthException catch (e) {
      _showSnack(e.message);
    } catch (_) {
      _showSnack(
        appState.tr(
          'Could not update password right now. Check your connection.',
          'Hindi mapalitan ang password ngayon. Suriin ang iyong internet.',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendPasswordResetEmail() async {
    final email = _currentUser?.email;
    if (email == null || email.isEmpty) return;

    setState(() => _busy = true);
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
      _showSnack(
        appState.tr(
          'Password reset link sent to $email.',
          'Naipadala ang password reset link sa $email.',
        ),
      );
    } on AuthException catch (e) {
      _showSnack(e.message);
    } catch (_) {
      _showSnack(
        appState.tr(
          'Could not send reset email right now.',
          'Hindi maipadala ang reset email ngayon.',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final user = _currentUser;
        final isSignedIn = user != null && !appState.isPreviewMode;
        final email = user?.email ?? 'Not signed in';
        final isVerified = user?.emailConfirmedAt != null;
        final pendingNewEmail = user?.newEmail;

        return Scaffold(
          backgroundColor: cs.surface,
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: BloomSpacing.section),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BloomLivelyHeader(
                  topPadding: BloomSpacing.sm,
                  bottomPadding: BloomSpacing.lg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: Icon(Icons.arrow_back, color: headerFg),
                            visualDensity: VisualDensity.compact,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            appState.tr('Account Center', 'Account Center'),
                            style: BloomTypography.headlineLg(color: headerFg),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          appState.tr(
                            'Manage your personal details, email verification, password & security.',
                            'Pamahalaan ang iyong pangalan, email, password at seguridad.',
                          ),
                          style: BloomTypography.bodyMd(color: headerSubFg),
                        ),
                      ),
                    ],
                  ),
                ),

                if (_busy)
                  const LinearProgressIndicator(
                    minHeight: 2.5,
                    color: BloomColors.secondary,
                  ),

                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        BloomSpacing.pageMargin,
                        BloomSpacing.lg,
                        BloomSpacing.pageMargin,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isSignedIn) ...[
                            BloomCard(
                              backgroundColor: cs.primaryContainer,
                              borderColor: BloomColors.primary,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    appState.tr(
                                      'Preview Mode Active',
                                      'Naka-Preview Mode',
                                    ),
                                    style: BloomTypography.titleMd(
                                      color: cs.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    appState.tr(
                                      'Create or sign in to a Bloom LPT account to manage your email, password, and cloud sync.',
                                      'Gumawa o mag-sign in sa Bloom LPT account para pamahalaan ang iyong email, password, at cloud sync.',
                                    ),
                                    style: BloomTypography.bodyMd(
                                      color: cs.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(height: BloomSpacing.md),
                                  BloomPrimaryButton(
                                    label: appState.tr(
                                      'Sign In / Create Account',
                                      'Mag-sign In / Gumawa ng Account',
                                    ),
                                    icon: Icons.login_rounded,
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      widget.onExitPreviewToAuth();
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: BloomSpacing.lg),
                          ],

                          // 1. Personal Details
                          Text(
                            appState.tr(
                              'Personal Details',
                              'Personal na Detalye',
                            ),
                            style: BloomTypography.titleMd(color: cs.secondary),
                          ),
                          const SizedBox(height: BloomSpacing.sm),
                          BloomCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                _AccountRow(
                                  icon: Icons.badge_outlined,
                                  title: appState.tr(
                                    'Display Name / Nickname',
                                    'Pangalan / Palayaw',
                                  ),
                                  subtitle: appState.learnerName,
                                  onTap: _editDisplayName,
                                ),
                                Divider(height: 1, color: cs.outlineVariant),
                                _AccountRow(
                                  icon: Icons.email_outlined,
                                  title: appState.tr(
                                    'Email Address',
                                    'Email Address',
                                  ),
                                  subtitle: pendingNewEmail != null
                                      ? '$email (Pending: $pendingNewEmail)'
                                      : email,
                                  trailingBadge: isSignedIn
                                      ? Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isVerified
                                                ? BloomColors.successContainer
                                                : cs.primaryContainer,
                                            borderRadius: BorderRadius.circular(
                                              BloomRadius.full,
                                            ),
                                          ),
                                          child: Text(
                                            isVerified
                                                ? appState.tr(
                                                    'Verified',
                                                    'Beripikado',
                                                  )
                                                : appState.tr(
                                                    'Unverified',
                                                    'Hindi pa',
                                                  ),
                                            style: BloomTypography.labelSm(
                                              color: isVerified
                                                  ? BloomColors
                                                      .onSuccessContainer
                                                  : cs.onPrimaryContainer,
                                            ).copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        )
                                      : null,
                                  onTap: isSignedIn ? _changeEmailDialog : null,
                                ),
                                if (isSignedIn &&
                                    (!isVerified || pendingNewEmail != null)) ...[
                                  Divider(height: 1, color: cs.outlineVariant),
                                  _AccountRow(
                                    icon: Icons.mark_email_read_outlined,
                                    title: appState.tr(
                                      'Verify / Resend Confirmation Email',
                                      'I-verify / Ipadala Muli ang Email',
                                    ),
                                    subtitle: appState.tr(
                                      'Send a fresh verification email to your inbox',
                                      'Magpadala ng bagong verification email',
                                    ),
                                    onTap: _busy ? null : _resendVerificationEmail,
                                  ),
                                ],
                              ],
                            ),
                          ),

                          const SizedBox(height: BloomSpacing.xl),

                          // 2. Password & Security
                          Text(
                            appState.tr(
                              'Password & Security',
                              'Password at Seguridad',
                            ),
                            style: BloomTypography.titleMd(color: cs.secondary),
                          ),
                          const SizedBox(height: BloomSpacing.sm),
                          BloomCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                _AccountRow(
                                  icon: Icons.lock_outline_rounded,
                                  title: appState.tr(
                                    'Change Password',
                                    'Palitan ang Password',
                                  ),
                                  subtitle: appState.tr(
                                    'Set a new password for your account',
                                    'Magtakda ng bagong password',
                                  ),
                                  onTap: isSignedIn && !_busy
                                      ? _changePasswordDialog
                                      : null,
                                ),
                                Divider(height: 1, color: cs.outlineVariant),
                                _AccountRow(
                                  icon: Icons.key_outlined,
                                  title: appState.tr(
                                    'Send Password Reset Email',
                                    'Magpadala ng Password Reset Email',
                                  ),
                                  subtitle: appState.tr(
                                    'Email a secure recovery link to $email',
                                    'Magpadala ng recovery link sa $email',
                                  ),
                                  onTap: isSignedIn && !_busy
                                      ? _sendPasswordResetEmail
                                      : null,
                                ),
                                Divider(height: 1, color: cs.outlineVariant),
                                _AccountRow(
                                  icon: Icons.phonelink_lock_rounded,
                                  title: appState.tr(
                                    'Single Active Device Protection',
                                    'Proteksyon sa Isang Aktibong Device',
                                  ),
                                  subtitle: appState.tr(
                                    'Enabled • New logins automatically sign out older devices',
                                    'Aktibo • Kusang magsa-sign out ang lumang device',
                                  ),
                                  trailingBadge: Icon(
                                    Icons.verified_user_rounded,
                                    size: 18,
                                    color: BloomColors.success,
                                  ),
                                  onTap: null,
                                ),
                                if (isSignedIn) ...[
                                  Divider(height: 1, color: cs.outlineVariant),
                                  _AccountRow(
                                    icon: Icons.fingerprint_rounded,
                                    title: appState.tr(
                                      'Account ID',
                                      'Account ID',
                                    ),
                                    subtitle:
                                        '${user.id.substring(0, 8)}… (Tap to copy for support)',
                                    onTap: () async {
                                      await Clipboard.setData(
                                        ClipboardData(text: user.id),
                                      );
                                      _showSnack(
                                        appState.tr(
                                          'Account ID copied to clipboard.',
                                          'Nakopya ang Account ID.',
                                        ),
                                      );
                                    },
                                  ),
                                ],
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
          ),
        );
      },
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailingBadge,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailingBadge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BloomSpacing.lg,
          vertical: BloomSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(BloomRadius.md),
              ),
              child: Icon(icon, size: 19, color: cs.onPrimaryContainer),
            ),
            const SizedBox(width: BloomSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: BloomTypography.titleMd(color: cs.onSurface),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.bodyMd(color: cs.onSurfaceVariant)
                        .copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            if (trailingBadge != null) ...[
              const SizedBox(width: BloomSpacing.xs),
              trailingBadge!,
            ],
            if (onTap != null) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant,
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
