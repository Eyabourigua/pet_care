import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/services/connectivity_service.dart';
import 'repositories/auth_repository.dart';
import 'repositories/firebase_auth_repository.dart';
import 'repositories/firestore_user_repository.dart';
import 'repositories/user_repository.dart';
import 'services/cloudinary_image_service.dart';
import 'services/image_storage_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/connectivity_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  // La configuration est lue depuis android/app/google-services.json.
  await Firebase.initializeApp();

  // Injection des dépendances : les couches supérieures ne connaissent
  // que les interfaces (AuthRepository, UserRepository, ImageStorageService).
  final UserRepository userRepository = FirestoreUserRepository();
  final AuthRepository authRepository = FirebaseAuthRepository(
    userRepository: userRepository,
  );
  final ImageStorageService imageStorage = CloudinaryImageService();

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: authRepository),
        Provider<UserRepository>.value(value: userRepository),
        Provider<ImageStorageService>.value(value: imageStorage),
        ChangeNotifierProvider(create: (_) => AuthViewModel(authRepository)),
        ChangeNotifierProvider(
          create: (_) => ConnectivityViewModel(ConnectivityService()),
        ),
      ],
      child: const App(),
    ),
  );
}
