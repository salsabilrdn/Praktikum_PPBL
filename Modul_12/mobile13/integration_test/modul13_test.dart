import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:mobile13/main.dart' as app;
import 'package:mobile13/services/api_service.dart';
import 'package:mobile13/services/local_db.dart';
import 'package:mobile13/cubits/auth_cubit.dart';
import 'package:mobile13/cubits/theme_cubit.dart';
import 'package:mobile13/pages/home_page.dart';
import 'package:mobile13/pages/login_page.dart';
import 'package:mobile13/pages/register_page.dart';
import 'package:mobile13/cubits/post_cubit.dart';
import 'package:mobile13/models/upload_file.dart';
import 'package:mobile13/pages/post_detail_page.dart';
import 'package:mobile13/pages/post_form_page.dart';

const email = 'salsabila.modul13@example.com';
const password = 'Praktikum13!';
const host = 'http://127.0.0.1:8015';
const project = 'mobile13';
late WidgetTester t;
BuildContext get ctx => t.element(find.byType(HomePage, skipOffstage: false));
Future<T> real<T>(Future<T> Function() action) async =>
    (await t.runAsync(action)) as T;
Future<void> settle() async {
  await t.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 30),
  );
  final error = t.takeException();
  if (error != null) throw error;
}

Future<void> stage(String name) async {
  await settle();
  await real(
    () => http.post(
      Uri.parse('$host/stage'),
      body: jsonEncode({'project': project, 'name': name}),
    ),
  );
  debugPrint('BUKTI: $name');
}

Future<void> control(String mode) async {
  await real(() => http.post(Uri.parse('$host/control/$mode')));
  await real(() => Future<void>.delayed(const Duration(seconds: 3)));
  await settle();
}

Future<void> push(Widget page) async {
  Navigator.of(ctx).push(MaterialPageRoute<void>(builder: (_) => page));
  await settle();
}

Future<void> home() async {
  Navigator.of(ctx).popUntil((route) => route.isFirst);
  await settle();
}

Future<Uint8List> fixture(String name) async =>
    (await real(() => http.get(Uri.parse('$host/fixture/$name')))).bodyBytes;
