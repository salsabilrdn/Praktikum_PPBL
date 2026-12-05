import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/api_service.dart';
import 'loan_state.dart';
import '../models/loan.dart';

class LoanCubit extends Cubit<LoanState> {
  final ApiService api;
  int? _owner;
  int _generation = 0;
  LoanCubit(this.api) : super(const LoanState());
  void clear() {
    _owner = null;
    _generation++;
    emit(const LoanState());
  }

  Future<void> loadLoans() async {
    final generation = ++_generation;
    final user = await api.db.getSessionUser();
    if (generation != _generation) return;
    if (user == null) {
      clear();
      return;
    }
    _owner = user.id;
    final cached = await api.db.getLoans(user.id);
    final stamp = await api.db.getSetting('loans_sync_${user.id}');
    if (generation != _generation) return;
    emit(
      LoanState(
        loans: cached,
        lastSync: DateTime.tryParse(stamp ?? ''),
        loading: cached.isEmpty,
      ),
    );
    try {
      final loans = await api.loans();
      if (generation != _generation || _owner != user.id) return;
      await api.db.replaceLoans(user.id, loans);
      if (generation != _generation) return;
      emit(
        LoanState(
          loans: loans.where((l) => l.userId == user.id).toList(),
          lastSync: DateTime.now(),
        ),
      );
    } catch (e) {
      if (generation == _generation) _error(e);
    }
  }

  Future<void> loadLoan(int id) async {
    final user = await api.db.getSessionUser();
    if (user == null) {
      clear();
      return;
    }
    final cached = (await api.db.getLoans(
      user.id,
    )).where((l) => l.id == id).firstOrNull;
    emit(state.copyWith(selected: cached));
    try {
      emit(state.copyWith(selected: await api.loan(id), isOffline: false));
    } catch (e) {
      _error(e);
    }
  }

  Future<bool> create(Map<String, dynamic> fields) =>
      _mutate(() => api.createLoan(fields), 'Buku berhasil dipinjam');
  Future<bool> update(int id, Map<String, dynamic> fields) => _mutate(
    () => api.updateLoan(id, fields),
    'Peminjaman berhasil diperbarui',
  );
  Future<bool> delete(int id) =>
      _mutate(() => api.deleteLoan(id), 'Peminjaman berhasil dihapus');
  Future<bool> _mutate(
    Future<dynamic> Function() action,
    String message,
  ) async {
    final userId = (await api.db.getSessionUser())?.id;
    emit(state.copyWith(loading: true));
    try {
      final saved = await action();
      if ((await api.db.getSessionUser())?.id != userId) return true;
      await loadLoans();
      if (_owner != userId) return true;
      emit(
        state.copyWith(
          selected: saved is Loan ? saved : null,
          message: message,
        ),
      );
      return true;
    } catch (e) {
      if ((await api.db.getSessionUser())?.id == userId) _error(e);
      return false;
    }
  }

  void _error(Object e) => emit(
    state.copyWith(
      isError: true,
      isOffline: e is ApiException && e.statusCode == 0,
      message: '$e',
    ),
  );
}
