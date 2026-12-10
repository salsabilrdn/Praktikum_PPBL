import 'lowongan.dart';
import 'user.dart';
class Lamaran {
  final int id, userId, lowonganId;
  final String deskripsiLamaran, createdAt;
  final String? namaCv, cvUrl;
  final Lowongan? lowongan;
  final User? user;
  const Lamaran({required this.id, required this.userId, required this.lowonganId, required this.deskripsiLamaran, required this.createdAt, this.namaCv, this.cvUrl, this.lowongan, this.user});
  factory Lamaran.fromJson(Map<String, dynamic> j) => Lamaran(id: int.tryParse('${j['id']}') ?? 0, userId: int.tryParse('${j['user_id']}') ?? 0, lowonganId: int.tryParse('${j['lowongan_id']}') ?? 0, deskripsiLamaran: '${j['deskripsi_lamaran'] ?? ''}', createdAt: '${j['created_at'] ?? ''}', namaCv: j['nama_cv']?.toString(), cvUrl: j['cv_url']?.toString(), lowongan: j['lowongan'] is Map ? Lowongan.fromJson(Map<String,dynamic>.from(j['lowongan'])) : null, user: j['user'] is Map ? User.fromJson(Map<String,dynamic>.from(j['user'])) : null);
  Map<String,dynamic> toJson() => {'id':id,'user_id':userId,'lowongan_id':lowonganId,'deskripsi_lamaran':deskripsiLamaran,'created_at':createdAt,'nama_cv':namaCv,'cv_url':cvUrl,'lowongan':lowongan?.toJson(),'user':user?.toJson()};
}
