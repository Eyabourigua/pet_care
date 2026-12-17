import 'dart:async';

import '../core/errors/error_mapper.dart';
import '../models/care_event.dart';
import '../models/pet.dart';
import '../repositories/pet_repository.dart';
import 'base_viewmodel.dart';

/// Fiche d'un animal : infos + soins, synchronisés en temps réel.
class PetDetailViewModel extends BaseViewModel {
  final PetRepository _repo;
  final String petId;
  final List<StreamSubscription<dynamic>> _subs = [];

  Pet? _pet;
  List<CareEvent> _events = const [];
  bool _petLoaded = false;
  bool _deleted = false;
  String? _streamError;
  CareType? _filter;

  PetDetailViewModel(this._repo, this.petId) {
    _subs.add(
      _repo.watchPet(petId).listen((pet) {
        _deleted = _petLoaded && pet == null;
        _pet = pet;
        _petLoaded = true;
        safeNotify();
      }, onError: _onError),
    );
    _subs.add(
      _repo.watchEvents(petId).listen((events) {
        _events = events;
        safeNotify();
      }, onError: _onError),
    );
  }

  void _onError(dynamic e) {
    _petLoaded = true;
    _streamError = ErrorMapper.from(e).message;
    safeNotify();
  }

  Pet? get pet => _pet;
  bool get isPetLoading => !_petLoaded;
  bool get wasDeleted => _deleted;
  String? get streamError => _streamError;
  CareType? get filter => _filter;

  void setFilter(CareType? type) {
    _filter = type;
    safeNotify();
  }

  Iterable<CareEvent> get _filtered =>
      _filter == null ? _events : _events.where((e) => e.type == _filter);

  /// Soins en retard (non faits, date passée), du plus ancien au plus récent.
  List<CareEvent> get overdue => _filtered.where((e) => e.isOverdue).toList();

  /// Soins à venir, du plus proche au plus lointain.
  List<CareEvent> get upcoming => _filtered.where((e) => e.isUpcoming).toList();

  /// Historique (soins faits), du plus récent au plus ancien.
  List<CareEvent> get history =>
      _filtered.where((e) => e.done).toList().reversed.toList();

  CareEvent? get nextVaccine {
    for (final e in _events) {
      if (e.type == CareType.vaccine && e.isUpcoming) return e;
    }
    return null;
  }

  int get totalEvents => _events.length;

  Future<bool> toggleDone(CareEvent e) =>
      runTask(() => _repo.updateEvent(e.copyWith(done: !e.done)));

  Future<bool> deleteEvent(CareEvent e) => runTask(() => _repo.deleteEvent(e));

  Future<bool> deletePet() => runTask(() => _repo.deletePet(petId));

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
