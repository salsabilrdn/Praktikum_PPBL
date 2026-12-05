import '../models/loan.dart';

class LoanState {
  final List<Loan> loans;
  final Loan? selected;
  final bool loading, isError, isOffline, syncing;
  final String? message;
  final DateTime? lastSync;
  const LoanState({
    this.loans = const [],
    this.selected,
    this.loading = false,
    this.isError = false,
    this.isOffline = false,
    this.syncing = false,
    this.message,
    this.lastSync,
  });
  LoanState copyWith({
    List<Loan>? loans,
    Loan? selected,
    bool loading = false,
    bool syncing = false,
    bool isError = false,
    bool? isOffline,
    String? message,
    DateTime? lastSync,
  }) => LoanState(
    loans: loans ?? this.loans,
    selected: selected ?? this.selected,
    loading: loading,
    syncing: syncing,
    isError: isError,
    isOffline: isOffline ?? this.isOffline,
    message: message,
    lastSync: lastSync ?? this.lastSync,
  );
}
