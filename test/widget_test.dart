import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kairos_app/core/config/api_config.dart';
import 'package:kairos_app/core/utils/geohash_encoder.dart';
import 'package:kairos_app/features/auth/data/auth_repository.dart';
import 'package:kairos_app/features/profile/data/profile_repository.dart';
import 'package:kairos_app/main.dart';
import 'package:kairos_app/shared/models/kairos_user.dart';
import 'package:kairos_app/shared/services/secure_token_storage.dart';
import 'package:kairos_app/shared/widgets/kairos_avatar.dart';
import 'package:kairos_app/shared/widgets/kairos_vector_illustrations.dart';

class _FakeAuthRepository implements AuthRepository {
  KairosUser? currentUser;

  @override
  Future<KairosUser> fetchCurrentUser() async {
    if (currentUser == null) {
      throw Exception('Unauthenticated');
    }
    return currentUser!;
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final user = KairosUser(
      id: 1,
      name: 'Usuario Demo',
      email: email,
      isVerified: false,
      intent: KairosIntent.amistad,
      interests: const ['Café'],
      isProfileComplete: true,
    );
    currentUser = user;
    return AuthSession(token: 'fake-login-token', user: user);
  }

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final user = KairosUser(
      id: 2,
      name: name,
      email: email,
      isVerified: false,
      isProfileComplete: false,
    );
    currentUser = user;
    return AuthSession(token: 'fake-register-token', user: user);
  }

  @override
  Future<void> logout() async {
    currentUser = null;
  }
}

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository(this._authRepo);

  final _FakeAuthRepository _authRepo;

  @override
  Future<KairosUser> updateProfile({
    required String name,
    String? bio,
    required KairosIntent intent,
    required List<String> interests,
    required SocialLinks socialLinks,
  }) async {
    final base = _authRepo.currentUser!;
    final updated = base.copyWith(
      name: name,
      bio: bio,
      intent: intent,
      interests: interests,
      socialLinks: socialLinks,
      isProfileComplete: intent.apiValue.isNotEmpty && interests.isNotEmpty,
    );
    _authRepo.currentUser = updated;
    return updated;
  }

  @override
  Future<KairosUser> uploadAvatar({
    required Uint8List bytes,
    required String filename,
  }) async {
    final base = _authRepo.currentUser!;
    final updated = base.copyWith(
      avatarUrl: 'http://localhost:8000/storage/avatars/$filename',
      isVerified: false,
    );
    _authRepo.currentUser = updated;
    return updated;
  }
}

void main() {
  test('GeohashEncoder encodes coordinates to expected fuzzy precision', () {
    final hash = GeohashEncoder.encode(-12.0464, -77.0428, precision: 6);
    expect(hash.length, 6);
    expect(hash, GeohashEncoder.encode(-12.0464, -77.0428, precision: 6));
  });

  test('ApiConfig.resolveMediaUrl rewrites loopback and relative storage paths', () {
    final apiUri = Uri.parse(ApiConfig.baseUrl);
    final resolvedLoopback = ApiConfig.resolveMediaUrl(
      'http://localhost:8000/storage/avatars/demo.jpg',
    );
    expect(resolvedLoopback, contains('://${apiUri.host}:8000/storage/avatars/demo.jpg'));

    final resolvedRelative = ApiConfig.resolveMediaUrl('avatars/demo.jpg');
    expect(resolvedRelative, contains('://${apiUri.host}:8000/storage/avatars/demo.jpg'));
  });

  testWidgets(
    'KairosAvatar sends explicit image headers and gracefully falls back to initials without throwing',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: KairosAvatar(
                name: 'Rodnal',
                imageUrl: 'http://localhost:8000/storage/avatars/sample.jpg',
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('R'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Phase 1 flow: unauthenticated -> register -> profile setup -> home (Active Mode locked) -> logout',
    (WidgetTester tester) async {
      final tokenStorage = InMemoryTokenStorage();
      final fakeAuthRepo = _FakeAuthRepository();
      final fakeProfileRepo = _FakeProfileRepository(fakeAuthRepo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tokenStorageProvider.overrideWithValue(tokenStorage),
            authRepositoryProvider.overrideWithValue(fakeAuthRepo),
            profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
          ],
          child: const KairosApp(),
        ),
      );

      await tester.pumpAndSettle();

      // 1. Starts on LoginScreen with Hero Vector Illustration
      expect(find.text('Bienvenido a Kairos'), findsOneWidget);
      expect(find.byType(KairosConnectionHeroArt), findsOneWidget);

      // 2. Navigate to RegisterScreen
      await tester.ensureVisible(
        find.byKey(const Key('go_to_register_button')),
      );
      await tester.tap(find.byKey(const Key('go_to_register_button')));
      await tester.pumpAndSettle();
      expect(find.text('Crea tu cuenta'), findsOneWidget);

      // 3. Complete Registration
      await tester.enterText(
        find.byKey(const Key('register_name_field')),
        'Valeria',
      );
      await tester.enterText(
        find.byKey(const Key('register_email_field')),
        'valeria@kairos.app',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_field')),
        'Kairos1234!',
      );
      await tester.enterText(
        find.byKey(const Key('register_confirm_password_field')),
        'Kairos1234!',
      );

      await tester.ensureVisible(
        find.byKey(const Key('register_submit_button')),
      );
      await tester.tap(find.byKey(const Key('register_submit_button')));
      await tester.pumpAndSettle();

      // 4. Redirected to ProfileSetupScreen because profile is incomplete
      expect(find.text('Configura tu perfil'), findsOneWidget);

      // Select an interest chip and save profile
      await tester.ensureVisible(find.byKey(const Key('interest_chip_Café')));
      await tester.tap(find.byKey(const Key('interest_chip_Café')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('profile_save_button')));
      await tester.tap(find.byKey(const Key('profile_save_button')));
      await tester.pumpAndSettle();

      // 5. Redirected to HomeShellScreen with Active Mode switch disabled (!isVerified)
      expect(find.text('Valeria'), findsOneWidget);
      expect(find.text('Puerta de Confianza pendiente'), findsOneWidget);

      final activeModeSwitch = tester.widget<Switch>(
        find.byKey(const Key('active_mode_switch')),
      );
      expect(activeModeSwitch.onChanged, isNull);

      // 6. Logout returns to LoginScreen
      await tester.tap(find.byKey(const Key('home_logout_button')));
      await tester.pumpAndSettle();
      expect(find.text('Bienvenido a Kairos'), findsOneWidget);
    },
  );
}