Future<void> expectApi(Future<dynamic> Function() action, int code) async {
  final actual = await real(() async {
    try { await action(); return -1; }
    on ApiException catch (e) { return e.statusCode; }
  });
  expect(actual, code);
  debugPrint('HTTP $code terverifikasi');
}
Future<void> loginUi() async {
  await push(const LoginPage());
  await t.enterText(find.byType(TextField).at(0), email);
  await t.enterText(find.byType(TextField).at(1), password);
  FocusManager.instance.primaryFocus?.unfocus();
  await settle();
  await stage('02-login-form');
  await real(() => ctx.read<AuthCubit>().login(email, password));
  await home();
  expect(ctx.read<AuthCubit>().state.user?.name, 'Salsabila');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Blog nyata: Laravel, SQLite, offline, sinkronisasi dan tema', (
    tester,
  ) async {
    t = tester;
    final db = LocalDb.instance;
    final api = ApiService(db: db);
    await real(() => db.clearSession());
    await app.main();
    await settle();
    await stage('01-home-tamu');
    await push(const RegisterPage());
    await stage('03-register');
    await home();
    final unique =
        'aisyah.uji${DateTime.now().millisecondsSinceEpoch}@example.com';
    await real(() => api.register('Aisyah', unique, password));
    await expectApi(() => api.register('Salsabila', email, password), 409);
    await expectApi(() => api.login(email, 'salah123'), 401);
    await loginUi();
    final auth = ctx.read<AuthCubit>();
    final posts = ctx.read<PostCubit>();
    expect(await real(() => db.getToken()), isNotNull);
    await stage('04-login-berhasil');
    await push(const PostFormPage());
    await stage('05-form-post');
    await home();
    expect(
      await real(
        () => posts.createPost(
          'Belajar API dan SQLite',
          'Catatan praktikum Modul 13 oleh Salsabila. Data disimpan di Laravel dan dicache di SQLite.',
        ),
      ),
      isTrue,
    );
    var post = posts.state.posts.first;
    await stage('06-post-tanpa-file');
    final image = await fixture('cover-flutter.png');
    expect(
      await real(
        () => posts.createPost(
          'Flutter Offline First',
          'Salsabila mempelajari cache SQLite, sinkronisasi otomatis, dan tema aplikasi.',
          file: UploadFile(name: 'cover-flutter.png', bytes: image),
        ),
      ),
      isTrue,
    );
    var picture = posts.state.posts.first;
    await push(PostDetailPage(post: picture));
    await stage('07-detail-gambar');
    await home();
    final text = await fixture('catatan.txt');
    expect(
      await real(
        () => posts.createPost(
          'Lampiran Materi Praktikum',
          'Dokumen catatan praktikum API dan SQLite.',
          file: UploadFile(name: 'catatan.txt', bytes: text),
        ),
      ),
      isTrue,
    );
    await push(PostDetailPage(post: posts.state.posts.first));
    await stage('08-detail-dokumen');
    await home();
    final replacement = await fixture('cover-sqlite.png');
    expect(
      await real(
        () => posts.updatePost(
          picture.id,
          'Flutter dan SQLite — Diperbarui',
          'Isi artikel dan gambar berhasil diperbarui.',
          file: UploadFile(name: 'cover-sqlite.png', bytes: replacement),
        ),
      ),
      isTrue,
    );
    picture = posts.state.posts.firstWhere((p) => p.id == picture.id);
    await push(PostDetailPage(post: picture));
    await stage('09-ubah-lampiran');
    await home();
    expect(
      await real(
        () => posts.updatePost(
          post.id,
          'Post Tanpa Lampiran — Diperbarui',
          'Pembaruan teks tanpa lampiran.',
        ),
      ),
      isTrue,
    );
    expect(
      await real(
        () => posts.updatePost(
          picture.id,
          picture.title,
          picture.content,
          removeFile: true,
        ),
      ),
      isTrue,
    );
    expect(
      posts.state.posts.firstWhere((p) => p.id == picture.id).hasFile,
      isFalse,
    );
    await stage('10-hapus-lampiran');
    await expectApi(() => api.getPost(2147483000), 404);
    await expectApi(() => api.createPost('', ''), 422);
    await expectApi(
      () => api.createPost(
        'File terlalu besar',
        'Validasi server',
        file: UploadFile(
          name: 'terlalu-besar.png',
          bytes: Uint8List(6 * 1024 * 1024),
        ),
      ),
      422,
    );
    final owner = await real(() => db.getToken());
    await real(() => api.login('aisyah.modul13@example.com', password));
    await expectApi(
      () => api.updatePost(post.id, 'Tidak diizinkan', 'Akses silang'),
      403,
    );
    await real(() => auth.checkLogin());
    await push(PostDetailPage(post: post));
    await stage('11-aisyah-bukan-pemilik');
    await home();
    await real(() => auth.login(email, password));
    expect(await real(() => db.getToken()), isNot(owner));
    await real(() => posts.syncPosts());
    await stage('12-online-cache');
    final count = (await real(() => db.getPosts())).length;
    expect(count, greaterThan(0));
    try {
      await control('offline');
      await real(() => posts.loadPosts());
      expect(posts.state.isOffline, isTrue);
      expect(posts.state.posts.length, count);
      final restored = AuthCubit(api);
      await real(() => restored.checkLogin());
      expect(restored.state.user?.name, 'Salsabila');
      await restored.close();
      expect(
        await real(
          () => posts.createPost(
            'Tidak boleh tersimpan offline',
            'Tidak ada antrean perubahan offline',
          ),
        ),
        isFalse,
      );
      await stage('13-offline-cache');
      await real(() => ctx.read<ThemeCubit>().toggleTheme());
      expect(await real(() => ThemeCubit.loadSavedTheme(db)), ThemeMode.dark);
      await stage('14-dark-offline');
    } finally {
      await control('online');
    }
    await real(() => Future<void>.delayed(const Duration(seconds: 3)));
    await settle();
    expect(posts.state.isOffline, isFalse);
    await stage('15-online-otomatis');
    expect(await real(() => posts.deletePost(post.id)), isTrue);
    expect(await real(() => db.getPost(post.id)), isNull);
    await stage('16-hapus-post');
    await real(() => auth.logout());
    expect(await real(() => db.getToken()), isNull);
    await stage('17-logout');
    await real(() => auth.login(email, password));
    await real(() => ctx.read<ThemeCubit>().toggleTheme());
    await real(() => posts.syncPosts());
    await stage('18-hasil-akhir');
    debugPrint('SEMUA SKENARIO BLOG LULUS');
  }, timeout: const Timeout(Duration(minutes: 15)));
}
