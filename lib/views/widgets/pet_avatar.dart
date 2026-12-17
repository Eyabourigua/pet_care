import 'package:material_ui/material_ui.dart';

import '../../models/pet.dart';

/// Photo de l'animal, ou son emoji d'espèce si aucune photo.
class PetAvatar extends StatelessWidget {
  final Pet pet;
  final double radius;
  const PetAvatar({super.key, required this.pet, this.radius = 28});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
      foregroundImage:
          pet.photoUrl != null ? NetworkImage(pet.photoUrl!) : null,
      child: Text(pet.species.emoji, style: TextStyle(fontSize: radius * 0.9)),
    );
  }
}