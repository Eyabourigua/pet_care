import 'package:material_ui/material_ui.dart';

import '../../models/pet.dart';

/// Photo de l'animal (carrée à coins arrondis), ou une icône si aucune photo.
class PetAvatar extends StatelessWidget {
  final Pet pet;
  final double size;
  final double radius;

  const PetAvatar({
    super.key,
    required this.pet,
    this.size = 56,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      color: scheme.primary.withValues(alpha: 0.08),
      alignment: Alignment.center,
      child: Icon(Icons.pets, size: size * 0.4, color: scheme.primary),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: pet.photoUrl == null
            ? placeholder
            : Image.network(
                pet.photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : placeholder,
              ),
      ),
    );
  }
}
