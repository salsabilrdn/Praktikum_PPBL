import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/user.dart';
import '../services/api_service.dart';
class AuthState {
  final User? user;
  final bool checking, loading, error;
  final String? message;
  const AuthState({this.user,this.checking=false,this.loading=false,this.error=false,this.message});
}
class AuthCubit extends Cubit<AuthState> {
  final ApiService api;
  AuthCubit(this.api):super(const AuthState(checking:true)){api.onUnauthorized=expire;}
  Future<void> checkLogin() async {
    final user=api.storage.getUser();
    if(user==null || api.storage.getToken()==null){emit(const AuthState());return;}
    emit(AuthState(user:user));
    try{final fresh=await api.me(); final token=api.storage.getToken(); if(token!=null){await api.storage.saveSession(token,fresh);emit(AuthState(user:fresh));}} on ApiException catch(e){if(e.status!=401 && state.user!=null) emit(AuthState(user:state.user,message:e.message,error:true));} catch (_) {}
  }
  Future<void> _authenticate(Future<Map<String,dynamic>> Function() action) async {
    emit(const AuthState(loading:true));
    try{final j=await action();final user=User.fromJson(Map<String,dynamic>.from(j['user']));await api.storage.saveSession(j['token'] as String,user);emit(AuthState(user:user,message:'Berhasil masuk'));} catch(e){emit(AuthState(error:true,message:e.toString()));}
  }
  Future<void> login(String email,String password)=>_authenticate(()=>api.login(email,password));
  Future<void> register(String name,String email,String password,String confirm)=>_authenticate(()=>api.register(name,email,password,confirm));
  Future<void> expire() async {await api.storage.clearSession();emit(const AuthState(error:true,message:'Sesi login habis, silakan login ulang'));}
  Future<void> logout() async {final user=state.user;emit(AuthState(user:user,loading:true));try{await api.logout();}catch(_){} finally{await api.storage.clearSession();emit(const AuthState(message:'Berhasil logout dari perangkat'));}}
}
