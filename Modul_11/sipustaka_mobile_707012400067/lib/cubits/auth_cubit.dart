import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/api_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final ApiService api;
  AuthCubit(this.api) : super(const AuthState());
  Future<void> checkLogin() async {
    emit(const AuthState(loading: true));
    try {
      await api.restoreToken();
      if (api.token == null) {
        emit(const AuthState());
        return;
      }
      emit(AuthState(user: await api.me()));
    } catch (e) {
      if (e is ApiException && e.statusCode == 401) await api.clearToken();
      emit(AuthState(isError: true, message: '$e'));
    }
  }

  Future<bool> register(String name, String email, String password) async {
    emit(AuthState(user: state.user, loading: true));
    try {
      await api.register(name, email, password);
      emit(const AuthState(message: 'Registrasi berhasil, silakan login'));
      return true;
    } catch (e) {
      emit(AuthState(user: state.user, isError: true, message: '$e'));
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    emit(AuthState(user: state.user, loading: true));
    try {
      final user = await api.login(email, password);
      emit(
        AuthState(user: user, message: 'Login berhasil. Halo, ${user.name}!'),
      );
      return true;
    } catch (e) {
      emit(AuthState(user: state.user, isError: true, message: '$e'));
      return false;
    }
  }

  Future<void> logout() async {
    final user = state.user;
    emit(AuthState(user: user, loading: true));
    try {
      await api.logout();
      emit(const AuthState(message: 'Logout berhasil'));
    } catch (e) {
      emit(AuthState(user: user, isError: true, message: '$e'));
    }
  }
}
