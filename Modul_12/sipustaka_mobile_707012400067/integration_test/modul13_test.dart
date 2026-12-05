import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:sipustaka_mobile_707012400067/main.dart' as app;
import 'package:sipustaka_mobile_707012400067/services/api_service.dart';
import 'package:sipustaka_mobile_707012400067/services/local_db.dart';
import 'package:sipustaka_mobile_707012400067/cubits/auth_cubit.dart';
import 'package:sipustaka_mobile_707012400067/cubits/theme_cubit.dart';
import 'package:sipustaka_mobile_707012400067/pages/home_page.dart';
import 'package:sipustaka_mobile_707012400067/pages/login_page.dart';
import 'package:sipustaka_mobile_707012400067/pages/register_page.dart';
import 'package:sipustaka_mobile_707012400067/cubits/book_cubit.dart';
import 'package:sipustaka_mobile_707012400067/cubits/loan_cubit.dart';
import 'package:sipustaka_mobile_707012400067/models/upload_file.dart';
import 'package:sipustaka_mobile_707012400067/pages/book_detail_page.dart';
import 'package:sipustaka_mobile_707012400067/pages/book_form_page.dart';
import 'package:sipustaka_mobile_707012400067/pages/loans_page.dart';

const email = 'salsabila.modul13@example.com';
const password = 'Praktikum13!';
const host = 'http://127.0.0.1:8015';
const project = 'sipustaka_mobile_707012400067';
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
    try {
      await action();
      return -1;
    } on ApiException catch (e) {
      return e.statusCode;
    }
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
  testWidgets(
    'SiPustaka nyata: pink, API, SQLite, cache per user, offline dan tema',
    (tester) async {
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
      await expectApi(() => api.register('Salsabila', email, password), 422);
      await expectApi(() => api.login(email, 'salah123'), 401);
      await loginUi();
      final auth = ctx.read<AuthCubit>();
      final books = ctx.read<BookCubit>();
      final loans = ctx.read<LoanCubit>();
      expect(await real(() => db.getToken()), isNotNull);
      await stage('04-login-berhasil');
      await push(const BookFormPage());
      await stage('05-form-buku');
      await home();
      final fields = {
        'judul': 'Pemrograman Flutter',
        'penulis': 'Salsabila',
        'penerbit': 'Praktikum PPBL',
        'tahun_terbit': '2026',
        'stok': '10',
      };
      final image = await fixture('cover-flutter.png');
      expect(
        await real(
          () =>
              books.save(fields, cover: UploadFile('cover-flutter.png', image)),
        ),
        isTrue,
      );
      var book = books.state.selected!;
      await stage('06-tambah-buku');
      await push(BookDetailPage(id: book.id));
      await stage('07-detail-buku');
      await home();
      final replacement = await fixture('cover-sqlite.png');
      expect(
        await real(
          () => books.save(
            {...fields, 'judul': 'Flutter dan SQLite', 'stok': '12'},
            id: book.id,
            cover: UploadFile('cover-sqlite.png', replacement),
          ),
        ),
        isTrue,
      );
      book = books.state.selected!;
      await push(BookDetailPage(id: book.id));
      await stage('08-ubah-sampul');
      await home();
      await expectApi(() => api.saveBook({...fields, 'judul': ''}), 422);
      await expectApi(
        () => api.saveBook(
          fields,
          cover: UploadFile('catatan.txt', Uint8List.fromList([65, 66])),
        ),
        422,
      );
      await expectApi(
        () => api.saveBook(
          fields,
          cover: UploadFile('terlalu-besar.png', Uint8List(3 * 1024 * 1024)),
        ),
        422,
      );
      expect(
        UploadFile('catatan.txt', Uint8List(1)).validationError,
        isNotNull,
      );
      expect(
        UploadFile('besar.png', Uint8List(3 * 1024 * 1024)).validationError,
        isNotNull,
      );
      final today = DateTime.now().toIso8601String().split('T').first;
      expect(
        await real(
          () => loans.create({
            'book_id': book.id,
            'tanggal_pinjam': today,
            'status': 'Dipinjam',
          }),
        ),
        isTrue,
      );
      await real(() => loans.loadLoans());
      expect(loans.state.loans, isNotEmpty);
      var loan = loans.state.loans.first;
      await push(const LoansPage());
      await stage('09-peminjaman-salsabila');
      await home();
      final owner = (await real(() => db.getSessionUser()))!;
      await real(() => auth.logout());
      await real(() => auth.login('aisyah.modul13@example.com', password));
      await settle();
      await real(() => loans.loadLoans());
      expect(loans.state.loans, isEmpty);
      await expectApi(() => api.loan(loan.id), 403);
      await expectApi(
        () => api.updateLoan(loan.id, {'status': 'Dikembalikan'}),
        403,
      );
      await push(const LoansPage());
      await stage('10-aisyah-data-terpisah');
      await home();
      await real(() => auth.logout());
      await real(() => auth.login(email, password));
      await settle();
      await real(() => loans.loadLoans());
      expect(loans.state.loans.first.userId, owner.id);
      expect(
        await real(
          () => loans.update(loan.id, {
            'status': 'Dikembalikan',
            'tanggal_kembali': today,
          }),
        ),
        isTrue,
      );
      await push(const LoansPage());
      await stage('11-pengembalian');
      await home();
      await expectApi(() => api.book(2147483000), 404);
      await real(() => books.syncBooks());
      await real(() => loans.loadLoans());
      await stage('12-online-cache');
      final count = (await real(() => db.getBooks())).length;
      try {
        await control('offline');
        await real(() => books.loadBooks());
        await real(() => loans.loadLoans());
        expect(books.state.isOffline, isTrue);
        expect(books.state.books.length, count);
        expect(loans.state.loans, isNotEmpty);
        final cached = AuthCubit(api);
        await real(() => cached.checkLogin());
        expect(cached.state.user?.name, 'Salsabila');
        await cached.close();
        expect(await real(() => books.save(fields)), isFalse);
        await stage('13-offline-katalog');
        await push(const LoansPage());
        await stage('14-offline-peminjaman');
        await home();
        await real(() => ctx.read<ThemeCubit>().toggleTheme());
        expect(await real(() => ThemeCubit.loadSavedTheme(db)), ThemeMode.dark);
        await stage('15-dark-pink-offline');
      } finally {
        await control('online');
      }
      await real(() => Future<void>.delayed(const Duration(seconds: 3)));
      await settle();
      expect(books.state.isOffline, isFalse);
      await stage('16-online-otomatis');
      expect(await real(() => loans.delete(loan.id)), isTrue);
      expect(
        (await real(() => db.getLoans(owner.id))).where((l) => l.id == loan.id),
        isEmpty,
      );
      // Satu peminjaman dipertahankan untuk demonstrasi laporan.
      expect(
        await real(
          () => loans.create({
            'book_id': book.id,
            'tanggal_pinjam': today,
            'status': 'Dipinjam',
          }),
        ),
        isTrue,
      );
      expect(
        await real(() => books.save({...fields, 'judul': 'Buku Uji Hapus'})),
        isTrue,
      );
      final remove = books.state.selected!.id;
      expect(await real(() => books.delete(remove)), isTrue);
      expect(await real(() => db.getBook(remove)), isNull);
      await stage('17-crud-hapus');
      await real(() => auth.logout());
      expect(await real(() => db.getToken()), isNull);
      await stage('18-logout');
      await real(() => auth.login(email, password));
      await settle();
      await real(() => ctx.read<ThemeCubit>().toggleTheme());
      await real(() => books.syncBooks());
      await stage('19-hasil-akhir');
      debugPrint('SEMUA SKENARIO SIPUSTAKA LULUS');
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
}
