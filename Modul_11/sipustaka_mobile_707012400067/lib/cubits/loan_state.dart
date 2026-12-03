import '../models/loan.dart';

class LoanState {
  final List<Loan> loans;
  final Loan? selected;
  final bool loading, isError;
  final String? message;
  const LoanState({
    this.loans = const [],
    this.selected,
    this.loading = false,
    this.isError = false,
    this.message,
  });
}
