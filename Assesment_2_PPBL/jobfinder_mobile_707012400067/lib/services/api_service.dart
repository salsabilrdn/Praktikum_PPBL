import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/user.dart';
import '../models/lowongan.dart';
import '../models/lamaran.dart';
import 'local_storage.dart';
class ApiException implements Exception {
  final int status;
  final String message;
  const ApiException(this.status,this.message);
  @override String toString()=>message;
}
class ApiService {
  final LocalStorage storage;
  Future<void> Function()? onUnauthorized;
  ApiService(this.storage);
  Map<String,String> _headers({bool auth=true,bool json=false})=>{'Accept':'application/json',if(json)'Content-Type':'application/json',if(auth && storage.getToken()!=null)'Authorization':'Bearer ${storage.getToken()}'};
  Future<Map<String,dynamic>> _decode(http.Response r,{required bool auth}) async {
    Map<String,dynamic> data={};
    try { final j=jsonDecode(r.body); if(j is Map) data=Map<String,dynamic>.from(j); } catch (_) {}
    if(r.statusCode>=200 && r.statusCode<300) return data;
    final status=r.statusCode;
    if(status==401 && auth) { await onUnauthorized?.call(); }
    final defaults=<int,String>{401:auth?'Sesi login habis, silakan login ulang':'Email atau password salah',403:'Tidak berhak mengakses data',404:'Data tidak ditemukan',409:'Email sudah terdaftar',422:'Data gagal validasi'};
    String msg=data['message']?.toString() ?? defaults[status] ?? 'Server gagal memproses permintaan ($status)';
    if(status==422 && data['errors'] is Map){ final errors=data['errors'] as Map; msg=errors.values.map((v)=>v is List && v.isNotEmpty?v.first.toString():v.toString()).join('\n'); }
    throw ApiException(status,msg);
  }
  Future<T> _network<T>(Future<T> Function() run) async { try{return await run().timeout(ApiConfig.timeout);} on ApiException {rethrow;} on TimeoutException {throw const ApiException(0,'Gagal terhubung ke server');} on http.ClientException {throw const ApiException(0,'Gagal terhubung ke server');} }
  Future<Map<String,dynamic>> request(String method,String path,{Map<String,dynamic>? body,bool auth=true}) async {
    final r=await _network(() async {final req=http.Request(method,ApiConfig.uri(path)); req.headers.addAll(_headers(auth:auth,json:body!=null)); if(body!=null) req.body=jsonEncode(body); return http.Response.fromStream(await req.send());});
    return _decode(r,auth:auth);
  }
  Future<Map<String,dynamic>> login(String email,String password)=>request('POST','/login',auth:false,body:{'email':email,'password':password});
  Future<Map<String,dynamic>> register(String name,String email,String password,String confirmation)=>request('POST','/register',auth:false,body:{'name':name,'email':email,'password':password,'password_confirmation':confirmation});
  Future<User> me() async=>User.fromJson(Map<String,dynamic>.from((await request('GET','/me'))['data']));
  Future<void> logout() async {await request('POST','/logout');}
  Future<List<Lowongan>> getLowongan({String search=''}) async {final r=await request('GET','/lowongan${search.isEmpty?'':'?search=${Uri.encodeQueryComponent(search)}'}',auth:false); return (r['data'] as List).map((e)=>Lowongan.fromJson(Map<String,dynamic>.from(e))).toList();}
  Future<Lowongan> detailLowongan(int id) async=>Lowongan.fromJson(Map<String,dynamic>.from((await request('GET','/lowongan/$id',auth:false))['data']));
  Future<Lowongan> saveLowongan(Map<String,dynamic> data,{int? id}) async=>Lowongan.fromJson(Map<String,dynamic>.from((await request(id==null?'POST':'PATCH',id==null?'/lowongan':'/lowongan/$id',body:data))['data']));
  Future<void> deleteLowongan(int id) async {await request('DELETE','/lowongan/$id');}
  Future<List<Lamaran>> getLamaran() async => ((await request('GET','/lamaran'))['data'] as List).map((e)=>Lamaran.fromJson(Map<String,dynamic>.from(e))).toList();
  Future<Lamaran> saveLamaran({int? id,required int lowonganId,required String deskripsi,Uint8List? cv,String? namaCv}) async {
    final r=await _network(() async {final req=http.MultipartRequest('POST',ApiConfig.uri(id==null?'/lamaran':'/lamaran/$id')); req.headers.addAll(_headers()); if(id!=null) req.fields['_method']='PATCH'; if(id==null) req.fields['lowongan_id']='$lowonganId'; req.fields['deskripsi_lamaran']=deskripsi; if(cv!=null && namaCv!=null) req.files.add(http.MultipartFile.fromBytes('cv',cv,filename:namaCv)); return http.Response.fromStream(await req.send());});
    return Lamaran.fromJson(Map<String,dynamic>.from((await _decode(r,auth:true))['data']));
  }
  Future<void> deleteLamaran(int id) async {await request('DELETE','/lamaran/$id');}
}
