import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/lamaran.dart';
import '../services/api_service.dart';

class LamaranState {
  final List<Lamaran> items;
  final bool loading, error, offline;
  final String? message;
  const LamaranState({this.items=const [], this.loading=false, this.error=false, this.offline=false, this.message});
}
class LamaranCubit extends Cubit<LamaranState> {
  final ApiService api;
  LamaranCubit(this.api):super(const LamaranState());
  int _generation=0;
  void clear(){_generation++;emit(const LamaranState());}
  Future<void> load({bool notify=false}) async {
    final token=api.storage.getToken();
    if(token==null){clear();return;}
    final generation=++_generation;
    emit(LamaranState(items:api.storage.getLamaran(),loading:true));
    try {
      final data=await api.getLamaran();
      if(generation!=_generation || token!=api.storage.getToken())return;
      await api.storage.saveLamaran(data);
      if(generation==_generation && token==api.storage.getToken())emit(LamaranState(items:data,message:notify?'Lamaran berhasil disinkronkan':null));
    } catch(e){if(generation==_generation && token==api.storage.getToken())emit(LamaranState(items:api.storage.getLamaran(),error:true,offline:e is ApiException && e.status==0,message:e.toString()));}
  }
  Future<bool> save({int? id,required int lowonganId,required String deskripsi,Uint8List? cv,String? namaCv,required bool online}) async {
    if(!online){emit(LamaranState(items:state.items,offline:true,error:true,message:'Perubahan hanya dapat dilakukan saat online'));return false;}
    final token=api.storage.getToken();
    if(token==null)return false;
    ++_generation;
    emit(LamaranState(items:state.items,loading:true));
    try {
      final item=await api.saveLamaran(id:id,lowonganId:lowonganId,deskripsi:deskripsi,cv:cv,namaCv:namaCv);
      if(token!=api.storage.getToken())return false;
      await api.storage.upsertLamaran(item);
      await load();
      if(token!=api.storage.getToken())return false;
      emit(LamaranState(items:state.items,offline:state.offline,message:id==null?'Lamaran berhasil dikirim':'Lamaran berhasil diubah'));
      return true;
    } catch(e){if(token==api.storage.getToken())emit(LamaranState(items:api.storage.getLamaran(),error:true,offline:e is ApiException && e.status==0,message:e is ApiException && e.status==0?'Perubahan hanya dapat dilakukan saat online':e.toString()));return false;}
  }
  Future<void> delete(int id,{required bool online}) async {
    if(!online){emit(LamaranState(items:state.items,offline:true,error:true,message:'Perubahan hanya dapat dilakukan saat online'));return;}
    final token=api.storage.getToken();if(token==null)return;
    ++_generation;
    emit(LamaranState(items:state.items,loading:true));
    try {await api.deleteLamaran(id);if(token!=api.storage.getToken())return;await api.storage.deleteLamaran(id);await load();if(token==api.storage.getToken())emit(LamaranState(items:state.items,offline:state.offline,message:'Lamaran berhasil dihapus'));}
    catch(e){if(token==api.storage.getToken())emit(LamaranState(items:api.storage.getLamaran(),error:true,offline:e is ApiException && e.status==0,message:e is ApiException && e.status==0?'Perubahan hanya dapat dilakukan saat online':e.toString()));}
  }
}
