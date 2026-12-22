import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../repositories/auth_repository.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    authService: ref.watch(authServiceProvider),
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

/// FirebaseAuth oturum durumunu canlı dinler.
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

/// Oturum açmış kullanıcının `users/{uid}` profil dokümanını dinler.
final currentUserProfileProvider = StreamProvider<UserModel?>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) {
    return Stream<UserModel?>.value(null);
  }
  return ref.watch(authRepositoryProvider).watchUserProfile(authUser.uid);
});

/// Kullanıcının aktif `household_members` kayıtlarını dinler.
final userMembershipsProvider =
    StreamProvider<List<HouseholdMemberModel>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) {
    return Stream<List<HouseholdMemberModel>>.value(
      const <HouseholdMemberModel>[],
    );
  }
  return ref.watch(authRepositoryProvider).watchUserMemberships(authUser.uid);
});

/// Aktif seçili çalışma alanı ID'si.
final activeHouseholdIdProvider = Provider<String?>((ref) {
  final profile = ref.watch(currentUserProfileProvider).value;
  final memberships =
      ref.watch(userMembershipsProvider).value ?? const <HouseholdMemberModel>[];

  if (profile?.activeHouseholdId != null &&
      memberships.any((m) => m.householdId == profile!.activeHouseholdId)) {
    return profile!.activeHouseholdId;
  }

  if (memberships.isNotEmpty) {
    return memberships.first.householdId;
  }

  return profile?.activeHouseholdId;
});

/// Aktif çalışma alanındaki kullanıcının rolü (`owner`, `member`, `viewer`).
final activeMembershipRoleProvider = Provider<HouseholdRole?>((ref) {
  final activeHouseholdId = ref.watch(activeHouseholdIdProvider);
  final memberships =
      ref.watch(userMembershipsProvider).value ?? const <HouseholdMemberModel>[];

  if (activeHouseholdId == null) return null;

  for (final member in memberships) {
    if (member.householdId == activeHouseholdId) {
      return member.role;
    }
  }
  return null;
});

/// Giriş, kayıt, şifre sıfırlama ve çıkış aksiyonlarını yöneten controller.
class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading<void>();
    state = await AsyncValue.guard(() {
      return ref.read(authRepositoryProvider).signIn(
            email: email,
            password: password,
          );
    });
    return !state.hasError;
  }

  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AsyncLoading<void>();
    state = await AsyncValue.guard(() {
      return ref.read(authRepositoryProvider).register(
            email: email,
            password: password,
            displayName: displayName,
          );
    });
    return !state.hasError;
  }

  Future<bool> sendPasswordResetEmail({required String email}) async {
    state = const AsyncLoading<void>();
    state = await AsyncValue.guard(() {
      return ref.read(authRepositoryProvider).sendPasswordResetEmail(
            email: email,
          );
    });
    return !state.hasError;
  }

  Future<bool> completeMissingSetup() async {
    state = const AsyncLoading<void>();
    state = await AsyncValue.guard(() {
      return ref.read(authRepositoryProvider).ensureUserSetupCompleted();
    });
    return !state.hasError;
  }

  Future<void> signOut() async {
    state = const AsyncLoading<void>();
    state = await AsyncValue.guard(() {
      return ref.read(authRepositoryProvider).signOut();
    });
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);
