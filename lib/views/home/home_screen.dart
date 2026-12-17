import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/pet.dart';
import '../../viewmodels/pet_list_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../pets/pet_detail_screen.dart';
import '../pets/pet_form_screen.dart';
import '../profile/profile_screen.dart';
import '../widgets/state_views.dart';

/// Accueil : la liste de mes animaux, en temps réel.
class HomeScreen extends StatelessWidget {
  static const route = '/home';
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<ProfileViewModel>().user;
    final vm = context.watch<PetListViewModel>();
    final firstName = (user?.displayName ?? '').split(' ').first;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              firstName.isEmpty ? 'Bonjour' : 'Bonjour, $firstName',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
            const Text('Mes compagnons'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.pushNamed(context, ProfileScreen.route),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.1,
                ),
                foregroundImage: user?.photoUrl != null
                    ? NetworkImage(user!.photoUrl!)
                    : null,
                child: Text(
                  user?.initials ?? '',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: vm.hasPets
          ? FloatingActionButton.extended(
              onPressed: () =>
                  Navigator.pushNamed(context, PetFormScreen.route),
              icon: const Icon(Icons.add),
              label: const Text('Nouvel animal'),
            )
          : null,
      body: Builder(
        builder: (context) {
          if (vm.isInitialLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (vm.streamError != null) {
            return ErrorState(message: vm.streamError!);
          }
          if (!vm.hasPets) {
            return EmptyState(
              icon: Icons.pets,
              title: 'Aucun animal pour le moment',
              message:
                  'Ajoutez votre premier compagnon pour suivre ses vaccins, '
                  'ses repas et ses rendez-vous chez le vétérinaire.',
              action: SizedBox(
                width: 220,
                child: FilledButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, PetFormScreen.route),
                  icon: const Icon(Icons.add),
                  label: const Text('Ajouter un animal'),
                ),
              ),
            );
          }
          final pets = vm.pets;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: SearchBar(
                  hintText: 'Rechercher un animal',
                  leading: const Icon(Icons.search),
                  onChanged: vm.search,
                ),
              ),
              Expanded(
                child: pets.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        title: 'Aucun résultat',
                        message:
                            'Essayez un autre nom, une race ou une espèce.',
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.78,
                            ),
                        itemCount: pets.length,
                        itemBuilder: (_, i) => _PetCard(pet: pets[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PetCard extends StatelessWidget {
  final Pet pet;
  const _PetCard({required this.pet});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtitle = [
      pet.breed.isNotEmpty ? pet.breed : pet.species.label,
      if (pet.ageLabel != null) pet.ageLabel!,
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          PetDetailScreen.route,
          arguments: pet.id,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Hero(
                tag: 'pet-${pet.id}',
                child: pet.photoUrl != null
                    ? Image.network(pet.photoUrl!, fit: BoxFit.cover)
                    : Container(
                        color: scheme.primary.withValues(alpha: 0.08),
                        child: Icon(
                          Icons.pets,
                          size: 40,
                          color: scheme.primary,
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
