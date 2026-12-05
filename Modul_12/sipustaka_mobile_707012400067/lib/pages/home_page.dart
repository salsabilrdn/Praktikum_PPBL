import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../cubits/loan_cubit.dart';
import '../models/book.dart';
import '../widgets/common.dart';
import '../widgets/sync_status_bar.dart';
import 'book_detail_page.dart';
import 'book_form_page.dart';
import 'loans_page.dart';
import 'login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, auth) => Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppColors.mainGradient,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.local_library_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'SiPustaka',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 25,
                          ),
                        ),
                      ),
                      if (auth.user == null)
                        TextButton(
                          key: const Key('open-login'),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginPage(),
                            ),
                          ),
                          child: const Text(
                            'Login',
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      else
                        IconButton(
                          key: const Key('logout'),
                          tooltip: 'Logout',
                          icon: const Icon(Icons.logout, color: Colors.white),
                          onPressed: () async {
                            await context.read<AuthCubit>().logout();
                            if (context.mounted) {
                              context.read<LoanCubit>().clear();
                            }
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Halo, ${auth.user?.name ?? 'Tamu'}',
                    key: const Key('home-greeting'),
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Temukan bacaan dan kelola peminjamanmu.',
                    style: TextStyle(color: Colors.white),
                  ),
                  if (auth.user != null) ...[
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      key: const Key('open-loans'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                      ),
                      icon: const Icon(Icons.receipt_long_rounded),
                      label: const Text('Peminjaman Saya'),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoansPage()),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SyncStatusBar(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Katalog Buku',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('refresh-books'),
                    tooltip: 'Muat ulang',
                    onPressed: context.read<BookCubit>().loadBooks,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<BookCubit, BookState>(
                builder: (context, state) {
                  if (state.loading && state.books.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.isError && state.books.isEmpty) {
                    return InfoView(
                      key: const Key('offline-view'),
                      title: 'Oops, gagal terhubung',
                      message: state.message ?? 'Server tidak dapat dihubungi',
                      onRetry: context.read<BookCubit>().loadBooks,
                    );
                  }
                  if (state.books.isEmpty) {
                    return const InfoView(
                      title: 'Belum ada buku',
                      message: 'Buku yang ditambahkan akan muncul di katalog.',
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: context.read<BookCubit>().loadBooks,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
                      itemCount: state.books.length,
                      itemBuilder: (context, i) =>
                          BookCard(book: state.books[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: auth.user == null
          ? null
          : FloatingActionButton.extended(
              key: const Key('add-book'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Buku'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BookFormPage()),
              ),
            ),
    ),
  );
}

class BookCard extends StatelessWidget {
  final Book book;
  const BookCard({super.key, required this.book});
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      key: Key('book-${book.id}'),
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BookDetailPage(id: book.id)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 66,
                height: 90,
                child: book.coverUrl == null
                    ? const ColoredBox(
                        color: AppColors.softPink,
                        child: Icon(
                          Icons.menu_book,
                          color: AppColors.primary,
                          size: 34,
                        ),
                      )
                    : Image.network(
                        book.coverUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.menu_book,
                          color: AppColors.primary,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.judul,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    book.penulis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${book.tahunTerbit}  •  Stok ${book.stok}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textGrey),
          ],
        ),
      ),
    ),
  );
}
