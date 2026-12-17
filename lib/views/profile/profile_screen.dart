import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/connectivity_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../widgets/app_text_field.dart';
import '../widgets/feedback.dart';
import '../widgets/loading_button.dart';

class ProfileScreen extends StatefulWidget {
  static const route = '/profile';
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _nameInitialized = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (!context.read<ConnectivityViewModel>().isOnline) {
      showMessage(
        context,
        "Pas de connexion : impossible d'envoyer une photo.",
        error: true,
      );
      return;
    }
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (picked == null || !mounted) return;
    final vm = context.read<ProfileViewModel>();
    final ok = await vm.updatePhoto(File(picked.path));
    if (!mounted) return;
    showMessage(
      context,
      ok ? 'Photo mise à jour.' : vm.errorMessage!,
      error: !ok,
    );
  }

  void _choosePhotoSource() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choisir dans la galerie'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Prendre une photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveName() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final vm = context.read<ProfileViewModel>();
    final ok = await vm.updateName(_name.text);
    if (!mounted) return;
    showMessage(context, ok ? 'Nom mis à jour.' : vm.errorMessage!, error: !ok);
  }

  Future<void> _logout() async {
    final yes = await confirm(
      context,
      title: 'Déconnexion',
      message: 'Voulez-vous vraiment vous déconnecter ?',
      confirmLabel: 'Se déconnecter',
    );
    if (!yes || !mounted) return;
    Navigator.popUntil(context, (r) => r.isFirst);
    await context.read<AuthViewModel>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final user = vm.user;
    if (user != null && !_nameInitialized) {
      _name.text = user.displayName;
      _nameInitialized = true;
    }
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        CircleAvatar(
                          radius: 56,
                          backgroundColor: scheme.primaryContainer,
                          foregroundImage: user.photoUrl != null
                              ? NetworkImage(user.photoUrl!)
                              : null,
                          child: Text(
                            user.initials,
                            style: const TextStyle(fontSize: 32),
                          ),
                        ),
                        if (vm.isLoading)
                          const SizedBox(
                            width: 120,
                            height: 120,
                            child: CircularProgressIndicator(),
                          ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: IconButton.filled(
                            tooltip: 'Changer la photo',
                            onPressed: vm.isLoading ? null : _choosePhotoSource,
                            icon: const Icon(Icons.camera_alt),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.email,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 32),
                    AppTextField(
                      controller: _name,
                      label: 'Nom affiché',
                      icon: Icons.badge_outlined,
                      validator: Validators.displayName,
                      onSubmitted: (_) => _saveName(),
                    ),
                    const SizedBox(height: 16),
                    LoadingButton(
                      label: 'Enregistrer',
                      icon: Icons.save_outlined,
                      isLoading: vm.isLoading,
                      onPressed: _saveName,
                    ),
                    const SizedBox(height: 32),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: scheme.error,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: _logout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Se déconnecter'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
