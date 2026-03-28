import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:islamic_app/data/models/user_model.dart';
import 'package:islamic_app/features/auth/screens/login_screen.dart';
import 'package:islamic_app/features/auth/screens/register_screen.dart';
import 'package:islamic_app/features/main/screens/main_screen.dart';
import 'package:islamic_app/features/quran/screens/surah_detail_screen.dart';
import 'package:islamic_app/features/splash/screens/splash_screen.dart';
import 'package:islamic_app/services/firebase_service.dart';


// ─── Auth state stream ───────────────────────────────────────────────────────

final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// ─── Current user model ──────────────────────────────────────────────────────

final currentUserProvider = FutureProvider.autoDispose<UserModel?>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return null;
  return FirebaseService().getUserData(user.uid);
});

// ─── Auth listenable (bridges Stream → Listenable for GoRouter) ──────────────
// GoRouter needs a Listenable, not a Stream.
// This class listens to Firebase auth changes and notifies GoRouter to re-run redirect().

class _AuthListenable extends ChangeNotifier {
  _AuthListenable() {
    FirebaseAuth.instance.authStateChanges().listen((_) => notifyListeners());
  }
}

// ─── Router provider ─────────────────────────────────────────────────────────
// Created ONCE. refreshListenable re-runs redirect() on auth change.
// Never re-creates the GoRouter — avoids infinite rebuild / navigation crash.

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _AuthListenable();
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final loc = state.matchedLocation;

      final isSplash = loc == '/splash';
      final isAuth = loc == '/login' || loc == '/register';

      // SplashScreen handles its own navigation after delay
      if (isSplash) return null;

      // Not logged in → push to login
      if (user == null && !isAuth) return '/login';

      // Already logged in → skip auth screens
      if (user != null && isAuth) return '/';

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (_, __) => const MainScreen(),
        routes: [
          GoRoute(
            path: 'surah/:id',
            builder: (_, state) => SurahDetailScreen(
              surahId: int.parse(state.pathParameters['id'] ?? '1'),
            ),
          ),
        ],
      ),
    ],
  );
});

// ─── Auth controller ─────────────────────────────────────────────────────────

class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController() : super(const AsyncValue.data(null));

  final _firebase = FirebaseService();
  final _googleSignIn = GoogleSignIn();

  Future<void> signInWithEmail(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _firebase.signInWithEmail(email, password),
    );
  }

  Future<void> registerWithEmail(
      String name, String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final cred = await _firebase.registerWithEmail(email, password);
      await _firebase.updateDisplayName(name);
      await _firebase.createUserDocument(UserModel(
        uid: cred.user!.uid,
        name: name,
        email: email,
        createdAt: DateTime.now(),
      ));
    });
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw Exception('Sign in cancelled');

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final cred =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = cred.user!;

      final existing = await _firebase.getUserData(user.uid);
      if (existing == null) {
        await _firebase.createUserDocument(UserModel(
          uid: user.uid,
          name: user.displayName ?? 'User',
          email: user.email ?? '',
          photoUrl: user.photoURL,
          createdAt: DateTime.now(),
        ));
      }
    });
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _googleSignIn.signOut();
      await _firebase.signOut();
    });
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>(
  (_) => AuthController(),
);
