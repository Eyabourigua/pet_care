import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/errors/error_mapper.dart';
import '../models/care_event.dart';
import '../models/pet.dart';
import 'pet_repository.dart';

/// Implémentation Firestore. Toutes les données sont rangées sous
/// users/{uid}/… : les règles de sécurité n'autorisent que le propriétaire.
class FirestorePetRepository implements PetRepository {
  final FirebaseFirestore _db;
  final String _uid;

  /// Hors ligne, Firestore enregistre l'écriture dans son cache local
  /// immédiatement, mais la Future ne se termine qu'à la confirmation du
  /// serveur. Au-delà de ce délai, on considère l'écriture comme acceptée :
  /// elle sera synchronisée automatiquement au retour du réseau.
  static const _offlineTolerance = Duration(seconds: 2);

  FirestorePetRepository({required String uid, FirebaseFirestore? firestore})
    : _uid = uid,
      _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _pets =>
      _db.collection('users').doc(_uid).collection('pets');

  CollectionReference<Map<String, dynamic>> _events(String petId) =>
      _pets.doc(petId).collection('events');

  Future<void> _write(Future<void> operation) async {
    try {
      await operation.timeout(_offlineTolerance);
    } on TimeoutException {
      // Écriture en attente de synchronisation : rien à faire.
    } catch (e) {
      throw ErrorMapper.from(e);
    }
  }

  // ---------- Animaux ----------

  @override
  Stream<List<Pet>> watchPets() => _pets
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((q) => q.docs.map(Pet.fromFirestore).toList());

  @override
  Stream<Pet?> watchPet(String petId) => _pets
      .doc(petId)
      .snapshots()
      .map((d) => d.exists ? Pet.fromFirestore(d) : null);

  @override
  Future<String> addPet(Pet pet) async {
    final ref = _pets.doc(); // id généré localement : utilisable hors ligne
    await _write(
      ref.set({
        ...pet.toFirestore(),
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
    return ref.id;
  }

  @override
  Future<void> updatePet(Pet pet) => _write(
    _pets.doc(pet.id).update({
      ...pet.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> deletePet(String petId) async {
    try {
      // Supprime d'abord les soins (sous-collection), puis l'animal.
      final events = await _events(petId).get();
      final batch = _db.batch();
      for (final doc in events.docs) {
        batch.delete(doc.reference);
      }
      batch.delete(_pets.doc(petId));
      await _write(batch.commit());
    } catch (e) {
      throw ErrorMapper.from(e);
    }
  }

  // ---------- Soins ----------

  @override
  Stream<List<CareEvent>> watchEvents(String petId) => _events(petId)
      .orderBy('date')
      .snapshots()
      .map(
        (q) => q.docs.map((d) => CareEvent.fromFirestore(petId, d)).toList(),
      );

  @override
  Future<void> addEvent(CareEvent event) =>
      _write(_events(event.petId).add(event.toFirestore()));

  @override
  Future<void> updateEvent(CareEvent event) =>
      _write(_events(event.petId).doc(event.id).update(event.toFirestore()));

  @override
  Future<void> deleteEvent(CareEvent event) =>
      _write(_events(event.petId).doc(event.id).delete());
}
