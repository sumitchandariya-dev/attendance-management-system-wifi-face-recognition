import 'package:flutter/material.dart';
import 'ams_screen.dart';
import 'role_home.dart';
import '../../services/response_parser.dart';
class LiveListPage extends StatefulWidget {
 final String title,description; final IconData icon;
 final Future<List<Map<String,dynamic>>> Function() loader;
 final List<String> titleKeys,subtitleKeys;
 const LiveListPage({super.key,required this.title,required this.description,required this.icon,required this.loader,required this.titleKeys,this.subtitleKeys=const []});
 @override State<LiveListPage> createState()=>_LiveListPageState();
}
class _LiveListPageState extends State<LiveListPage>{late Future<List<Map<String,dynamic>>> future;
 @override void initState(){super.initState();future=widget.loader();}
 void reload()=>setState(()=>future=widget.loader());
 @override Widget build(BuildContext context)=>FeaturePage(title:widget.title,description:widget.description,icon:widget.icon,children:[Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:reload,icon:const Icon(Icons.refresh),label:const Text('Refresh'))),FutureBuilder<List<Map<String,dynamic>>>(future:future,builder:(context,s){if(s.connectionState==ConnectionState.waiting)return const Padding(padding:EdgeInsets.all(32),child:Center(child:CircularProgressIndicator()));if(s.hasError)return AmsCard(child:Column(children:[const Icon(Icons.cloud_off,color:Colors.red,size:32),const Text('Could not load data',style:TextStyle(fontWeight:FontWeight.bold)),Text('${s.error}',textAlign:TextAlign.center),TextButton(onPressed:reload,child:const Text('Try again'))]));final rows=s.data??[];if(rows.isEmpty)return const AmsEmptyState(title:'No records found',message:'The API returned no records for this account.');return Column(children:rows.map((r){final title=ResponseParser.firstText(r,widget.titleKeys,fallback:'Record');final subtitle=ResponseParser.firstText(r,widget.subtitleKeys);return AmsCard(child:ListTile(contentPadding:EdgeInsets.zero,leading:const CircleAvatar(child:Icon(Icons.description_outlined)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:subtitle.isEmpty?null:Text(subtitle)));}).toList());})]);
}
