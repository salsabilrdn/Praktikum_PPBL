class Lowongan {
  final int id;
  final String posisi, perusahaan, lokasiKerja, createdAt;
  final String? deskripsi;
  final int? gaji;
  const Lowongan({required this.id, required this.posisi, required this.perusahaan, required this.lokasiKerja, this.deskripsi, this.gaji, required this.createdAt});
  factory Lowongan.fromJson(Map<String, dynamic> j) => Lowongan(id: int.tryParse('${j['id']}') ?? 0, posisi: '${j['posisi'] ?? ''}', perusahaan: '${j['perusahaan'] ?? ''}', lokasiKerja: '${j['lokasi_kerja'] ?? ''}', deskripsi: j['deskripsi']?.toString(), gaji: num.tryParse('${j['gaji']}')?.toInt(), createdAt: '${j['created_at'] ?? ''}');
  Map<String, dynamic> toJson() => {'id': id, 'posisi': posisi, 'perusahaan': perusahaan, 'lokasi_kerja': lokasiKerja, 'deskripsi': deskripsi, 'gaji': gaji, 'created_at': createdAt};
}
