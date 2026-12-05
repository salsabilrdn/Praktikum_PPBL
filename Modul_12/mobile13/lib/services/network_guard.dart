import 'package:connectivity_plus/connectivity_plus.dart';

// Link jaringan bukan bukti server aktif: error HTTP tetap ditangani ApiService.
Future<bool> hasNetwork() async => (await Connectivity().checkConnectivity())
    .any((value) => value != ConnectivityResult.none);
