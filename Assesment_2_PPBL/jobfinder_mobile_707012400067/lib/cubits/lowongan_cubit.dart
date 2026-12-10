import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/lowongan.dart';
import '../services/api_service.dart';
class LowonganState {
  final List<Lowongan> items;
  final bool loading, offline, error;
  final String? message;
  const LowonganState({this.items=const [],this.loading=false,this.offline=false,this.error=false,this.message});
}
class LowonganCubit extends Cubit<LowonganState> {
  final ApiService api;
  LowonganCubit(this.api):super(const LowonganState());
  Future<void> load({bool notify=false}) async {
    emit(LowonganState(items:api.storage.getLowongan(),loading:true));
    try{final data=await api.getLowongan();await api.storage.saveLowongan(data);await api.storage.saveLastSync();emit(LowonganState(items:data,message:notify?'Data berhasil disinkronkan':null));}
    catch(e){emit(LowonganState(items:api.storage.getLowongan(),offline:e is ApiException && e.status==0,error:true,message:e.toString()));}
  }
  Future<Lowongan> detail(Lowongan item) async {try{return await api.detailLowongan(item.id);} on ApiException catch(e){if(e.status==0)return item;rethrow;}}
  Future<bool> save(Map<String,dynamic> data,{int? id}) async {
    final old=state.items;emit(LowonganState(items:old,loading:true,offline:state.offline));
    try{final item=await api.saveLowongan(data,id:id);await api.storage.upsertLowongan(item);await load();emit(LowonganState(items:state.items,offline:state.offline,message:'Lowongan berhasil disimpan'));return true;}
    catch(e){emit(LowonganState(items:old,offline:e is ApiException && e.status==0,error:true,message:e.toString()));return false;}
  }
  Future<void> delete(int id) async {final old=state.items;emit(LowonganState(items:old,loading:true,offline:state.offline));try{await api.deleteLowongan(id);await api.storage.deleteLowongan(id);await load();emit(LowonganState(items:state.items,offline:state.offline,message:'Lowongan berhasil dihapus'));}catch(e){emit(LowonganState(items:old,offline:e is ApiException && e.status==0,error:true,message:e.toString()));}}
}
