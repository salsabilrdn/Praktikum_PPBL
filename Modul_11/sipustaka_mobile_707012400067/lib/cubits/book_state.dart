import '../models/book.dart';

class BookState {
  final List<Book> books;
  final Book? selected;
  final bool loading, isError;
  final String? message;
  const BookState({
    this.books = const [],
    this.selected,
    this.loading = false,
    this.isError = false,
    this.message,
  });
}
