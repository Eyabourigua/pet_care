import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../models/pet.dart';
import '../../viewmodels/connectivity_viewmodel.dart';
import '../../viewmodels/pet_form_viewmodel.dart';
import '../widgets/app_text_field.dart';
import '../widgets/feedback.dart';
import '../widgets/loading_button.dart';

/// Ajouter ou modifier un animal. Reçoit un [Pet] en argument pour l'édition.
class PetFormScreen extends StatefulWidget {
  static const route = '/pets/form';
  const PetFormScreen({super.key});

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _breed = TextEditingController();
  final _weight = TextEditingController();
  final _notes = TextEditingController();
  Species _species = Species.dog;
  DateTime? _birthDate;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final pet = context.read<PetFormViewModel>().initial;
    if (pet != null) {
      _name.text = pet.name;
      _breed.text = pet.breed;
      _weight.text = pet.weightKg?.toString() ?? '';
      _notes.text = pet.notes;
      _species = pet.species;
      _birthDate = pet.birthDate;
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _breed, _weight, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  static String? _validateWeight(String? value) {
    final v = value?.trim().replaceAll(',', '.') ?? '';
    if (v.isEmpty) return null; // facultatif
    final w = double.tryParse(v);
    if (w == null) return 'Le poids doit être un nombre (ex. 4,5).';
    if (w <= 0 || w > 200) {
      return 'Le poids doit être compris entre 0 et 200 kg.';
    }
    return null;
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Galerie'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Appareil photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1080,
      imageQuality: 80,
    );
    if (picked == null || !mounted) return;
    context.read<PetFormViewModel>().setPhoto(File(picked.path));
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 1, now.month, now.day),
      firstDate: DateTime(now.year - 40),
      lastDate: now,
      helpText: 'Date de naissance',
    );
    if (date != null) setState(() => _birthDate = date);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final vm = context.read<PetFormViewModel>();
    final weightText = _weight.text.trim().replaceAll(',', '.');
    final pet = Pet(
      name: _name.text.trim(),
      species: _species,
      breed: _breed.text.trim(),
      birthDate: _birthDate,
      weightKg: weightText.isEmpty ? null : double.parse(weightText),
      notes: _notes.text.trim(),
    );
    final ok = await vm.save(
      pet,
      isOnline: context.read<ConnectivityViewModel>().isOnline,
    );
    if (!mounted) return;
    if (ok) {
      showMessage(
        context,
        vm.isEditing
            ? '${pet.name} a été modifié.'
            : '${pet.name} a été ajouté 🎉',
      );
      Navigator.pop(context);
    } else {
      showMessage(context, vm.errorMessage!, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PetFormViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final existingUrl = vm.initial?.photoUrl;

    ImageProvider? image;
    if (vm.newPhoto != null) {
      image = FileImage(vm.newPhoto!);
    } else if (existingUrl != null) {
      image = NetworkImage(existingUrl);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          vm.isEditing ? 'Modifier ${vm.initial!.name}' : 'Nouvel animal',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                GestureDetector(
                  onTap: vm.isLoading ? null : _pickPhoto,
                  child: CircleAvatar(
                    radius: 56,
                    backgroundColor: scheme.secondaryContainer,
                    foregroundImage: image,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _species.emoji,
                          style: const TextStyle(fontSize: 36),
                        ),
                        const Text('Photo', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: vm.isLoading ? null : _pickPhoto,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(
                    image == null ? 'Ajouter une photo' : 'Changer la photo',
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _name,
                  label: 'Nom *',
                  icon: Icons.pets,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      Validators.requiredField(v, field: 'Le nom'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Species>(
                  initialValue: _species,
                  decoration: const InputDecoration(
                    labelText: 'Espèce *',
                    prefixIcon: Icon(Icons.category_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final s in Species.values)
                      DropdownMenuItem(
                        value: s,
                        child: Text('${s.emoji}  ${s.label}'),
                      ),
                  ],
                  onChanged: (s) => setState(() => _species = s!),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _breed,
                  label: 'Race',
                  icon: Icons.info_outline,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _pickBirthDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Naissance',
                            prefixIcon: Icon(Icons.cake_outlined),
                            border: OutlineInputBorder(),
                          ),
                          child: Text(
                            _birthDate == null
                                ? 'Choisir'
                                : DateFormat('dd/MM/yyyy').format(_birthDate!),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _weight,
                        label: 'Poids (kg)',
                        icon: Icons.monitor_weight_outlined,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: _validateWeight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _notes,
                  label: 'Notes (allergies, caractère…)',
                  icon: Icons.notes,
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                LoadingButton(
                  label: vm.isEditing ? 'Enregistrer' : 'Ajouter',
                  icon: Icons.save_outlined,
                  isLoading: vm.isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}