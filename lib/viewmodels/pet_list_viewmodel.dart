import 'dart:async';

import '../core/errors/error_mapper.dart';
import '../models/pet.dart';
import '../repositories/pet_repository.dart';
import 'base_viewmodel.dart';

/// Liste des animaux de l'utilisateur, mise à jour en temps réel.
class PetListViewModel extends BaseViewModel {
  final PetRepository _repo;
  StreamSubscription<List<Pet>>? _sub;

  List<Pet> _pets = const [];
  bool _initialLoad = true;
  String? _streamError;
  String _query = '';

  PetListViewModel(this._repo) {
    _sub = _repo.watchPets().listen(
      (pets) {
        _pets = pets;
        _initialLoad = false;
        _streamError = null;
        safeNotify();
      },
      onError: (e) {
        _initialLoad = false;
        _streamError = ErrorMapper.from(e).message;
        safeNotify();
      },
    );
  }

  bool get isInitialLoading => _initialLoad;
  String? get streamError => _streamError;
  bool get hasPets => _pets.isNotEmpty;

  /// Animaux filtrés par la recherche (nom, race ou espèce).
  List<Pet> get pets {
    if (_query.isEmpty) return _pets;
    final q = _query.toLowerCase();
    return _pets
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.breed.toLowerCase().contains(q) ||
              p.species.label.toLowerCase().contains(q),
        )
        .toList();
  }

  void search(String query) {
    _query = query.trim();
    safeNotify();
  }

  Future<bool> deletePet(String petId) => runTask(() => _repo.deletePet(petId));

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
