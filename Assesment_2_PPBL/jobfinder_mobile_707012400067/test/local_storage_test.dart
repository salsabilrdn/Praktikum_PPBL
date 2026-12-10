import 'package:flutter_test/flutter_test.dart';
import 'package:jobfinder_mobile_707012400067/models/lamaran.dart';
import 'package:jobfinder_mobile_707012400067/models/lowongan.dart';
import 'package:jobfinder_mobile_707012400067/models/user.dart';
import 'package:jobfinder_mobile_707012400067/services/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late LocalStorage storage;

  const userJson = {
    'id': 1,
    'name': 'Admin JobFinder',
    'email': 'admin@example.com',
    'role': 'admin',
  };
  const lowonganJson = {
    'id': '7',
    'posisi': 'Flutter Developer',
    'perusahaan': 'PT Bandung',
    'lokasi_kerja': 'Kabupaten Bandung',
    'deskripsi': 'Mengembangkan aplikasi mobile',
    'gaji': '5000000.00',
    'created_at': '2026-12-10T08:00:00Z',
  };

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = LocalStorage(await SharedPreferences.getInstance());
  });

  test('Session restores the user and preserves role permissions', () async {
    await storage.saveSession('test-token', User.fromJson(userJson));

    final restored = storage.getUser()!;
    expect(storage.getToken(), 'test-token');
    expect(restored.id, 1);
    expect(restored.name, 'Admin JobFinder');
    expect(restored.email, 'admin@example.com');
    expect(restored.isAdmin, isTrue);
    expect(User.fromJson({...userJson, 'role': 'pelamar'}).isAdmin, isFalse);

    await storage.clearSession();
    expect(storage.getToken(), isNull);
    expect(storage.getUser(), isNull);
  });

  test('Job cache supports API numbers and optional job details', () async {
    await storage.saveLowongan([Lowongan.fromJson(lowonganJson)]);

    final restored = storage.getLowongan().single;
    expect(restored.id, 7);
    expect(restored.posisi, 'Flutter Developer');
    expect(restored.perusahaan, 'PT Bandung');
    expect(restored.lokasiKerja, 'Kabupaten Bandung');
    expect(restored.gaji, 5000000);
    expect(restored.createdAt, '2026-12-10T08:00:00Z');

    await storage.upsertLowongan(
      Lowongan.fromJson({
        ...lowonganJson,
        'gaji': null,
        'deskripsi': null,
        'created_at': null,
      }),
    );
    final updated = storage.getLowongan().single;
    expect(updated.gaji, isNull);
    expect(updated.deskripsi, isNull);
    expect(updated.createdAt, isNull);

    await storage.deleteLowongan(7);
    expect(storage.getLowongan(), isEmpty);
  });

  test('Application cache preserves nested job and applicant data', () async {
    final application = Lamaran.fromJson({
      'id': 3,
      'lowongan_id': '7',
      'user_id': '1',
      'deskripsi_lamaran': 'Saya tertarik melamar posisi ini',
      'nama_cv': 'cv.pdf',
      'cv': 'cv/cv.pdf',
      'created_at': '2026-12-10T09:00:00Z',
      'lowongan': lowonganJson,
      'user': userJson,
    });
    await storage.saveLamaran([application]);

    final restored = storage.getLamaran().single;
    expect(restored.id, 3);
    expect(restored.lowonganId, 7);
    expect(restored.userId, 1);
    expect(restored.deskripsiLamaran, 'Saya tertarik melamar posisi ini');
    expect(restored.namaCv, 'cv.pdf');
    expect(restored.cv, 'cv/cv.pdf');
    expect(restored.createdAt, '2026-12-10T09:00:00Z');
    expect(restored.lowongan?.posisi, 'Flutter Developer');
    expect(restored.user?.name, 'Admin JobFinder');

    await storage.upsertLamaran(
      Lamaran.fromJson({
        'id': 3,
        'lowongan_id': 7,
        'deskripsi_lamaran': 'Lamaran diperbarui',
      }),
    );
    final updated = storage.getLamaran().single;
    expect(updated.deskripsiLamaran, 'Lamaran diperbarui');
    expect(updated.namaCv, isNull);
    expect(updated.lowongan, isNull);
    expect(updated.user, isNull);

    await storage.clearSession();
    expect(storage.getLamaran(), isEmpty);
  });
}
