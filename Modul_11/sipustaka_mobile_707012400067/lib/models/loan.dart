import 'book.dart';

class Loan {
  final int id, bookId, userId;
  final String tanggalPinjam, status;
  final String? tanggalKembali;
  final Book? book;
  const Loan({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.tanggalPinjam,
    this.tanggalKembali,
    required this.status,
    this.book,
  });
  factory Loan.fromJson(Map<String, dynamic> json) => Loan(
    id: (json['id'] as num).toInt(),
    bookId: (json['book_id'] as num).toInt(),
    userId: (json['user_id'] as num).toInt(),
    tanggalPinjam: '${json['tanggal_pinjam']}'.split('T').first,
    tanggalKembali: json['tanggal_kembali'] == null
        ? null
        : '${json['tanggal_kembali']}'.split('T').first,
    status: json['status'] ?? 'Dipinjam',
    book: json['book'] is Map
        ? Book.fromJson(Map<String, dynamic>.from(json['book']))
        : null,
  );
}
