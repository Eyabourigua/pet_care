import 'package:cloud_firestore/cloud_firestore.dart';

/// Espèces proposées, avec libellé français et emoji pour l'affichage.
enum Species {
  dog('Chien', '🐶'),
  cat('Chat', '🐱'),
  rabbit('Lapin', '🐰'),
  bird('Oiseau', '🐦'),
  fish('Poisson', '🐠'),
  rodent('Rongeur', '🐹'),
  reptile('Reptile', '🦎'),
  other('Autre', '🐾');

  final String label;
  final String emoji;
  const Species(this.label, this.emoji);

  static Species fromName(String? name) =>
      Species.values.firstWhere((s) => s.name == name, orElse: () => other);
}

/// Un animal de compagnie : users/{uid}/pets/{petId}.
class Pet {
  final String id;
  final String name;
  final Species species;
  final String breed;
  final DateTime? birthDate;
  final double? weightKg;
  final String? photoUrl;
  final String notes;
  final DateTime? createdAt;

  const Pet({
    this.id = '',
    required this.name,
    required this.species,
    this.breed = '',
    this.birthDate,
    this.weightKg,
    this.photoUrl,
    this.notes = '',
    this.createdAt,
  });

  /// Âge lisible : « 3 ans », « 5 mois », « 2 semaines ».
  String? get ageLabel {
    final birth = birthDate;
    if (birth == null) return null;
    final now = DateTime.now();
    var months = (now.year - birth.year) * 12 + now.month - birth.month;
    if (now.day < birth.day) months--;
    if (months >= 12) {
      final years = months ~/ 12;
      return '$years an${years > 1 ? 's' : ''}';
    }
    if (months >= 1) return '$months mois';
    final weeks = now.difference(birth).inDays ~/ 7;
    return weeks <= 1 ? 'Nouveau-né' : '$weeks semaines';
  }

  Pet copyWith({String? id, String? photoUrl}) => Pet(
        id: id ?? this.id,
        name: name,
        species: species,
        breed: breed,
        birthDate: birthDate,
        weightKg: weightKg,
        photoUrl: photoUrl ?? this.photoUrl,
        notes: notes,
        createdAt: createdAt,
      );

  factory Pet.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Pet(
      id: doc.id,
      name: d['name'] as String? ?? '',
      species: Species.fromName(d['species'] as String?),
      breed: d['breed'] as String? ?? '',
      birthDate: (d['birthDate'] as Timestamp?)?.toDate(),
      weightKg: (d['weightKg'] as num?)?.toDouble(),
      photoUrl: d['photoUrl'] as String?,
      notes: d['notes'] as String? ?? '',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'species': species.name,
        'breed': breed,
        'birthDate': birthDate == null ? null : Timestamp.fromDate(birthDate!),
        'weightKg': weightKg,
        'photoUrl': photoUrl,
        'notes': notes,
      };
}