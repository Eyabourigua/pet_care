import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/pet.dart';
import '../../viewmodels/pet_list_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../pets/pet_detail_screen.dart';
import '../pets/pet_form_screen.dart';
import '../profile/profile_screen.dart';
import '../widgets/pet_avatar.dart';
import '../widgets/state_views.dart';

/// Accueil : la liste de mes animaux, en temps réel.
class HomeScreen extends StatelessWidget {
  static const route = '/home';
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<ProfileViewModel>().user;
    final vm = context.watch<PetListViewModel>();
    final firstName = (user?.displayName ?? '').split(' ').first;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          firstName.isEmpty ? 'Mes animaux' : 'Bonjour $firstName 👋',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.pushNamed(context, ProfileScreen.route),
              child: CircleAvatar(
                radius: 18,
                foregroundImage: user?.photoUrl != null
                    ? NetworkImage(user!.photoUrl!)
                    : null,
                child: Text(user?.initials ?? ''),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, PetFormScreen.route),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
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
              emoji: '🐾',
              title: 'Aucun compagnon pour le moment',
              message:
                  'Ajoutez votre premier animal pour suivre ses vaccins, repas '
                  'et rendez-vous chez le vétérinaire.',
              action: FilledButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, PetFormScreen.route),
                icon: const Icon(Icons.add),
                label: const Text('Ajouter un animal'),
              ),
            );
          }
          final pets = vm.pets;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SearchBar(
                  hintText: 'Rechercher (nom, race, espèce)',
                  leading: const Icon(Icons.search),
                  onChanged: vm.search,
                  elevation: const WidgetStatePropertyAll(0),
                ),
              ),
              Expanded(
                child: pets.isEmpty
                    ? const EmptyState(
                        emoji: '🔍',
                        title: 'Aucun résultat',
                        message: 'Essayez un autre nom.',
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.85,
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
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Hero(
                tag: 'pet-${pet.id}',
                child: PetAvatar(pet: pet, radius: 44),
              ),
              const SizedBox(height: 12),
              Text(
                pet.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}