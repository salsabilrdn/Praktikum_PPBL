import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/book.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import 'book_state.dart';

class BookCubit extends Cubit<BookState> {
  final ApiService api;
  BookCubit(this.api) : super(const BookState());
  Future<void> loadBooks() async {
    emit(BookState(books: state.books, loading: true));
    try {
      emit(BookState(books: await api.books()));
    } catch (e) {
      emit(BookState(books: state.books, isError: true, message: '$e'));
    }
  }

  Future<Book?> loadBook(int id) async {
    emit(BookState(books: state.books, loading: true));
    try {
      final book = await api.book(id);
      emit(BookState(books: state.books, selected: book));
      return book;
    } catch (e) {
      emit(BookState(books: state.books, isError: true, message: '$e'));
      return null;
    }
  }

  Future<bool> save(
    Map<String, String> fields, {
    int? id,
    UploadFile? cover,
  }) async {
    emit(BookState(books: state.books, loading: true));
    try {
      final saved = await api.saveBook(fields, id: id, cover: cover);
      final list = await api.books();
      emit(
        BookState(
          books: list,
          selected: saved,
          message: id == null
              ? 'Buku berhasil ditambahkan'
              : 'Buku berhasil diubah',
        ),
      );
      return true;
    } catch (e) {
      emit(BookState(books: state.books, isError: true, message: '$e'));
      return false;
    }
  }

  Future<bool> delete(int id) async {
    emit(BookState(books: state.books, loading: true));
    try {
      await api.deleteBook(id);
      emit(
        BookState(books: await api.books(), message: 'Buku berhasil dihapus'),
      );
      return true;
    } catch (e) {
      emit(BookState(books: state.books, isError: true, message: '$e'));
      return false;
    }
  }
}
