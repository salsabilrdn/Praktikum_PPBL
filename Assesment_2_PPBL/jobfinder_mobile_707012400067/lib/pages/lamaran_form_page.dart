import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../cubits/lamaran_cubit.dart';
import '../cubits/lowongan_cubit.dart';
import '../cubits/connectivity_cubit.dart';
import '../models/lamaran.dart';
import '../widgets/helpers.dart';

class LamaranFormPage extends StatefulWidget {
  final Lamaran? item;
  const LamaranFormPage({super.key,this.item});
  @override State<LamaranFormPage> createState()=>_LamaranFormPageState();
}
class _LamaranFormPageState extends State<LamaranFormPage>{
  final form=GlobalKey<FormState>();
  late final TextEditingController deskripsi;
  int? lowonganId;
  Uint8List? cv;
  String? namaCv;
  bool saving=false, picking=false;
  @override void initState(){super.initState();lowonganId=widget.item?.lowonganId;deskripsi=TextEditingController(text:widget.item?.deskripsiLamaran);}
  @override void dispose(){deskripsi.dispose();super.dispose();}
  Future<void> pick() async {
    setState(()=>picking=true);
    try {
      // API file_picker versi pada Modul 13: pickFile + readAsBytes.
      final file=await FilePicker.pickFile(type:FileType.any);
      if(file==null || !mounted)return;
      final ext=file.name.split('.').last.toLowerCase();
      if(!['pdf','doc','docx'].contains(ext)){showMessage('Format file salah. Gunakan PDF, DOC, atau DOCX',error:true);return;}
      final bytes=await file.readAsBytes();
      if(!mounted)return;
      if(bytes.length>2*1024*1024){showMessage('Ukuran file maksimal 2 MB',error:true);return;}
      setState((){cv=bytes;namaCv=file.name;});
    } catch(e){showMessage('Gagal membaca CV: $e',error:true);}
    finally{if(mounted)setState(()=>picking=false);}
  }
  Future<void> submit() async {
    if(!form.currentState!.validate())return;
    final online=context.read<ConnectivityCubit>().state;
    if(!online){showMessage('Perubahan hanya dapat dilakukan saat online',error:true);return;}
    setState(()=>saving=true);
    final ok=await context.read<LamaranCubit>().save(id:widget.item?.id,lowonganId:lowonganId!,deskripsi:deskripsi.text.trim(),cv:cv,namaCv:namaCv,online:online);
    if(!mounted)return;
    if(ok){Navigator.pop(context);}else{setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context){
    final jobs=context.watch<LowonganCubit>().state.items;
    final choices={for(final job in jobs)job.id:'${job.posisi} • ${job.perusahaan}'};
    if(widget.item!=null)choices.putIfAbsent(widget.item!.lowonganId,()=>widget.item!.lowongan?.posisi??'Lowongan #${widget.item!.lowonganId}');
    return Scaffold(appBar:AppBar(title:Text(widget.item==null?'Kirim lamaran':'Ubah lamaran')),body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:640),child:Form(key:form,child:ListView(padding:const EdgeInsets.all(20),children:[
      Text('Langkah berikutnya untuk kariermu',style:Theme.of(context).textTheme.headlineSmall),const SizedBox(height:8),const Text('Pilih lowongan dan jelaskan alasan kamu melamar.'),const SizedBox(height:24),
      DropdownButtonFormField<int>(value:choices.containsKey(lowonganId)?lowonganId:null,isExpanded:true,decoration:const InputDecoration(labelText:'Pilih lowongan',prefixIcon:Icon(Icons.work_outline)),items:choices.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value,overflow:TextOverflow.ellipsis))).toList(),onChanged:saving||widget.item!=null?null:(id)=>setState(()=>lowonganId=id),validator:(v)=>v==null?'Pilih lowongan dahulu':null),
      const SizedBox(height:16),TextFormField(controller:deskripsi,maxLines:5,decoration:const InputDecoration(labelText:'Deskripsi lamaran',alignLabelWithHint:true),validator:(v)=>(v??'').trim().isEmpty?'Deskripsi wajib diisi':null),const SizedBox(height:20),
      Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.upload_file_outlined,size:32),const SizedBox(height:10),Text(namaCv??widget.item?.namaCv??'Unggah CV (opsional)',style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:6),const Text('PDF, DOC, DOCX • Maksimal 2 MB'),const SizedBox(height:12),OutlinedButton.icon(onPressed:saving||picking?null:pick,icon:const Icon(Icons.attach_file),label:Text(picking?'Membaca file...':'Pilih CV')),if(cv!=null)TextButton(onPressed:saving?null:()=>setState((){cv=null;namaCv=null;}),child:const Text('Batalkan pilihan file'))]))),
      const SizedBox(height:20),FilledButton.icon(onPressed:saving||picking?null:submit,icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.send_outlined),label:Text(saving?'Menyimpan...':widget.item==null?'Kirim lamaran':'Simpan perubahan'))
    ])))));
  }
}
