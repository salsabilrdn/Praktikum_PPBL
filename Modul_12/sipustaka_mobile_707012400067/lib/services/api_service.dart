import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'local_db.dart';
import 'network_guard.dart';

import '../config/api_config.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../models/upload_file.dart';
import '../models/user.dart';

class ApiException implements Exception {
  final String message;
  final int statusCode;
  const ApiException(this.message, [this.statusCode = 0]);
  @override
  String toString() => message;
}

class ApiService {
  final http.Client client;
  final String baseUrl;
  String? token;
  final LocalDb db;
  ApiService({http.Client? client, String? baseUrl, LocalDb? db})
    : db = db ?? LocalDb.instance,
      client = client ?? http.Client(),
      baseUrl = ApiConfig.normalizeBaseUrl(baseUrl ?? ApiConfig.baseUrl);
  Map<String, String> get headers => {
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };
  Future<void> restoreToken() async {
    token = await db.getToken();
  }

  Future<void> clearToken() async {
    token = null;
    await db.clearSession();
  }

  dynamic decode(http.Response response) {
    dynamic data;
    try {
      data = jsonDecode(response.body);
    } catch (_) {
      throw ApiException('Respons server tidak valid', response.statusCode);
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return data;
    String fallback = switch (response.statusCode) {
      401 => 'Sesi login habis, silakan login ulang',
      403 => 'Anda tidak memiliki hak akses',
      404 => 'Data tidak ditemukan',
      409 => 'Email sudah terdaftar',
      422 => 'Data gagal validasi',
      _ => 'Terjadi kesalahan pada server',
    };
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        fallback = errors.values.map((e) => e is List ? e.first : e).join('\n');
      } else if (data['message'] != null) {
        fallback = '${data['message']}';
      }
    }
    throw ApiException(fallback, response.statusCode);
  }

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    await restoreToken(); // SQLite menjadi sumber token pada setiap request.
    if (!await hasNetwork()) {
      throw const ApiException(
        'Offline: hanya data tersimpan yang dapat dibaca',
      );
    }
    try {
      final uri = Uri.parse('$baseUrl$path');
      final h = {...headers, 'Content-Type': 'application/json'};
      final response = await switch (method) {
        'POST' => client.post(uri, headers: h, body: jsonEncode(body ?? {})),
        'PATCH' => client.patch(uri, headers: h, body: jsonEncode(body ?? {})),
        'DELETE' => client.delete(uri, headers: h),
        _ => client.get(uri, headers: h),
      }.timeout(ApiConfig.timeout);
      return decode(response);
    } on TimeoutException {
      throw const ApiException('Server tidak dapat dihubungi. Coba lagi.');
    } on SocketException {
      throw const ApiException(
        'Server tidak dapat dihubungi. Periksa koneksi.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Server tidak dapat dihubungi. Periksa koneksi.',
      );
    }
  }

  Future<void> register(String name, String email, String password) async {
    await request(
      'POST',
      '/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      },
    );
  }

  Future<User> login(String email, String password) async {
    final data = await request(
      'POST',
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    token = data['access_token'];
    final user = User.fromJson(data['user']);
    await db.saveSession(token!, user);
    return user;
  }

  Future<User> me() async => User.fromJson(await request('GET', '/auth/me'));
  Future<void> logout() async {
    try {
      await request('POST', '/auth/logout');
    } finally {
      await clearToken();
    }
  }

  Future<List<Book>> books() async => (await request('GET', '/books') as List)
      .map((e) => Book.fromJson(e))
      .toList();
  Future<Book> book(int id) async =>
      Book.fromJson(await request('GET', '/books/$id'));
  Future<Book> saveBook(
    Map<String, String> fields, {
    int? id,
    UploadFile? cover,
  }) async {
    await restoreToken(); // SQLite menjadi sumber token pada setiap request.
    if (!await hasNetwork()) {
      throw const ApiException('Offline: perubahan buku memerlukan koneksi');
    }
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl${id == null ? '/books' : '/books/$id'}'),
      );
      request.headers.addAll(headers);
      request.fields.addAll(fields);
      if (id != null) request.fields['_method'] = 'PATCH';
      if (cover != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'cover',
            cover.bytes,
            filename: cover.name,
          ),
        );
      }
      final response = await http.Response.fromStream(
        await client.send(request).timeout(ApiConfig.timeout),
      );
      return Book.fromJson(decode(response));
    } on TimeoutException {
      throw const ApiException('Server tidak dapat dihubungi. Coba lagi.');
    } on SocketException {
      throw const ApiException(
        'Server tidak dapat dihubungi. Periksa koneksi.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Server tidak dapat dihubungi. Periksa koneksi.',
      );
    }
  }

  Future<void> deleteBook(int id) async {
    await request('DELETE', '/books/$id');
  }

  Future<List<Loan>> loans() async => (await request('GET', '/loans') as List)
      .map((e) => Loan.fromJson(e))
      .toList();
  Future<Loan> loan(int id) async =>
      Loan.fromJson(await request('GET', '/loans/$id'));
  Future<Loan> createLoan(Map<String, dynamic> fields) async =>
      Loan.fromJson(await request('POST', '/loans', body: fields));
  Future<Loan> updateLoan(int id, Map<String, dynamic> fields) async =>
      Loan.fromJson(await request('PATCH', '/loans/$id', body: fields));
  Future<void> deleteLoan(int id) async {
    await request('DELETE', '/loans/$id');
  }
}
