import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/lowongan_cubit.dart';
import '../models/lowongan.dart';
import '../widgets/helpers.dart';
class LowonganDetailPage extends StatefulWidget{final Lowongan item;const LowonganDetailPage({super.key,required this.item});@override State<LowonganDetailPage> createState()=>_LowonganDetailPageState();}
class _LowonganDetailPageState extends State<LowonganDetailPage>{late Lowongan item;bool loading=true;String? error;
 @override void initState(){super.initState();item=widget.item;load();}
 Future<void> load()async{try{final fresh=await context.read<LowonganCubit>().detail(item);if(mounted)setState((){item=fresh;loading=false;error=null;});}catch(e){if(mounted)setState((){loading=false;error=e.toString();});}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Detail Lowongan')),body:ListView(padding:const EdgeInsets.all(20),children:[if(loading)const LinearProgressIndicator(),if(error!=null)Text(error!),const Icon(Icons.work_outline,size:54),Text(item.posisi,style:Theme.of(context).textTheme.headlineSmall),ListTile(leading:const Icon(Icons.business),title:Text(item.perusahaan)),ListTile(leading:const Icon(Icons.location_on_outlined),title:Text(item.lokasiKerja)),ListTile(leading:const Icon(Icons.payments_outlined),title:Text(rupiah(item.gaji))),const Divider(),const Text('Deskripsi',style:TextStyle(fontWeight:FontWeight.bold)),Text(item.deskripsi??'Tidak ada deskripsi'),const SizedBox(height:20),Text('Dibuat: ${item.createdAt}')]));}
