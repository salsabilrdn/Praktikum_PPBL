import '../models/book.dart';

class BookState {
  final List<Book> books;
  final Book? selected;
  final bool loading, isError, isOffline, syncing;
  final String? message;
  final DateTime? lastSync;
  const BookState({
    this.books = const [],
    this.selected,
    this.loading = false,
    this.isError = false,
    this.isOffline = false,
    this.syncing = false,
    this.message,
    this.lastSync,
  });
  BookState copyWith({
    List<Book>? books,
    Book? selected,
    bool loading = false,
    bool syncing = false,
    bool isError = false,
    bool? isOffline,
    String? message,
    DateTime? lastSync,
  }) => BookState(
    books: books ?? this.books,
    selected: selected ?? this.selected,
    loading: loading,
    syncing: syncing,
    isError: isError,
    isOffline: isOffline ?? this.isOffline,
    message: message,
    lastSync: lastSync ?? this.lastSync,
  );
}
