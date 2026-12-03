import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:sipustaka_mobile_707012400067/main.dart';
import 'package:sipustaka_mobile_707012400067/cubits/auth_cubit.dart';
import 'package:sipustaka_mobile_707012400067/cubits/book_cubit.dart';
import 'package:sipustaka_mobile_707012400067/cubits/loan_cubit.dart';
import 'package:sipustaka_mobile_707012400067/models/upload_file.dart';
import 'package:sipustaka_mobile_707012400067/pages/home_page.dart';
import 'package:sipustaka_mobile_707012400067/pages/login_page.dart';
import 'package:sipustaka_mobile_707012400067/pages/register_page.dart';
import 'package:sipustaka_mobile_707012400067/pages/book_form_page.dart';
import 'package:sipustaka_mobile_707012400067/services/api_service.dart';
import 'package:sipustaka_mobile_707012400067/utils/helpers.dart';

import 'fixture_data.dart';

class TraceClient extends http.BaseClient {
  final inner = http.Client();
  final records = <Map<String, dynamic>>[];
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    try {
      final response = await inner.send(request);
      records.add({
        'method': request.method,
        'path': request.url.path,
        'status': response.statusCode,
        'time_utc': DateTime.now().toUtc().toIso8601String(),
      });
      return response;
    } catch (_) {
      records.add({
        'method': request.method,
        'path': request.url.path,
        'status': 0,
        'network_error': true,
        'time_utc': DateTime.now().toUtc().toIso8601String(),
      });
      rethrow;
    }
  }

  @override
  void close() => inner.close();
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final trace = TraceClient();
  final api = ApiService(client: trace);
  final screenshots = <Map<String, dynamic>>[];
  const password = 'Praktikum123!';
  final run = DateTime.now().millisecondsSinceEpoch.toString();
  final emailA = 'salsa.sipustaka.$run@example.com';
  final emailB = 'andi.sipustaka.$run@example.com';
  var surfaceReady = false;
  testWidgets('SiPustaka pengujian UI terhubung Laravel nyata', (tester) async {
    binding.reportData = {
      'project': 'SiPustaka',
      'run': run,
      'status': 'running',
      'evidence': screenshots,
      'requests': trace.records,
    };
    await api.clearToken();
    await tester.pumpWidget(MyApp(api: api));
    Future<void> waitFor(bool Function() condition, String label) async {
      for (var i = 0; i < 250; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (condition()) {
          await tester.pump(const Duration(milliseconds: 300));
          return;
        }
      }
      fail('Timeout: $label');
    }

    BuildContext homeContext() =>
        tester.element(find.byType(HomePage, skipOffstage: false));
    AuthCubit auth() => homeContext().read<AuthCubit>();
    BookCubit books() => homeContext().read<BookCubit>();
    LoanCubit loans() => homeContext().read<LoanCubit>();
    Future<void> shot(
      String name,
      String description, {
      String? validation,
    }) async {
      FocusManager.instance.primaryFocus?.unfocus();
      await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
      await tester.pump(const Duration(milliseconds: 350));
      if (!surfaceReady) {
        await binding.convertFlutterSurfaceToImage();
        surfaceReady = true;
        await tester.pump();
      }
      await binding.takeScreenshot(name);
      screenshots.add({
        'name': '$name.png',
        'description': description,
        'validation': validation,
        'time_utc': DateTime.now().toUtc().toIso8601String(),
        'last_http': trace.records.isEmpty ? null : trace.records.last,
      });
    }

    Finder key(String value) => find.byKey(Key(value));
    Future<void> tap(Finder f) async {
      await tester.pumpAndSettle();
      ScaffoldMessenger.maybeOf(tester.element(f))?.hideCurrentSnackBar();
      await tester.pumpAndSettle();
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<void> fill(String field, String text) async {
      final f = find.descendant(
        of: key(field),
        matching: find.byType(TextField),
      );
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.enterText(f, text);
    }

    Future<void> back() async {
      Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> openLogin() async {
      await tap(key('open-login'));
      await waitFor(
        () => find.byType(LoginPage).evaluate().isNotEmpty,
        'login page',
      );
    }

    Future<void> login(String email, String pass) async {
      await fill('login-email', email);
      await fill('login-password', pass);
      FocusManager.instance.primaryFocus?.unfocus();
      await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
      await tap(key('login-submit'));
      await waitFor(() => !auth().state.loading, 'login response');
    }

    Future<void> bookFields(
      String title, {
      String year = '2026',
      String stock = '8',
    }) async {
      await fill('book-title', title);
      await fill('book-author', 'Salsabila Rahmadina');
      await fill('book-publisher', 'Pustaka Teknologi');
      await fill('book-year', year);
      await fill('book-stock', stock);
      FocusManager.instance.primaryFocus?.unfocus();
      await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
    }

    Future<void> saveBook() async {
      await tap(key('save-book'));
      await waitFor(() => !books().state.loading, 'save book');
    }

    Future<void> openBook(int id) async {
      await tap(key('book-$id'));
      await waitFor(
        () => !books().state.loading && books().state.selected?.id == id,
        'book detail',
      );
    }

    await waitFor(
      () => !auth().state.loading && !books().state.loading,
      'public catalogue',
    );
    expect(auth().state.user, isNull);
    expect(key('add-book'), findsNothing);
    await shot('00-katalog-tamu', 'Daftar buku dapat dilihat tanpa login');
    if (books().state.books.isNotEmpty) {
      final id = books().state.books.first.id;
      await openBook(id);
      expect(key('edit-book'), findsNothing);
      expect(key('delete-book'), findsNothing);
      await shot(
        '01-detail-tamu',
        'Detail buku publik tanpa tombol ubah dan hapus',
      );
      await back();
    }
    await openLogin();
    await tap(key('open-register'));
    await fill('register-name', 'Salsabila Rahmadina');
    await fill('register-email', emailA);
    await fill('register-password', password);
    await shot('02-form-registrasi', 'Form registrasi akun pertama');
    await tap(key('register-submit'));
    await waitFor(
      () =>
          !auth().state.loading && find.byType(RegisterPage).evaluate().isEmpty,
      'registration 201',
    );
    expect(trace.records.last['status'], 201);
    await shot(
      '03-registrasi-201',
      'Registrasi berhasil dengan respons HTTP 201',
    );
    await tap(key('open-register'));
    await fill('register-name', 'Salsabila Rahmadina');
    await fill('register-email', emailA);
    await fill('register-password', password);
    await tap(key('register-submit'));
    await waitFor(() => !auth().state.loading, 'duplicate email');
    expect(trace.records.last['status'], 422);
    expect(auth().state.isError, isTrue);
    await shot(
      '04-email-duplikat-422',
      'API SiPustaka menolak email duplikat dengan HTTP 422',
    );
    await back();
    await login(emailA, 'PasswordSalah123');
    expect(trace.records.last['status'], 401);
    await shot(
      '05-login-gagal-401',
      'Password salah menghasilkan HTTP 401 dan pesan Laravel',
    );
    await login(emailA, password);
    await waitFor(
      () => find.byType(LoginPage).evaluate().isEmpty,
      'home after login',
    );
    expect(auth().state.user?.name, 'Salsabila Rahmadina');
    await shot(
      '06-login-berhasil',
      'Login berhasil dan tombol pengelolaan buku muncul',
    );
    await tap(key('add-book'));
    await waitFor(
      () => find.byType(BookFormPage).evaluate().isNotEmpty,
      'new book',
    );
    await shot('07-form-buku', 'Form tambah buku dan pilihan sampul');
    await saveBook();
    expect(trace.records.last['status'], 422);
    await shot(
      '08-validasi-buku-422',
      'Form kosong dikirim ke Laravel dan ditolak HTTP 422',
      validation: 'server',
    );
    await bookFields('Belajar Flutter dan REST API');
    CoverPicker.overridePick = () async =>
        UploadFile('sampul-terlalu-besar.png', Uint8List(2 * 1024 * 1024 + 1));
    final beforeOversize = trace.records.length;
    await tap(key('pick-cover'));
    expect(trace.records.length, beforeOversize);
    expect(find.text('Ukuran sampul maksimal 2 MB'), findsOneWidget);
    await shot(
      '09-sampul-terlalu-besar',
      'Sampul lebih dari 2 MB ditolak sebelum request',
      validation: 'client',
    );
    CoverPicker.overridePick = () async => UploadFile(
      'format-salah.txt',
      Uint8List.fromList(utf8.encode('bukan gambar')),
    );
    await tap(key('pick-cover'));
    expect(
      find.text('Sampul harus berformat jpg, jpeg, atau png'),
      findsOneWidget,
    );
    await shot(
      '10-format-sampul-salah',
      'File txt ditolak oleh pemeriksaan ekstensi aplikasi',
      validation: 'client',
    );
    final invalidFileAccepted = await books().save(
      {
        'judul': 'Validasi Sampul',
        'penulis': 'Salsabila Rahmadina',
        'penerbit': 'Pustaka Teknologi',
        'tahun_terbit': '2026',
        'stok': '2',
      },
      cover: UploadFile(
        'format-salah.txt',
        Uint8List.fromList(utf8.encode('bukan gambar')),
      ),
    );
    await tester.pump();
    expect(invalidFileAccepted, isFalse);
    expect(trace.records.last['status'], 422);
    await shot(
      '10b-validasi-sampul-laravel-422',
      'Request berkas txt langsung melalui Cubit juga ditolak oleh Laravel dengan HTTP 422',
      validation: 'server',
    );
    CoverPicker.overridePick = () async =>
        UploadFile('sampul-awal.jpg', base64Decode(coverInitialBase64));
    await tap(key('pick-cover'));
    await shot(
      '11-pratinjau-sampul',
      'Pratinjau berkas jpg yang akan dikirim melalui multipart',
    );
    await saveBook();
    expect(
      trace.records.any(
        (r) =>
            r['method'] == 'POST' &&
            r['path'] == '/api/books' &&
            r['status'] == 201,
      ),
      isTrue,
    );
    final id = books().state.selected!.id;
    await waitFor(
      () => find.byType(BookFormPage).evaluate().isEmpty,
      'book form closed',
    );
    await shot(
      '12-buku-ditambahkan',
      'Buku baru tampil di daftar sesudah HTTP 201',
    );
    await openBook(id);
    expect(books().state.selected?.coverUrl, isNotNull);
    final coverResponse = await trace.get(
      Uri.parse(books().state.selected!.coverUrl!),
    );
    expect(coverResponse.statusCode, 200);
    expect(coverResponse.bodyBytes, base64Decode(coverInitialBase64));
    await shot(
      '13-detail-sampul',
      'Sampul dimuat melalui endpoint GET books id cover',
    );
    await tap(key('edit-book'));
    await waitFor(
      () => find.byType(BookFormPage).evaluate().isNotEmpty,
      'edit form',
    );
    await bookFields('Belajar Flutter dan REST API Edisi Revisi', stock: '12');
    CoverPicker.overridePick = () async =>
        UploadFile('sampul-baru.jpg', base64Decode(coverUpdatedBase64));
    await tap(key('pick-cover'));
    await shot('14-ubah-buku-sampul', 'Form ubah buku dan ganti sampul');
    await saveBook();
    expect(books().state.selected?.stok, 12);
    final replacementResponse = await trace.get(
      Uri.parse(books().state.selected!.coverUrl!),
    );
    expect(replacementResponse.statusCode, 200);
    expect(replacementResponse.bodyBytes, base64Decode(coverUpdatedBase64));
    await waitFor(
      () => find.byType(BookFormPage).evaluate().isEmpty,
      'edit complete',
    );
    await shot(
      '15-buku-diubah',
      'Perubahan buku menggunakan POST dan method spoofing PATCH',
    );
    await tap(key('borrow-book'));
    await shot(
      '16-form-peminjaman',
      'Form peminjaman dengan tanggal pinjam dan kembali',
    );
    await tap(key('confirm-borrow'));
    await waitFor(() => !loans().state.loading, 'borrow response');
    expect(loans().state.isError, isFalse);
    final ownedLoan = loans().state.selected!.id;
    await shot('17-peminjaman-201', 'Peminjaman tersimpan dengan HTTP 201');
    await back();
    await tap(key('open-loans'));
    await waitFor(() => !loans().state.loading, 'loans list');
    await shot(
      '18-daftar-peminjaman',
      'Daftar peminjaman hanya untuk pemilik token',
    );
    await tap(key('return-loan-$ownedLoan'));
    await waitFor(() => !loans().state.loading, 'loan returned');
    expect(loans().state.selected?.status, 'Dikembalikan');
    await shot(
      '19-status-dikembalikan',
      'Status peminjaman diubah menjadi Dikembalikan',
    );
    await tap(key('delete-loan-$ownedLoan'));
    await shot(
      '20-konfirmasi-hapus-peminjaman',
      'Dialog konfirmasi hapus peminjaman',
    );
    await tap(key('confirm-delete-loan'));
    await waitFor(() => !loans().state.loading, 'delete loan');
    expect(loans().state.loans.any((l) => l.id == ownedLoan), isFalse);
    await shot(
      '21-peminjaman-dihapus',
      'Peminjaman hilang dari daftar setelah DELETE berhasil',
    );
    await back();
    // A new owned loan remains available for an actual cross-user authorization test.
    final ok = await loans().create({
      'book_id': id,
      'tanggal_pinjam': today(),
      'status': 'Dipinjam',
    });
    expect(ok, isTrue);
    final protectedLoan = loans().state.selected!.id;
    await api.register('Andi Pratama', emailB, password);
    await tap(key('logout'));
    await waitFor(
      () => !auth().state.loading && auth().state.user == null,
      'logout',
    );
    await shot(
      '22-logout',
      'Logout mencabut token dan mengembalikan katalog tamu',
    );
    await openBook(id);
    expect(key('edit-book'), findsNothing);
    expect(key('delete-book'), findsNothing);
    expect(key('borrow-book'), findsNothing);
    await shot(
      '22b-detail-tamu',
      'Detail buku dapat dibaca tamu tanpa tombol pengelolaan',
    );
    await back();
    await openLogin();
    await login(emailB, password);
    await waitFor(
      () => find.byType(LoginPage).evaluate().isEmpty,
      'account B logged in',
    );
    await tap(key('open-loans'));
    await waitFor(() => !loans().state.loading, 'account B loan list');
    expect(loans().state.loans.any((l) => l.id == protectedLoan), isFalse);
    await loans().update(protectedLoan, {'status': 'Dikembalikan'});
    await tester.pump();
    expect(trace.records.last['status'], 403);
    expect(loans().state.isError, isTrue);
    await shot(
      '23-hak-akses-403',
      'Akun Andi ditolak HTTP 403 saat mengubah peminjaman milik Salsabila',
    );
    await back();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 500));
    final restored = ApiService(client: trace);
    await tester.pumpWidget(MyApp(api: restored));
    await waitFor(
      () => !auth().state.loading && !books().state.loading,
      'restored session',
    );
    expect(auth().state.user?.email, emailB);
    await shot(
      '24-sesi-tersimpan',
      'ApiService baru memulihkan token dari shared preferences dan memanggil auth me',
    );
    // Real unreachable network endpoint; no mocked API response is involved.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 500));
    final offline = ApiService(
      client: trace,
      baseUrl: 'http://10.0.2.2:8999/api',
    );
    await tester.pumpWidget(MyApp(api: offline));
    await waitFor(() => !books().state.loading, 'unavailable server');
    expect(find.text('Oops, gagal terhubung'), findsOneWidget);
    await shot(
      '25-server-tidak-berjalan',
      'Alamat API pengujian port 8999 tidak memiliki server berjalan',
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpWidget(MyApp(api: restored));
    await waitFor(
      () => !auth().state.loading && !books().state.loading,
      'return normal server',
    );
    // Delete the book after its loan is removed with the account that owns that loan.
    await restored.clearToken();
    await restored.login(emailA, password);
    await auth().checkLogin();
    await loans().delete(protectedLoan);
    await openBook(id);
    await tap(key('delete-book'));
    await shot(
      '26-konfirmasi-hapus-buku',
      'Dialog konfirmasi hapus buku dan sampulnya',
    );
    await tap(key('confirm-delete-book'));
    await waitFor(() => !books().state.loading, 'delete book');
    expect(books().state.books.any((b) => b.id == id), isFalse);
    await shot(
      '27-buku-dihapus',
      'Buku dan sampul dihapus setelah DELETE berhasil',
    );
    // Leave a real stored login for the separate release APK relaunch check.
    await auth().logout();
    await restored.login(emailB, password);
    await auth().checkLogin();
    await tester.pump(const Duration(milliseconds: 500));
    await shot(
      '28-akhir-pengujian',
      'Akun kedua login dengan token tersimpan pada perangkat',
    );
    binding.reportData = {
      ...?binding.reportData,
      'project': 'SiPustaka',
      'run': run,
      'status': 'passed',
      'evidence': screenshots,
      'requests': trace.records,
      'accounts': {'first_email': emailA, 'second_email': emailB},
      'method_notes': [
        'All HTTP requests reached the actual Laravel API.',
        'Only native file selection was replaced by fixture byte selection; app validation, preview and upload ran normally.',
        'The offline screen used an actual unreachable endpoint on port 8999.',
        'The stored-session screenshot reconstructs the app with a fresh ApiService and real device preferences.',
      ],
    };
    CoverPicker.overridePick = null;
  }, timeout: const Timeout(Duration(minutes: 15)));
}
