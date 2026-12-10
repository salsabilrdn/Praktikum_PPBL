import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobfinder_mobile_707012400067/main.dart';
import 'package:jobfinder_mobile_707012400067/models/lamaran.dart';
import 'package:jobfinder_mobile_707012400067/models/lowongan.dart';
import 'package:jobfinder_mobile_707012400067/models/user.dart';
import 'package:jobfinder_mobile_707012400067/services/api_service.dart';
import 'package:jobfinder_mobile_707012400067/services/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestApi extends ApiService {
  _TestApi(super.storage);

  bool offline = false;
  int jobLoads = 0;
  int applicationLoads = 0;

  static const user = User(
    id: 1,
    name: 'Pelamar Uji',
    email: 'pelamar@example.com',
    role: 'pelamar',
  );

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    if (offline) throw const ApiException(0, 'Gagal terhubung ke server');
    return {'token': 'test-token', 'user': user.toJson()};
  }

  @override
  Future<User> me() async => user;

  @override
  Future<List<Lowongan>> getLowongan({String search = ''}) async {
    jobLoads++;
    return const [
      Lowongan(
        id: 7,
        posisi: 'Flutter Developer',
        perusahaan: 'PT Bandung',
        lokasiKerja: 'Soreang',
      ),
    ];
  }

  @override
  Future<List<Lamaran>> getLamaran() async {
    applicationLoads++;
    return [];
  }

  @override
  Future<void> logout() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _TestApi api;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    api = _TestApi(LocalStorage(await SharedPreferences.getInstance()));
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (_) async => ['wifi'],
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
      (_) async => null,
    );
  });

  testWidgets('Startup opens JobFinder login without contacting the server', (
    tester,
  ) async {
    await tester.pumpWidget(MyApp(api: api));
    await tester.pumpAndSettle();

    expect(find.text('JobFinder'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Flutter Demo Home Page'), findsNothing);
    expect(api.jobLoads, 0);
    expect(api.applicationLoads, 0);
  });

  testWidgets('Login loads dashboard data and logout returns to login', (
    tester,
  ) async {
    await tester.pumpWidget(MyApp(api: api));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'pelamar@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Pelamar Uji'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(api.jobLoads, 1);
    expect(api.applicationLoads, 1);
    expect(api.storage.getToken(), 'test-token');

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsOneWidget);
    expect(api.storage.getToken(), isNull);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('A saved session opens the dashboard and loads its data', (
    tester,
  ) async {
    await api.storage.saveSession('saved-token', _TestApi.user);
    await tester.pumpWidget(MyApp(api: api));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Pelamar Uji'), findsOneWidget);
    expect(find.text('Masuk'), findsNothing);
    expect(api.jobLoads, 1);
    expect(api.applicationLoads, 1);
  });

  testWidgets('An unreachable server keeps login open with a retry action', (
    tester,
  ) async {
    api.offline = true;
    await tester.pumpWidget(MyApp(api: api));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'pelamar@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Gagal terhubung ke server'), findsWidgets);
    expect(find.text('Coba Lagi'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(api.storage.getToken(), isNull);
  });
}
