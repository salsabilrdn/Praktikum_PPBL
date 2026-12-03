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
