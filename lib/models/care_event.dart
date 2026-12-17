import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

/// Types de soins suivis pour un animal.
enum CareType {
  vaccine('Vaccin', Icons.vaccines, Color(0xFF2563EB)),
  vet('Rendez-vous véto', Icons.local_hospital, Color(0xFFDC2626)),
  meal('Repas', Icons.restaurant, Color(0xFFEA580C)),
  medication('Médicament', Icons.medication, Color(0xFF7C3AED)),
  grooming('Toilettage', Icons.content_cut, Color(0xFF0D9488)),
  other('Autre', Icons.pets, Color(0xFF64748B));

  final String label;
  final IconData icon;
  final Color color;
  const CareType(this.label, this.icon, this.color);

  static CareType fromName(String? name) =>
      CareType.values.firstWhere((t) => t.name == name, orElse: () => other);
}

/// Un soin (vaccin, repas, rendez-vous…) :
/// users/{uid}/pets/{petId}/events/{eventId}.
class CareEvent {
  final String id;
  final String petId;
  final CareType type;
  final String title;
  final DateTime date;
  final String notes;
  final bool done;

  const CareEvent({
    this.id = '',
    required this.petId,
    required this.type,
    required this.title,
    required this.date,
    this.notes = '',
    this.done = false,
  });

  /// À venir = pas encore fait et date dans le futur (ou aujourd'hui).
  bool get isUpcoming {
    final today = DateUtils.dateOnly(DateTime.now());
    return !done && !date.isBefore(today);
  }

  /// En retard = pas fait et date passée.
  bool get isOverdue =>
      !done && date.isBefore(DateUtils.dateOnly(DateTime.now()));

  CareEvent copyWith({bool? done}) => CareEvent(
        id: id,
        petId: petId,
        type: type,
        title: title,
        date: date,
        notes: notes,
        done: done ?? this.done,
      );

  factory CareEvent.fromFirestore(
    String petId,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? const {};
    return CareEvent(
      id: doc.id,
      petId: petId,
      type: CareType.fromName(d['type'] as String?),
      title: d['title'] as String? ?? '',
      date: (d['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: d['notes'] as String? ?? '',
      done: d['done'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'type': type.name,
        'title': title,
        'date': Timestamp.fromDate(date),
        'notes': notes,
        'done': done,
      };
}