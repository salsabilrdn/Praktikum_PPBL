import '../models/user.dart';

class AuthState {
  final User? user;
  final bool loading, isError;
  final String? message;
  const AuthState({
    this.user,
    this.loading = false,
    this.isError = false,
    this.message,
  });
}
