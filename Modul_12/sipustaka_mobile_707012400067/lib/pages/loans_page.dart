import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/loan_cubit.dart';
import '../cubits/loan_state.dart';
import '../models/loan.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';

class LoansPage extends StatefulWidget {
  const LoansPage({super.key});
  @override
  State<LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends State<LoansPage> {
  @override
  void initState() {
    super.initState();
    context.read<LoanCubit>().loadLoans();
  }

  Future<void> remove(Loan loan) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus Peminjaman'),
        content: const Text('Hapus catatan peminjaman ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          TextButton(
            key: const Key('confirm-delete-loan'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) await context.read<LoanCubit>().delete(loan.id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Peminjaman Saya'),
      actions: [
        IconButton(
          key: const Key('refresh-loans'),
          tooltip: 'Muat ulang',
          onPressed: context.read<LoanCubit>().loadLoans,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: BlocBuilder<LoanCubit, LoanState>(
      builder: (context, state) {
        if (state.loading && state.loans.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.isError && state.loans.isEmpty) {
          return InfoView(
            title: 'Peminjaman belum dapat dimuat',
            message: state.message ?? 'Terjadi kesalahan',
            onRetry: context.read<LoanCubit>().loadLoans,
          );
        }
        if (state.loans.isEmpty) {
          return const InfoView(
            title: 'Belum ada peminjaman',
            message: 'Pilih buku dari katalog untuk mulai meminjam.',
          );
        }
        return RefreshIndicator(
          onRefresh: context.read<LoanCubit>().loadLoans,
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: state.loans.length,
            itemBuilder: (context, i) {
              final l = state.loans[i];
              final returned = l.status == 'Dikembalikan';
              return Card(
                key: Key('loan-${l.id}'),
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.receipt_long_rounded,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l.book?.judul ?? 'Buku ${l.bookId}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            key: Key('delete-loan-${l.id}'),
                            tooltip: 'Hapus peminjaman',
                            onPressed: () => remove(l),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Pinjam   ${l.tanggalPinjam}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Kembali   ${l.tanggalKembali ?? '-'}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Chip(
                        label: Text(l.status),
                        avatar: Icon(
                          returned ? Icons.check_circle : Icons.schedule,
                          color: returned
                              ? AppColors.success
                              : AppColors.primary,
                          size: 18,
                        ),
                      ),
                      if (!returned) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: GradientButton(
                            key: Key('return-loan-${l.id}'),
                            label: 'Kembalikan Buku',
                            loading: state.loading,
                            onPressed: () =>
                                context.read<LoanCubit>().update(l.id, {
                                  'status': 'Dikembalikan',
                                  'tanggal_kembali': today(),
                                }),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    ),
  );
}
