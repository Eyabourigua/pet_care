import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../widgets/feedback.dart';
import '../widgets/loading_button.dart';

/// Affiché tant que l'email du compte n'est pas vérifié.
/// Vérifie automatiquement toutes les 5 secondes.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      // userChanges() émet après reload : l'AuthGate bascule tout seul.
      context.read<AuthViewModel>().checkEmailVerified();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    final vm = context.read<AuthViewModel>();
    final verified = await vm.checkEmailVerified();
    if (!mounted || verified) return;
    showMessage(
      context,
      vm.errorMessage ?? "Email pas encore vérifié. Cliquez sur le lien reçu.",
      error: vm.errorMessage != null,
    );
  }

  Future<void> _resend() async {
    final vm = context.read<AuthViewModel>();
    final ok = await vm.resendVerification();
    if (!mounted) return;
    showMessage(
      context,
      ok ? 'Email de vérification renvoyé.' : vm.errorMessage!,
      error: !ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Vérifiez votre email')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.mark_email_unread_outlined, size: 80),
              const SizedBox(height: 16),
              Text(
                'Un lien de vérification a été envoyé à\n${vm.currentEmail ?? ''}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                "Ouvrez-le pour activer votre compte. Cette page se mettra "
                "à jour automatiquement.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              LoadingButton(
                label: "J'ai vérifié mon email",
                icon: Icons.verified_outlined,
                isLoading: vm.isLoading,
                onPressed: _check,
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: vm.isLoading ? null : _resend,
                icon: const Icon(Icons.refresh),
                label: const Text("Renvoyer l'email"),
              ),
              TextButton.icon(
                onPressed: vm.isLoading ? null : vm.signOut,
                icon: const Icon(Icons.logout),
                label: const Text('Utiliser un autre compte'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
