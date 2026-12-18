import 'dart:ui' show PointerDeviceKind;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'models/pet.dart';
import 'repositories/auth_repository.dart';
import 'repositories/firestore_pet_repository.dart';
import 'repositories/pet_repository.dart';
import 'repositories/user_repository.dart';
import 'services/image_storage_service.dart';
import 'viewmodels/care_event_form_viewmodel.dart';
import 'viewmodels/pet_detail_viewmodel.dart';
import 'viewmodels/pet_form_viewmodel.dart';
import 'viewmodels/pet_list_viewmodel.dart';
import 'viewmodels/profile_viewmodel.dart';
import 'views/auth/forgot_password_screen.dart';
import 'views/auth/login_screen.dart';
import 'views/auth/register_screen.dart';
import 'views/auth/verify_email_screen.dart';
import 'views/care/care_event_form_screen.dart';
import 'views/home/home_screen.dart';
import 'views/pets/pet_detail_screen.dart';
import 'views/pets/pet_form_screen.dart';
import 'views/profile/profile_screen.dart';
import 'views/widgets/offline_banner.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pet Care',
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Autorise le glissement à la souris (émulateur, PC) dans les listes.
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
        },
      ),
      builder: (context, child) => OfflineBanner(child: child!),
      home: const AuthGate(),
      routes: {
        RegisterScreen.route: (_) => const RegisterScreen(),
        ForgotPasswordScreen.route: (_) => const ForgotPasswordScreen(),
      },
    );
  }
}

/// Choisit l'écran selon l'état de la session :
/// déconnecté → connexion ; email non vérifié → vérification ; sinon → accueil.
/// Firebase Auth conserve la session : au redémarrage, l'utilisateur
/// arrive directement sur l'accueil.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  static bool _needsVerification(User user) {
    final isPasswordAccount = user.providerData.any(
      (p) => p.providerId == 'password',
    );
    return isPasswordAccount && !user.emailVerified;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: context.read<AuthRepository>().authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snap.data;
        if (user == null) return const LoginScreen();
        if (_needsVerification(user)) return const VerifyEmailScreen();
        return _SignedInScope(key: ValueKey(user.uid), user: user);
      },
    );
  }
}

/// Fournit les dépendances liées à l'utilisateur connecté (repository des
/// animaux, profil, liste) puis un Navigator interne pour la partie connectée.
class _SignedInScope extends StatelessWidget {
  final User user;
  const _SignedInScope({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<PetRepository>(
          create: (_) => FirestorePetRepository(uid: user.uid),
        ),
        ChangeNotifierProvider(
          create: (ctx) => ProfileViewModel(
            userRepository: ctx.read<UserRepository>(),
            imageStorage: ctx.read<ImageStorageService>(),
            authUser: user,
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => PetListViewModel(ctx.read<PetRepository>()),
        ),
      ],
      child: Navigator(
        onGenerateRoute: (settings) => MaterialPageRoute(
          settings: settings,
          builder: (ctx) => _buildRoute(ctx, settings),
        ),
      ),
    );
  }

  /// Chaque écran reçoit son propre ViewModel, détruit à la fermeture.
  Widget _buildRoute(BuildContext context, RouteSettings settings) {
    final pets = context.read<PetRepository>();
    switch (settings.name) {
      case ProfileScreen.route:
        return const ProfileScreen();
      case PetFormScreen.route:
        return ChangeNotifierProvider(
          create: (ctx) => PetFormViewModel(
            pets,
            ctx.read<ImageStorageService>(),
            initial: settings.arguments as Pet?,
          ),
          child: const PetFormScreen(),
        );
      case PetDetailScreen.route:
        return ChangeNotifierProvider(
          create: (_) =>
              PetDetailViewModel(pets, settings.arguments! as String),
          child: const PetDetailScreen(),
        );
      case CareEventFormScreen.route:
        final args = settings.arguments! as CareEventFormArgs;
        return ChangeNotifierProvider(
          create: (_) => CareEventFormViewModel(pets, initial: args.event),
          child: CareEventFormScreen(args: args),
        );
      default:
        return const HomeScreen();
    }
  }
}
