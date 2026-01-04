import 'package:flutter_riverpod/legacy.dart';
import '../providers/dio_provider.dart';
import '../network/dio_client.dart';

class AuthState {
  final bool isLoggedIn;
  final String? username;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.isLoggedIn = false,
    this.username,
    this.isLoading = false,
    this.errorMessage,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    String? username,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      username: username ?? this.username,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final DioClient dioClient;
  AuthNotifier(this.dioClient) : super(const AuthState());

  Future<void> login(String username, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      // TODO: Replace with real API call using dioClient
      await Future.delayed(const Duration(milliseconds: 800));
      state = state.copyWith(
        isLoggedIn: true,
        username: username,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Đăng nhập thất bại. Vui lòng thử lại.',
      );
    }
  }

  void logout() {
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return AuthNotifier(dioClient);
});
