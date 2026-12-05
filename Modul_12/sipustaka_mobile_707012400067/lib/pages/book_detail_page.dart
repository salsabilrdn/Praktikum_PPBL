import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../cubits/loan_cubit.dart';
import '../models/book.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';
import 'book_form_page.dart';

class BookDetailPage extends StatefulWidget {
  final int id;
  const BookDetailPage({super.key, required this.id});
  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<BookCubit>().loadBook(widget.id);
  }

  Future<void> deleteBook() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus Buku'),
        content: const Text('Buku dan sampulnya akan dihapus. Lanjutkan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          TextButton(
            key: const Key('confirm-delete-book'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      final ok = await context.read<BookCubit>().delete(widget.id);
      if (ok && mounted) Navigator.pop(context);
    }
  }

  Future<void> borrow(Book book) async {
    final date = TextEditingController(text: today());
    final due = TextEditingController(
      text: DateTime.now()
          .add(const Duration(days: 7))
          .toIso8601String()
          .split('T')
          .first,
    );
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Pinjam Buku'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(book.judul),
            const SizedBox(height: 18),
            AppTextField(
              key: const Key('loan-start'),
              controller: date,
              label: 'Tanggal pinjam YYYY-MM-DD',
            ),
            AppTextField(
              key: const Key('loan-end'),
              controller: due,
              label: 'Tanggal kembali YYYY-MM-DD',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Batal'),
          ),
          TextButton(
            key: const Key('confirm-borrow'),
            onPressed: () => Navigator.pop(c, {
              'book_id': book.id,
              'tanggal_pinjam': date.text,
              'tanggal_kembali': due.text,
              'status': 'Dipinjam',
            }),
            child: const Text('Pinjam'),
          ),
        ],
      ),
    );
    // Controllers live through the dialog's closing animation.
    if (result != null && mounted) {
      await context.read<LoanCubit>().create(result);
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, auth) => Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
        actions: auth.user == null
            ? []
            : [
                IconButton(
                  key: const Key('edit-book'),
                  tooltip: 'Ubah buku',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    final b = context.read<BookCubit>().state.selected;
                    if (b != null) {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookFormPage(book: b),
                        ),
                      );
                    }
                  },
                ),
                IconButton(
                  key: const Key('delete-book'),
                  tooltip: 'Hapus buku',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: deleteBook,
                ),
              ],
      ),
      body: BlocBuilder<BookCubit, BookState>(
        builder: (context, state) {
          final b = state.selected;
          if (state.loading && b == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (b == null || b.id != widget.id) {
            return InfoView(
              title: 'Buku tidak tersedia',
              message: state.message ?? 'Data tidak ditemukan',
              onRetry: () => context.read<BookCubit>().loadBook(widget.id),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: SizedBox(
                      width: 180,
                      height: 240,
                      child: b.coverUrl == null
                          ? const ColoredBox(
                              color: AppColors.softPink,
                              child: Icon(
                                Icons.menu_book_rounded,
                                size: 80,
                                color: AppColors.primary,
                              ),
                            )
                          : Image.network(
                              b.coverUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.broken_image_outlined,
                                size: 70,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  b.judul,
                  key: const Key('book-detail-title'),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  b.penulis,
                  style: const TextStyle(
                    fontSize: 17,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _row('Penerbit', b.penerbit),
                        const Divider(height: 24),
                        _row('Tahun terbit', '${b.tahunTerbit}'),
                        const Divider(height: 24),
                        _row('Stok tersedia', '${b.stok} buku'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (auth.user != null)
                  GradientButton(
                    key: const Key('borrow-book'),
                    label: 'Pinjam Buku',
                    icon: Icons.bookmark_add_outlined,
                    onPressed: () => borrow(b),
                  )
                else
                  const Text(
                    'Login untuk meminjam atau mengelola buku.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textGrey),
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );
  Widget _row(String label, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}
