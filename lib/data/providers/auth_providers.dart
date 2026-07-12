import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/data/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  throw UnimplementedError('Must be overridden in main()');
});

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<AuthSession?>>((ref) {
      final repo = ref.watch(authRepositoryProvider);
      return AuthNotifier(repo);
    });

final authStageProvider = Provider<String>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(authRepositoryProvider).currentAuthStage;
});

class AuthNotifier extends StateNotifier<AsyncValue<AuthSession?>> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AsyncValue.loading()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    try {
      state = AsyncValue.data(_repository.restoreSession());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> login(String phone, String code) async {
    return loginWithPhoneCode(phone, code);
  }

  Future<String?> sendPhoneCode(String phone) async {
    try {
      return await _repository.sendPhoneCode(phone);
    } catch (_) {
      return null;
    }
  }

  Future<String?> sendRegistrationCode(String phone) async {
    try {
      return await _repository.sendRegistrationCode(phone);
    } catch (_) {
      return null;
    }
  }

  Future<bool> loginWithPhoneCode(String phone, String code) async {
    state = const AsyncValue.loading();
    try {
      final session = await _repository.loginWithPhoneCode(phone, code);
      state = AsyncValue.data(session);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> registerWithPhoneCode(String phone, String code) async {
    state = const AsyncValue.loading();
    try {
      final session = await _repository.registerWithPhoneCode(phone, code);
      state = AsyncValue.data(session);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }


  Future<bool> registerLocally({
    required String phone,
    required String username,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      final session = await _repository.registerLocally(
        phone: phone,
        username: username,
        password: password,
      );
      state = AsyncValue.data(session);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> loginWithPassword({
    required String login,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      final session = await _repository.loginWithPassword(
        login: login,
        password: password,
      );
      state = AsyncValue.data(session);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> completeProfileSetup({
    required String username,
    required String password,
    String? avatarPath,
  }) async {
    state = const AsyncValue.loading();
    try {
      final session = await _repository.completeProfileSetup(
        username: username,
        password: password,
        avatarPath: avatarPath,
      );
      state = AsyncValue.data(session);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<String?> sendPasswordResetCode(String phone) async {
    try {
      return await _repository.sendPasswordResetCode(phone);
    } catch (_) {
      return null;
    }
  }

  Future<bool> resetPassword({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    state = const AsyncValue.loading();
    try {
      final session = await _repository.resetPassword(
        phone: phone,
        code: code,
        newPassword: newPassword,
      );
      state = AsyncValue.data(session);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
