import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/connectivity_viewmodel.dart';

/// Bandeau affiché en haut de l'application quand il n'y a pas de réseau.
/// Firestore continue de fonctionner hors ligne grâce à son cache local
/// et synchronise les modifications au retour de la connexion.
class OfflineBanner extends StatelessWidget {
  final Widget child;
  const OfflineBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityViewModel>().isOnline;
    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          child: online
              ? const SizedBox(width: double.infinity)
              : Material(
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.wifi_off,
                            size: 18,
                            color: Theme.of(context)
                                .colorScheme
                                .onErrorContainer,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Hors ligne : vos modifications seront synchronisées au retour du réseau.',
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
        Expanded(child: child),
      ],
    );
  }
}
