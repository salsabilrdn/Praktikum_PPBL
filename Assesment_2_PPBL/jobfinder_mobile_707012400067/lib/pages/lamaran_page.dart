import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/api_config.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/lamaran_cubit.dart';
import '../cubits/connectivity_cubit.dart';
import '../models/lamaran.dart';
import '../widgets/helpers.dart';
import 'lamaran_form_page.dart';

class LamaranPage extends StatelessWidget {
  const LamaranPage({super.key});
  Future<void> openCv(String url) async {
    try {
      final uri=Uri.parse('${ApiConfig.baseUrl}/').resolve(url);
      if(!['http','https'].contains(uri.scheme)||!await launchUrl(uri,mode:LaunchMode.externalApplication)){showMessage('CV tidak dapat dibuka',error:true);}
    }catch(e){showMessage('CV tidak dapat dibuka: $e',error:true);}
  }
  @override Widget build(BuildContext context){
    final user=context.watch<AuthCubit>().state.user;
    final state=context.watch<LamaranCubit>().state;
    final cubit=context.read<LamaranCubit>();
    final colors=Theme.of(context).colorScheme;
    if(user==null)return const SizedBox.shrink();
    final online=context.watch<ConnectivityCubit>().state;
    void form([Lamaran? item]){if(!online){showMessage('Perubahan hanya dapat dilakukan saat online',error:true);return;}Navigator.push(context,MaterialPageRoute(builder:(_)=>LamaranFormPage(item:item)));}
    return Column(children:[Padding(padding:const EdgeInsets.fromLTRB(20,18,20,8),child:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(user.isAdmin?'Semua lamaran':'Lamaran saya',style:Theme.of(context).textTheme.headlineSmall),Text('${state.items.length} lamaran tersimpan',style:TextStyle(color:colors.onSurfaceVariant))])),if(!user.isAdmin)FilledButton.icon(onPressed:state.loading?null:()=>form(),icon:const Icon(Icons.add),label:const Text('Kirim'))])),if(state.loading)const LinearProgressIndicator(),Expanded(child:state.error&&state.items.isEmpty?RetryView(onRetry:()=>cubit.load()):RefreshIndicator(onRefresh:()=>cubit.load(notify:true),child:ListView(physics:const AlwaysScrollableScrollPhysics(),padding:const EdgeInsets.fromLTRB(16,8,16,24),children:[if(state.items.isEmpty&&!state.loading)const Padding(padding:EdgeInsets.all(40),child:Column(children:[Icon(Icons.inbox_outlined,size:52),SizedBox(height:12),Text('Belum ada lamaran')])),for(final a in state.items)Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[CircleAvatar(backgroundColor:colors.primaryContainer,child:Icon(Icons.description_outlined,color:colors.onPrimaryContainer)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(a.lowongan?.posisi??'Lowongan #${a.lowonganId}',style:Theme.of(context).textTheme.titleMedium),Text(a.lowongan?.perusahaan??'')]))]),const SizedBox(height:12),if(user.isAdmin)Text('Pelamar: ${a.user?.name??'Pengguna #${a.userId}'}'),Text(a.deskripsiLamaran),const SizedBox(height:8),Text(a.createdAt.replaceFirst('T',' ').split('.').first,style:Theme.of(context).textTheme.bodySmall),if(a.namaCv!=null)Text('CV: ${a.namaCv}'),const Divider(),Wrap(spacing:8,runSpacing:4,children:[if(a.cvUrl!=null&&a.cvUrl!.isNotEmpty)OutlinedButton.icon(onPressed:()=>openCv(a.cvUrl!),icon:const Icon(Icons.open_in_new,size:18),label:const Text('Lihat CV')),if(!user.isAdmin&&a.userId==user.id)TextButton.icon(onPressed:state.loading?null:()=>form(a),icon:const Icon(Icons.edit_outlined),label:const Text('Ubah')),if(user.isAdmin||a.userId==user.id)TextButton.icon(onPressed:state.loading?null:()async{if(!online){showMessage('Perubahan hanya dapat dilakukan saat online',error:true);return;}if(await confirmDelete(context))await cubit.delete(a.id,online:online);},icon:Icon(Icons.delete_outline,color:colors.error),label:Text('Hapus',style:TextStyle(color:colors.error)))])])))]))) ]);
  }
}
