import 'package:material_ui/material_ui.dart';
import '../config/app_config.dart';
import '../state/app_state.dart';
import '../theme/haibul_theme.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/space_background.dart';

/// Real backend-backed account management screen.
/// Never implements fake local authentication.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _isRegister = false;
  String? _statusMsg;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitAuth(HaibulAppState state) async {
    setState(() => _statusMsg = null);
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    final name = _nameCtrl.text.trim();

    if (!email.contains('@') || pass.length < 8) {
      setState(() =>
          _statusMsg = 'Enter a valid email and a password of 8+ characters.');
      return;
    }

    final ok = _isRegister
        ? await state.registerWithEmail(email, pass, name)
        : await state.signInWithEmail(email, pass);
    if (!mounted) return;
    if (ok) {
      _passCtrl.clear();
      setState(() => _statusMsg = _isRegister
          ? 'Account created and stored securely.'
          : 'Signed in securely.');
    } else if (state.authError != null) {
      setState(() => _statusMsg = state.authError);
    }
  }

  Future<void> _confirmDeleteAccount(HaibulAppState state) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(20),
          accentColor: HaibulColors.crimson,
          secondaryAccent: HaibulColors.violet,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Delete Account?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: HaibulColors.frostWhite,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'This permanently deletes your server account, active session, and local history.',
                style: TextStyle(fontSize: 13, color: HaibulColors.mutedIce),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          HaibulColors.crimson.withValues(alpha: 0.9),
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed == true && mounted) {
      final err = await state.deleteAccount();
      if (!mounted) return;
      setState(() => _statusMsg = err ?? 'Account and local data deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = HaibulScope.of(context);
    final user = state.currentUser;
    final hasBackend = state.hasBackendConfigured;

    return Scaffold(
      backgroundColor: HaibulColors.spaceBlack,
      body: SpaceBackground(
        accentTint: HaibulColors.electricBlue,
        secondaryTint: HaibulColors.violet,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 40),
                children: [
                  Row(
                    children: [
                      GlassIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        tooltip: 'Back',
                        size: 40,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Account & Privacy',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: HaibulColors.frostWhite,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  if (!hasBackend)
                    LiquidGlassContainer(
                      borderRadius: 22,
                      padding: const EdgeInsets.all(16),
                      accentColor: HaibulColors.statusStandby,
                      secondaryAccent: HaibulColors.electricBlue,
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.cloud_off_rounded,
                                  size: 18, color: HaibulColors.statusStandby),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Auth Backend Not Configured',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: HaibulColors.frostWhite,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text(
                            'No fake accounts are created locally. Deploy the included backend/ proxy with HTTPS and build with --dart-define=HAIBUL_API_BASE_URL=https://api.yourdomain.com to enable real Sign-In, Google Sign-In, Password Reset, and Account Deletion.',
                            style: TextStyle(
                              fontSize: 12.8,
                              height: 1.45,
                              color: HaibulColors.mutedIce,
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (_statusMsg != null) ...[
                    const SizedBox(height: 12),
                    LiquidGlassContainer(
                      borderRadius: 16,
                      padding: const EdgeInsets.all(12),
                      accentColor: HaibulColors.cyan,
                      child: Text(
                        _statusMsg!,
                        style: const TextStyle(
                          fontSize: 12.8,
                          color: HaibulColors.frostWhite,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  if (user != null) ...[
                    LiquidGlassContainer(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(18),
                      accentColor: HaibulColors.electricBlue,
                      secondaryAccent: HaibulColors.violet,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.displayName,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: HaibulColors.frostWhite,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.email,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: HaibulColors.mutedIce,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Tier: ${user.tier.label}  •  Daily Usage: ${user.dailyUsage}/${user.dailyLimit}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: HaibulColors.iceBlue,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _nameCtrl..text = user.displayName,
                            style: const TextStyle(color: HaibulColors.frostWhite),
                            decoration: const InputDecoration(
                              hintText: 'Update display name',
                              labelText: 'Display Name',
                              labelStyle: TextStyle(color: HaibulColors.mutedIce),
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: Colors.white24),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              FilledButton(
                                onPressed: () async {
                                  final err = await state
                                      .updateProfileName(_nameCtrl.text);
                                  if (!mounted) return;
                                  setState(() => _statusMsg =
                                      err ?? 'Profile updated.');
                                },
                                child: const Text('Save Profile'),
                              ),
                              OutlinedButton(
                                onPressed: state.signOut,
                                child: const Text('Sign Out'),
                              ),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: HaibulColors.coralGlow,
                                ),
                                onPressed: () => _confirmDeleteAccount(state),
                                child: const Text('Delete Account'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    LiquidGlassContainer(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(18),
                      accentColor: HaibulColors.electricBlue,
                      secondaryAccent: HaibulColors.violet,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _isRegister ? 'Create Account' : 'Sign In',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: HaibulColors.frostWhite,
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (_isRegister) ...[
                            TextField(
                              controller: _nameCtrl,
                              style: const TextStyle(color: HaibulColors.frostWhite),
                              decoration: const InputDecoration(
                                labelText: 'Display Name',
                                labelStyle: TextStyle(color: HaibulColors.mutedIce),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Colors.white24),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(color: HaibulColors.frostWhite),
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              labelStyle: TextStyle(color: HaibulColors.mutedIce),
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: Colors.white24),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _passCtrl,
                            obscureText: true,
                            style: const TextStyle(color: HaibulColors.frostWhite),
                            decoration: const InputDecoration(
                              labelText: 'Password (min 8 chars)',
                              labelStyle: TextStyle(color: HaibulColors.mutedIce),
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: Colors.white24),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: (!hasBackend || state.isAuthBusy)
                                ? null
                                : () => _submitAuth(state),
                            child: Text(state.isAuthBusy
                                ? 'Please wait…'
                                : (_isRegister ? 'Create Account' : 'Sign In')),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              TextButton(
                                onPressed: () =>
                                    setState(() => _isRegister = !_isRegister),
                                child: Text(_isRegister
                                    ? 'Already have an account?'
                                    : 'Need an account?'),
                              ),
                              TextButton(
                                onPressed: !hasBackend
                                    ? null
                                    : () async {
                                        final err = await state
                                            .requestPasswordReset(
                                                _emailCtrl.text.trim());
                                        if (!mounted) return;
                                        setState(() => _statusMsg = err ??
                                            'Reset request submitted.');
                                      },
                                child: const Text('Forgot Password?'),
                              ),
                            ],
                          ),
                          const Divider(color: Colors.white12, height: 24),
                          OutlinedButton.icon(
                            onPressed: null,
                            icon: const Icon(Icons.g_mobiledata_rounded, size: 22),
                            label: Text(
                              state.backendHealth.googleSignInConfigured
                                  ? 'Continue with Google (OAuth Ready)'
                                  : 'Google Sign-In (Requires OAuth Client ID)',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  LiquidGlassContainer(
                    borderRadius: 22,
                    padding: const EdgeInsets.all(16),
                    accentColor: HaibulColors.cyan,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Privacy & Security Controls',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: HaibulColors.frostWhite,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Token Storage: ${state.secureStorage.isHardwareBackedPlatform ? 'Android Keystore (AES-256-GCM)' : 'Volatile in-memory session (Web/Host)'}',
                          style: const TextStyle(
                              fontSize: 12.5, color: HaibulColors.iceBlue),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Privacy Policy: ${AppConfig.privacyPolicyUrl}',
                          style: TextStyle(
                              fontSize: 11.8, color: HaibulColors.mutedIce),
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
    );
  }
}
