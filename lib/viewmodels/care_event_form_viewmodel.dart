import '../models/care_event.dart';
import '../repositories/pet_repository.dart';
import 'base_viewmodel.dart';

/// Ajout ou modification d'un soin.
class CareEventFormViewModel extends BaseViewModel {
  final PetRepository _repo;
  final CareEvent? initial;

  CareEventFormViewModel(this._repo, {this.initial});

  bool get isEditing => initial != null;

  Future<bool> save(CareEvent event) => runTask(() async {
        if (isEditing) {
          await _repo.updateEvent(CareEvent(
            id: initial!.id,
            petId: event.petId,
            type: event.type,
            title: event.title,
            date: event.date,
            notes: event.notes,
            done: event.done,
          ));
        } else {
          await _repo.addEvent(event);
        }
      });
}