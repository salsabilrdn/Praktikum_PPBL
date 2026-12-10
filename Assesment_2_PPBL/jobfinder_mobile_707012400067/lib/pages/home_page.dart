import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/lowongan_cubit.dart';
import '../cubits/lamaran_cubit.dart';
import '../cubits/connectivity_cubit.dart';
import '../cubits/theme_cubit.dart';
import 'lowongan_page.dart';
import 'lamaran_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState()=>_HomePageState();
}
class _HomePageState extends State<HomePage>{
  int index=0;
  Future<void> sync() async {final jobs=context.read<LowonganCubit>();final apps=context.read<LamaranCubit>();await Future.wait([jobs.load(notify:true),apps.load()]);}
  Widget metric(String label,int value,IconData icon){final theme=Theme.of(context);return Expanded(child:Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:theme.colorScheme.primary),const SizedBox(height:14),Text('$value',style:theme.textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.bold)),Text(label,style:theme.textTheme.bodyMedium)]))));}
  @override Widget build(BuildContext context){
    final user=context.watch<AuthCubit>().state.user;
    if(user==null)return const SizedBox.shrink();
    final jobs=context.watch<LowonganCubit>().state;
    final apps=context.watch<LamaranCubit>().state;
    final online=context.watch<ConnectivityCubit>().state&&!jobs.offline&&!apps.offline;
    final last=context.read<LowonganCubit>().api.storage.getLastSync();
    final theme=Theme.of(context);final colors=theme.colorScheme;
    return Scaffold(
      appBar:AppBar(title:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('JobFinder',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),Text('Portal Lowongan Kerja Kabupaten Bandung',style:TextStyle(fontSize:11),maxLines:1,overflow:TextOverflow.ellipsis)]),actions:[IconButton(tooltip:'Sinkronkan',onPressed:sync,icon:const Icon(Icons.sync)),IconButton(tooltip:'Ganti tema',onPressed:()=>context.read<ThemeCubit>().toggle(),icon:Icon(context.watch<ThemeCubit>().state==ThemeMode.dark?Icons.light_mode_outlined:Icons.dark_mode_outlined))]),
      body:SafeArea(child:Column(children:[Container(width:double.infinity,color:online?colors.secondaryContainer:colors.errorContainer,padding:const EdgeInsets.symmetric(horizontal:16,vertical:9),child:Row(children:[Icon(online?Icons.wifi:Icons.wifi_off,size:18,color:online?colors.onSecondaryContainer:colors.onErrorContainer),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(online?'Online • Jaringan aktif':'Mode Offline – menampilkan data tersimpan',style:const TextStyle(fontWeight:FontWeight.w600,fontSize:12)),Text('Sinkron terakhir: ${last?.replaceFirst('T',' ').split('.').first??'Belum ada'}',style:const TextStyle(fontSize:11))]))])),
        Expanded(child:IndexedStack(index:index,children:[
          RefreshIndicator(onRefresh:sync,child:ListView(physics:const AlwaysScrollableScrollPhysics(),padding:const EdgeInsets.all(18),children:[
            Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:AppTheme.brandGradient),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.work_history_outlined,size:34,color:Colors.white),const SizedBox(height:18),Text('Halo, ${user.name}',style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.bold)),const SizedBox(height:8),Text(user.isAdmin?'Kelola peluang kerja dan pantau lamaran masuk.':'Temukan peluang karier dan pantau lamaranmu.',style:const TextStyle(color:AppTheme.onBrand)),const SizedBox(height:16),Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:7),decoration:BoxDecoration(color:Colors.white24,borderRadius:BorderRadius.circular(20)),child:Text(user.isAdmin?'Administrator':'Pelamar',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w600)))])),
            const SizedBox(height:24),Text('Ringkasan',style:theme.textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold)),const SizedBox(height:10),Row(children:[metric('Lowongan',jobs.items.length,Icons.work_outline),const SizedBox(width:12),metric(user.isAdmin?'Lamaran masuk':'Lamaran saya',apps.items.length,Icons.description_outlined)]),
            const SizedBox(height:12),Row(children:[Expanded(child:Text(user.isAdmin?'Lamaran terbaru':'Lamaran saya',style:theme.textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold))),TextButton(onPressed:()=>setState(()=>index=2),child:const Text('Lihat semua'))]),if(apps.loading||jobs.loading)const LinearProgressIndicator(),if(apps.items.isEmpty&&!apps.loading)const Card(child:Padding(padding:EdgeInsets.all(24),child:Column(children:[Icon(Icons.inbox_outlined,size:36),SizedBox(height:10),Text('Belum ada lamaran')]))),for(final a in apps.items.take(5))Card(child:ListTile(contentPadding:const EdgeInsets.all(12),leading:CircleAvatar(backgroundColor:colors.primaryContainer,child:Icon(Icons.description_outlined,color:colors.onPrimaryContainer)),title:Text(a.lowongan?.posisi??'Lowongan #${a.lowonganId}',style:const TextStyle(fontWeight:FontWeight.w600)),subtitle:Text('${user.isAdmin?'${a.user?.name??''}\n':''}${a.deskripsiLamaran}',maxLines:3,overflow:TextOverflow.ellipsis)))
          ])),
          const LowonganPage(),const LamaranPage(),
          ListView(padding:const EdgeInsets.all(20),children:[Card(child:Padding(padding:const EdgeInsets.all(24),child:Column(children:[CircleAvatar(radius:42,backgroundColor:colors.primaryContainer,child:Icon(Icons.person_outline,size:46,color:colors.onPrimaryContainer)),const SizedBox(height:16),Text(user.name,style:theme.textTheme.headlineSmall,textAlign:TextAlign.center),Text(user.email),const SizedBox(height:8),Chip(label:Text(user.role))]))),Card(child:SwitchListTile(title:const Text('Mode gelap'),secondary:const Icon(Icons.dark_mode_outlined),value:context.watch<ThemeCubit>().state==ThemeMode.dark,onChanged:(_)=>context.read<ThemeCubit>().toggle())),const SizedBox(height:12),FilledButton.icon(onPressed:context.watch<AuthCubit>().state.loading?null:()=>context.read<AuthCubit>().logout(),icon:const Icon(Icons.logout),label:const Text('Keluar akun'))])
        ]))])),
      bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(i)=>setState(()=>index=i),destinations:const [NavigationDestination(icon:Icon(Icons.dashboard_outlined),selectedIcon:Icon(Icons.dashboard),label:'Dashboard'),NavigationDestination(icon:Icon(Icons.work_outline),selectedIcon:Icon(Icons.work),label:'Lowongan'),NavigationDestination(icon:Icon(Icons.description_outlined),selectedIcon:Icon(Icons.description),label:'Lamaran'),NavigationDestination(icon:Icon(Icons.person_outline),selectedIcon:Icon(Icons.person),label:'Profil')])
    );
  }
}
