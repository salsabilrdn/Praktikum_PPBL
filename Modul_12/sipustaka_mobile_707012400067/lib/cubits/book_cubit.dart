import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/book.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import 'book_state.dart';

class BookCubit extends Cubit<BookState> {
  final ApiService api;
  BookCubit(this.api) : super(const BookState());
  Future<void> loadBooks() async {
    final cached = await api.db.getBooks();
    emit(
      state.copyWith(
        books: cached,
        lastSync: await api.db.getLastSync(),
        loading: cached.isEmpty,
      ),
    );
    await syncBooks();
  }

  Future<void> syncBooks({bool notify = false}) async {
    if (state.syncing) return;
    emit(state.copyWith(syncing: true));
    try {
      final books = await api.books();
      await api.db.replaceBooks(books);
      emit(
        BookState(
          books: books,
          lastSync: await api.db.getLastSync(),
          message: notify ? 'Katalog berhasil disinkronkan' : null,
        ),
      );
    } catch (e) {
      _error(e);
    }
  }

  Future<Book?> loadBook(int id) async {
    final cached = await api.db.getBook(id);
    emit(state.copyWith(selected: cached));
    try {
      final book = await api.book(id);
      await api.db.saveBook(book);
      emit(state.copyWith(selected: book, isOffline: false));
      return book;
    } catch (e) {
      if (e is ApiException && e.statusCode == 404) {
        await api.db.deleteBook(id);
        emit(
          BookState(
            books: state.books.where((b) => b.id != id).toList(),
            isError: true,
            message: 'Buku sudah dihapus dari server',
          ),
        );
        return null;
      }
      _error(e);
      return cached;
    }
  }

  Future<bool> save(
    Map<String, String> fields, {
    int? id,
    UploadFile? cover,
  }) async {
    emit(state.copyWith(loading: true));
    try {
      final saved = await api.saveBook(fields, id: id, cover: cover);
      await api.db.saveBook(saved);
      // Mutasi berhasil tetap dilaporkan meskipun refresh berikutnya gagal.
      emit(
        state.copyWith(
          books: [saved, ...state.books.where((b) => b.id != saved.id)],
          selected: saved,
          isOffline: false,
          message: id == null
              ? 'Buku berhasil ditambahkan'
              : 'Buku berhasil diubah',
        ),
      );
      return true;
    } catch (e) {
      _error(e);
      return false;
    }
  }

  Future<bool> delete(int id) async {
    emit(state.copyWith(loading: true));
    try {
      await api.deleteBook(id);
      await api.db.deleteBook(id);
      emit(
        BookState(
          books: state.books.where((b) => b.id != id).toList(),
          lastSync: state.lastSync,
          message: 'Buku berhasil dihapus',
        ),
      );
      return true;
    } catch (e) {
      _error(e);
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
