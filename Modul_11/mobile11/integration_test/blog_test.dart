import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:mobile11/main.dart';
import 'package:mobile11/config/api_config.dart';
import 'package:mobile11/cubits/auth_cubit.dart';
import 'package:mobile11/cubits/post_cubit.dart';
import 'package:mobile11/pages/home_page.dart';
import 'package:mobile11/pages/login_page.dart';
import 'package:mobile11/pages/register_page.dart';
import 'package:mobile11/pages/post_form_page.dart';
import 'package:mobile11/pages/post_detail_page.dart';
import 'package:mobile11/services/api_service.dart';
import 'package:mobile11/models/upload_file.dart';
import 'package:mobile11/widgets/gradient_button.dart';

import 'fixture_data.dart';

class TraceClient extends http.BaseClient {
  final inner = http.Client();
  final records = <Map<String, dynamic>>[];
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await inner.send(request);
    records.add({
      'method': request.method,
      'path': request.url.path,
      'status': response.statusCode,
      'time_utc': DateTime.now().toUtc().toIso8601String(),
    });
    return response;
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
  final emailBudi = 'budi.modul11.$run@example.com';
  final emailAndi = 'andi.modul11.$run@example.com';
  var surfaceReady = false;

  testWidgets('Blog Post materi dosen pengujian integrasi Laravel', (
    tester,
  ) async {
    await api.removeToken();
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
    PostCubit posts() => homeContext().read<PostCubit>();

    Future<void> shot(String name, String description) async {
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
        'time_utc': DateTime.now().toUtc().toIso8601String(),
        'last_http': trace.records.isEmpty ? null : trace.records.last,
      });
      binding.reportData = {
        ...?binding.reportData,
        'run_id': run,
        'email_budi': emailBudi,
        'email_andi': emailAndi,
        'http_records': trace.records,
        'evidence': screenshots,
      };
      debugPrint('EVIDENCE $name $description');
    }

