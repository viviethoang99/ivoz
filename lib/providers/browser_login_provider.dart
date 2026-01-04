import 'package:flutter_riverpod/legacy.dart';

class BrowserLoginState {
  final bool isLoading;
  final bool isLoggedIn;
  final String? cookie;
  final String? errorMessage;

  const BrowserLoginState({
    this.isLoading = false,
    this.isLoggedIn = false,
    this.cookie,
    this.errorMessage,
  });

  BrowserLoginState copyWith({
    bool? isLoading,
    bool? isLoggedIn,
    String? cookie,
    String? errorMessage,
  }) {
    return BrowserLoginState(
      isLoading: isLoading ?? this.isLoading,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      cookie: cookie ?? this.cookie,
      errorMessage: errorMessage,
    );
  }
}

class BrowserLoginNotifier extends StateNotifier<BrowserLoginState> {
  BrowserLoginNotifier() : super(const BrowserLoginState());

  void setLoading(bool value) {
    state = state.copyWith(isLoading: value);
  }

  void setError(String message) {
    state = state.copyWith(isLoading: false, errorMessage: message);
  }

  void setLoggedIn(String cookie) {
    state = state.copyWith(
      isLoading: false,
      isLoggedIn: true,
      cookie: cookie,
      errorMessage: null,
    );
  }

  void reset() {
    state = const BrowserLoginState();
  }
}

final browserLoginProvider =
    StateNotifierProvider<BrowserLoginNotifier, BrowserLoginState>((ref) {
      return BrowserLoginNotifier();
    });
