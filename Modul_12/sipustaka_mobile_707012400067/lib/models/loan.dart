import 'dart:convert';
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
  Map<String, Object?> toMap() => {
    'id': id,
    'book_id': bookId,
    'user_id': userId,
    'tanggal_pinjam': tanggalPinjam,
    'tanggal_kembali': tanggalKembali,
    'status': status,
    'book_json': book == null ? null : jsonEncode(book!.toMap()),
  };
  factory Loan.fromMap(Map<String, Object?> map) => Loan(
    id: map['id'] as int,
    bookId: map['book_id'] as int,
    userId: map['user_id'] as int,
    tanggalPinjam: map['tanggal_pinjam'] as String,
    tanggalKembali: map['tanggal_kembali'] as String?,
    status: map['status'] as String,
    book: map['book_json'] == null
        ? null
        : Book.fromMap(
            Map<String, Object?>.from(jsonDecode(map['book_json'] as String)),
          ),
  );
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
