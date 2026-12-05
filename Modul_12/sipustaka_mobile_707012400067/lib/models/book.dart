import '../config/api_config.dart';

class Book {
  final int id, tahunTerbit, stok;
  final String judul, penulis, penerbit;
  final String? coverUrl, coverName;
  const Book({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.penerbit,
    required this.tahunTerbit,
    required this.stok,
    this.coverUrl,
    this.coverName,
  });
  Map<String, Object?> toMap() => {
    'id': id,
    'judul': judul,
    'penulis': penulis,
    'penerbit': penerbit,
    'tahun_terbit': tahunTerbit,
    'stok': stok,
    'cover_url': coverUrl,
    'cover_name': coverName,
  };
  factory Book.fromMap(Map<String, Object?> map) => Book(
    id: map['id'] as int,
    judul: map['judul'] as String,
    penulis: map['penulis'] as String,
    penerbit: map['penerbit'] as String,
    tahunTerbit: map['tahun_terbit'] as int,
    stok: map['stok'] as int,
    coverUrl: map['cover_url'] as String?,
    coverName: map['cover_name'] as String?,
  );
  factory Book.fromJson(Map<String, dynamic> json) => Book(
    id: (json['id'] as num).toInt(),
    judul: json['judul'] ?? '',
    penulis: json['penulis'] ?? '',
    penerbit: json['penerbit'] ?? '',
    tahunTerbit: int.parse('${json['tahun_terbit'] ?? 0}'),
    stok: int.parse('${json['stok'] ?? 0}'),
    coverName: json['cover_name'],
    coverUrl: json['cover_url'] == null
        ? null
        : '${ApiConfig.baseUrl}/books/${json['id']}/cover'
              '?v=${Uri.encodeComponent('${json['cover_name'] ?? ''}_${json['updated_at'] ?? ''}')}',
  );
}
