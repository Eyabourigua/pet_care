import '../models/care_event.dart';
import '../models/pet.dart';

/// Contrat CRUD des animaux et de leurs soins pour l'utilisateur connecté.
abstract interface class PetRepository {
  // Animaux
  Stream<List<Pet>> watchPets();
  Stream<Pet?> watchPet(String petId);
  Future<String> addPet(Pet pet);
  Future<void> updatePet(Pet pet);
  Future<void> deletePet(String petId);

  // Soins
  Stream<List<CareEvent>> watchEvents(String petId);
  Future<void> addEvent(CareEvent event);
  Future<void> updateEvent(CareEvent event);
  Future<void> deleteEvent(CareEvent event);
}