    Future<void> tap(Finder finder) async {
      await tester.pumpAndSettle();
      ScaffoldMessenger.maybeOf(tester.element(finder))?.hideCurrentSnackBar();
      await tester.pumpAndSettle();
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> fill(List<String> values) async {
      final fields = find.byType(TextFormField);
      for (var i = 0; i < values.length; i++) {
        await tester.ensureVisible(fields.at(i));
        await tester.pumpAndSettle();
        await tester.enterText(fields.at(i), values[i]);
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
      await tester.pumpAndSettle();
    }

    Future<void> back() async {
      Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> openPost(String title) async {
      await tap(find.text(title).first);
      await waitFor(
        () => find.byType(PostDetailPage).evaluate().isNotEmpty,
        'detail artikel',
      );
    }

    Future<void> addForm() async {
      await tap(find.text('Tulis Post'));
      await waitFor(
        () => find.byType(PostFormPage).evaluate().isNotEmpty,
        'form artikel',
      );
    }

    final fixtureDir = await Directory.systemTemp.createTemp('blog_modul11_');
    final image = await File('${fixtureDir.path}/lampiran_flutter.jpg')
        .writeAsBytes(base64Decode(imageFixtureBase64));
    final oversize = await File('${fixtureDir.path}/lebih_dari_5mb.txt')
        .writeAsBytes(Uint8List(5 * 1024 * 1024 + 1));
    var picked = image;
    // Only the native picker selection is supplied by the test. The app reads
    // the actual file and sends actual multipart requests to Laravel.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('miguelruivo.flutter.plugins.filepicker'),
      (call) async => [
        {
          'name': picked.uri.pathSegments.last,
          'path': picked.path,
          'size': await picked.length(),
        },
      ],
    );

    await waitFor(
      () => !auth().state.isChecking && !posts().state.isLoading,
      'halaman publik',
    );
    if (posts().state.errorText != null) {
      await posts().loadPosts();
      await tester.pumpAndSettle();
    }
    expect(posts().state.errorText, isNull);
    await shot('00-home-tamu', 'Daftar artikel dapat dibuka tanpa login');
    await tap(find.text('Login').first);
    await tap(find.text('Daftar').first);
    await fill(['Budi Santoso', emailBudi, password]);
    await shot('01-form-registrasi', 'Form registrasi akun Budi');
    await tap(find.widgetWithText(GradientButton, 'Daftar'));
    await waitFor(
      () =>
          !auth().state.isLoading &&
          find.byType(RegisterPage).evaluate().isEmpty,
      'registrasi 201',
    );
    expect(trace.records.last['status'], 201);
    await shot('02-registrasi-201', 'Registrasi berhasil dengan respons 201');

    await tap(find.text('Daftar').first);
    await fill(['Budi Santoso', emailBudi, password]);
    await tap(find.widgetWithText(GradientButton, 'Daftar'));
    await waitFor(() => !auth().state.isLoading, 'email duplikat');
    expect(trace.records.last['status'], 409);
    expect(find.text('Email sudah terdaftar'), findsOneWidget);
    await shot('03-email-duplikat-409', 'Email yang sama ditolak dengan 409');
    await back();

    await fill([emailBudi, 'PasswordSalah123!']);
    await tap(find.widgetWithText(GradientButton, 'Login'));
    await waitFor(() => !auth().state.isLoading, 'password salah');
    expect(trace.records.last['status'], 401);
    await shot('04-login-gagal-401', 'Password salah ditolak dengan 401');
    await fill([emailBudi, password]);
    await tap(find.widgetWithText(GradientButton, 'Login'));
    await waitFor(
      () =>
          auth().state.isLoggedIn && find.byType(LoginPage).evaluate().isEmpty,
      'login benar',
    );
    expect(trace.records.last['status'], 200);
    await shot('05-login-200', 'Token tersimpan dan header menampilkan Budi');

    final titlePlain = 'Belajar REST API tanpa lampiran $run';
    await addForm();
    await fill([
      titlePlain,
      'Flutter mengambil data dari Laravel melalui ApiService dan Cubit.',
    ]);
    await tap(find.text('Terbitkan Post'));
    await waitFor(
      () =>
          !posts().state.isSaving &&
          find.byType(PostFormPage).evaluate().isEmpty,
      'tambah tanpa file',
    );
    expect(trace.records.last['status'], 201);
    await shot(
      '06-tambah-tanpa-lampiran-201',
      'Artikel tanpa lampiran berhasil ditambahkan',
    );

    final titleImage = 'Integrasi Flutter dan Laravel $run';
    await addForm();
    await fill([
      titleImage,
      'Lampiran gambar ini dikirim menggunakan MultipartRequest dan ditampilkan dari endpoint file.',
    ]);
    await tap(find.text('Pilih File'));
    await tester.pump(const Duration(milliseconds: 300));
    await shot(
      '07-pratinjau-lampiran',
      'Gambar fixture dipilih dan ditampilkan sebagai pratinjau',
    );
    await tap(find.text('Terbitkan Post'));
    await waitFor(
      () =>
          !posts().state.isSaving &&
          find.byType(PostFormPage).evaluate().isEmpty,
      'tambah gambar',
    );
    expect(trace.records.last['status'], 201);
    await openPost(titleImage);
    await shot(
      '08-detail-upload-201',
      'Lampiran tersimpan di Laravel dan tampil pada detail',
    );
    await back();

    await addForm();
    picked = oversize;
    await tap(find.text('Pilih File'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Ukuran file maksimal 5 MB'), findsOneWidget);
    await shot(
      '09-file-terlalu-besar',
      'File lebih dari 5 MB ditolak aplikasi sebelum request',
    );
    await back();
    picked = image;

    await openPost(titleImage);
    await tap(find.byIcon(Icons.edit_rounded));
    final updatedTitle = 'Integrasi Flutter dan Laravel diperbarui $run';
    await fill([
      updatedTitle,
      'Artikel diperbarui dengan POST dan field _method=PATCH.',
    ]);
    await tap(find.text('Ganti File'));
    await tap(find.text('Simpan Perubahan'));
    await waitFor(
      () =>
          !posts().state.isSaving &&
          find.byType(PostFormPage).evaluate().isEmpty,
      'ubah dan ganti file',
    );
    expect(trace.records.last['status'], 200);
    await shot(
      '10-ubah-dan-ganti-file-200',
      'Judul serta file berubah melalui method spoofing PATCH',
    );

    final withImage = posts().state.posts.firstWhere(
      (p) => p.title == updatedTitle,
    );
    final fileResponse = await trace.get(Uri.parse(withImage.fileUrl!));
    expect(fileResponse.statusCode, 200);
    expect(fileResponse.bodyBytes, await image.readAsBytes());
    await shot(
      '11-lampiran-endpoint-200',
      'Lampiran tersedia dari GET posts id file dengan respons 200',
    );
    await tap(find.byIcon(Icons.edit_rounded));
    await tap(find.byTooltip('Hapus lampiran'));
    await tap(find.text('Simpan Perubahan'));
    await waitFor(
      () =>
          !posts().state.isSaving &&
          find.byType(PostFormPage).evaluate().isEmpty,
      'hapus lampiran',
    );
    expect(
      posts().state.posts.firstWhere((p) => p.id == withImage.id).hasFile,
      false,
    );
    await shot(
      '12-hapus-lampiran-200',
      'Lampiran dihapus dengan remove_file sama dengan 1',
    );

    await tap(find.byIcon(Icons.delete_rounded));
    await shot(
      '13-dialog-hapus',
      'Dialog konfirmasi sebelum menghapus artikel',
    );
    await tap(find.text('Hapus').last);
    await waitFor(
      () =>
          !posts().state.isSaving &&
          find.byType(PostDetailPage).evaluate().isEmpty,
      'hapus artikel',
    );
    expect(trace.records.last['status'], 200);
    await shot(
      '14-hapus-artikel-200',
      'Artikel yang dihapus tidak lagi tampil di daftar',
    );

    await auth().logout();
    await api.register('Andi Pratama', emailAndi, password);
    await auth().login(emailAndi, password);
    await tester.pump(const Duration(milliseconds: 400));
    await openPost(titlePlain);
    expect(find.byIcon(Icons.edit_rounded), findsNothing);
    expect(find.byIcon(Icons.delete_rounded), findsNothing);
    await shot(
      '15-hak-akses-andi',
      'Andi membaca artikel Budi tanpa tombol ubah dan hapus',
    );
    final foreignPost = posts().state.posts.firstWhere(
      (p) => p.title == titlePlain,
    );
    expect(
      await posts().updatePost(
        foreignPost.id,
        'Perubahan tanpa izin',
        'Percobaan perubahan artikel pengguna lain.',
      ),
      false,
    );
    expect(trace.records.last['status'], 403);
    await tester.pump(const Duration(milliseconds: 400));
    await shot(
      '16-forbidden-403',
      'Laravel menolak perubahan artikel pengguna lain dengan 403',
    );
    await back();

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    final restoredApi = ApiService(client: trace);
    expect(await restoredApi.getToken(), isNotNull);
    await tester.pumpWidget(MyApp(api: restoredApi));
    await waitFor(
      () => !auth().state.isChecking && !posts().state.isLoading,
      'pemulihan sesi dari shared preferences',
    );
    expect(auth().state.user?.email, emailAndi);
    await shot(
      '17-sesi-token-dipulihkan',
      'Instansi aplikasi baru memulihkan token dan GET auth me 200',
    );

    await posts().createPost(
      '',
      'Judul kosong untuk memeriksa validasi Laravel.',
    );
    expect(trace.records.last['status'], 422);
    await tester.pump(const Duration(milliseconds: 400));
    await shot(
      '18-validasi-422',
      'Validasi Laravel dikembalikan ke SnackBar melalui Cubit',
    );
    await posts().loadPostDetail(999999999);
    expect(trace.records.last['status'], 404);
    await tester.pump(const Duration(milliseconds: 400));
    await shot(
      '19-data-tidak-ada-404',
      'Artikel yang tidak ditemukan menghasilkan 404',
    );

    await auth().logout();
    await tester.pump(const Duration(milliseconds: 400));
    expect(await api.getToken(), isNull);
    await shot(
      '20-logout',
      'Logout menghapus token dan mengembalikan header Tamu',
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await tester.pumpWidget(
      MyApp(api: ApiService(baseUrl: 'http://10.0.2.2:8999/api')),
    );
    await waitFor(
      () => find.text('Oops, gagal terhubung').evaluate().isNotEmpty,
      'server tidak tersedia',
    );
    await shot(
      '21-server-tidak-terhubung',
      'Server pada port uji 8999 tidak tersedia sehingga tombol Coba Lagi tampil',
    );

    // Leave a valid real token for a separate release-process restart check.
    await api.login(emailBudi, password);
    final retainedAttachment = await api.createPost(
      'Lampiran untuk demonstrasi Modul 11',
      'Artikel ini menyimpan lampiran untuk pemeriksaan pembuka file di Android.',
      file: UploadFile(
        name: 'lampiran_flutter.jpg',
        bytes: await image.readAsBytes(),
      ),
    );
    await api.login(emailAndi, password);

    binding.reportData = {
      ...?binding.reportData,
      'run_id': run,
      'email_budi': emailBudi,
      'email_andi': emailAndi,
      'api_base_url': ApiConfig.baseUrl,
      'retained_attachment_url': retainedAttachment.fileUrl,
      'prepared_persistence_email': emailAndi,
      'http_records': trace.records,
      'evidence': screenshots,
      'limitations': [
        'Native file picker selection is supplied by a test channel; actual files are read and uploaded to real Laravel.',
        'Persistence is checked with a new MyApp and ApiService instance; process restart can be checked separately with release APK.',
        'Offline uses a closed test port 8999 without stopping the active backend.',
        'GET attachment is verified with an actual 200 response; external browser UI is not driven in this test.',
      ],
    };
  }, timeout: const Timeout(Duration(minutes: 8)));
}
