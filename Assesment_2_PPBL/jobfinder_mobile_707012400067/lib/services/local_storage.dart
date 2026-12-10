import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/lowongan.dart';
import '../models/lamaran.dart';
class LocalStorage {
  final SharedPreferences prefs;
  LocalStorage(this.prefs);
  String? getToken() => prefs.getString('token');
  User? getUser() { final raw = prefs.getString('user'); return raw == null ? null : User.fromJson(Map<String,dynamic>.from(jsonDecode(raw))); }
  Future<void> saveSession(String token, User user) async { await prefs.setString('token',token); await prefs.setString('user',jsonEncode(user.toJson())); }
  Future<void> clearSession() async { await prefs.remove('token'); await prefs.remove('user'); await prefs.remove('lamaran'); }
  List<Map<String,dynamic>> _list(String key) => (jsonDecode(prefs.getString(key) ?? '[]') as List).map((e)=>Map<String,dynamic>.from(e)).toList();
  List<Lowongan> getLowongan() => _list('lowongan').map(Lowongan.fromJson).toList();
  Future<void> saveLowongan(List<Lowongan> items) async { await prefs.setString('lowongan',jsonEncode(items.map((e)=>e.toJson()).toList())); }
  Future<void> upsertLowongan(Lowongan item) async { final list=getLowongan()..removeWhere((e)=>e.id==item.id); list.add(item); await saveLowongan(list); }
  Future<void> deleteLowongan(int id) async { await saveLowongan(getLowongan()..removeWhere((e)=>e.id==id)); }
  List<Lamaran> getLamaran() => _list('lamaran').map(Lamaran.fromJson).toList();
  Future<void> saveLamaran(List<Lamaran> items) async { await prefs.setString('lamaran',jsonEncode(items.map((e)=>e.toJson()).toList())); }
  Future<void> upsertLamaran(Lamaran item) async { final list=getLamaran()..removeWhere((e)=>e.id==item.id); list.add(item); await saveLamaran(list); }
  Future<void> deleteLamaran(int id) async { await saveLamaran(getLamaran()..removeWhere((e)=>e.id==id)); }
  bool getDark() => prefs.getBool('dark') ?? false;
  Future<void> saveTheme(bool dark) async { await prefs.setBool('dark',dark); }
  String? getLastSync() => prefs.getString('last_sync');
  Future<void> saveLastSync() async { await prefs.setString('last_sync',DateTime.now().toIso8601String()); }
}
