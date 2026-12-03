import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/api_service.dart';
import 'loan_state.dart';

class LoanCubit extends Cubit<LoanState> {
  final ApiService api;
  LoanCubit(this.api) : super(const LoanState());
  void clear() => emit(const LoanState());
  Future<void> loadLoans() async {
    emit(LoanState(loans: state.loans, loading: true));
    try {
      emit(LoanState(loans: await api.loans()));
    } catch (e) {
      emit(LoanState(loans: state.loans, isError: true, message: '$e'));
    }
  }

  Future<void> loadLoan(int id) async {
    emit(LoanState(loans: state.loans, loading: true));
    try {
      emit(LoanState(loans: state.loans, selected: await api.loan(id)));
    } catch (e) {
      emit(LoanState(loans: state.loans, isError: true, message: '$e'));
    }
  }

  Future<bool> create(Map<String, dynamic> fields) async {
    emit(LoanState(loans: state.loans, loading: true));
    try {
      final saved = await api.createLoan(fields);
      emit(
        LoanState(
          loans: await api.loans(),
          selected: saved,
          message: 'Buku berhasil dipinjam',
        ),
      );
      return true;
    } catch (e) {
      emit(LoanState(loans: state.loans, isError: true, message: '$e'));
      return false;
    }
  }

  Future<bool> update(int id, Map<String, dynamic> fields) async {
    emit(LoanState(loans: state.loans, loading: true));
    try {
      final saved = await api.updateLoan(id, fields);
      emit(
        LoanState(
          loans: await api.loans(),
          selected: saved,
          message: 'Peminjaman berhasil diperbarui',
        ),
      );
      return true;
    } catch (e) {
      emit(LoanState(loans: state.loans, isError: true, message: '$e'));
      return false;
    }
  }

  Future<bool> delete(int id) async {
    emit(LoanState(loans: state.loans, loading: true));
    try {
      await api.deleteLoan(id);
      emit(
        LoanState(
          loans: await api.loans(),
          message: 'Peminjaman berhasil dihapus',
        ),
      );
      return true;
    } catch (e) {
      emit(LoanState(loans: state.loans, isError: true, message: '$e'));
      return false;
    }
  }
}
