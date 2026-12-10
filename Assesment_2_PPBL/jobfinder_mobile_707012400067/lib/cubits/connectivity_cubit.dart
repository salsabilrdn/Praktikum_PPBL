import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
class ConnectivityCubit extends Cubit<bool>{
  final Connectivity _connectivity=Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  ConnectivityCubit():super(true);
  Future<void> start() async { _subscription=_connectivity.onConnectivityChanged.listen(_update);_update(await _connectivity.checkConnectivity()); }
  void _update(List<ConnectivityResult> values){if(!isClosed)emit(values.any((v)=>v!=ConnectivityResult.none));}
  @override Future<void> close() async {await _subscription?.cancel();return super.close();}
}
