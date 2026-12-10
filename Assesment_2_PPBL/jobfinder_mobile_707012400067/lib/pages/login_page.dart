import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import 'register_page.dart';
class LoginPage extends StatefulWidget{const LoginPage({super.key});@override State<LoginPage> createState()=>_LoginPageState();}
class _LoginPageState extends State<LoginPage>{
  final email=TextEditingController(),password=TextEditingController();bool hidden=true;
  @override void dispose(){email.dispose();password.dispose();super.dispose();}
  @override Widget build(BuildContext context){final auth=context.watch<AuthCubit>().state;final theme=Theme.of(context);
    void login()=>context.read<AuthCubit>().login(email.text.trim(),password.text);
    return Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Container(padding:const EdgeInsets.all(26),decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:AppTheme.brandGradient),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.work_outline,color:Colors.white,size:44),SizedBox(height:18),Text('JobFinder',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:32)),SizedBox(height:8),Text('Portal Lowongan Kerja\nKabupaten Bandung',style:TextStyle(color:AppTheme.onBrand,fontSize:16))])),const SizedBox(height:26),Text('Selamat datang',style:theme.textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),const SizedBox(height:6),Text('Masuk untuk melanjutkan ke akunmu.',style:TextStyle(color:theme.colorScheme.onSurfaceVariant)),const SizedBox(height:22),TextField(controller:email,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'Email',prefixIcon:Icon(Icons.email_outlined))),const SizedBox(height:14),TextField(controller:password,obscureText:hidden,onSubmitted:(_){if(!auth.loading)login();},decoration:InputDecoration(labelText:'Password',prefixIcon:const Icon(Icons.lock_outline),suffixIcon:IconButton(onPressed:()=>setState(()=>hidden=!hidden),icon:Icon(hidden?Icons.visibility_outlined:Icons.visibility_off_outlined)))),const SizedBox(height:20),FilledButton(onPressed:auth.loading?null:login,child:auth.loading?const SizedBox(width:20,height:20,child:CircularProgressIndicator(strokeWidth:2)):const Text('Masuk')),const SizedBox(height:8),TextButton(onPressed:auth.loading?null:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const RegisterPage())),child:const Text('Belum punya akun? Daftar sebagai pelamar')),if(auth.error&&auth.message!=null)...[Text(auth.message!,style:TextStyle(color:theme.colorScheme.error)),if(auth.message=='Gagal terhubung ke server')TextButton(onPressed:login,child:const Text('Coba Lagi'))]
    ]))))));
  }
}
