
import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../shared/ams_screen.dart';

class AdminLectureSessions extends StatefulWidget{
 const AdminLectureSessions({super.key});
 @override State<AdminLectureSessions> createState()=>_AdminLectureSessionsState();
}
class _AdminLectureSessionsState extends State<AdminLectureSessions>{
 late Future<List<dynamic>> _future;
 @override void initState(){super.initState();_load();}
 void _load()=>_future=Future.wait([
  AdminService().getLectureSessions(),AdminService().getSubjects(),
  AdminService().getTeachers(),AdminService().getClassrooms()
 ]);
 String _lookup(List<Map<String,dynamic>> rows,String idKey,String nameKey,dynamic id){
  final row=rows.where((x)=>'${x[idKey]}'=='$id');
  return row.isEmpty?'ID $id':'${row.first[nameKey]??'ID $id'}';
 }
 @override Widget build(BuildContext context)=>AmsScreen(title:'Lecture Sessions',actions:[IconButton(onPressed:()=>setState(_load),icon:const Icon(Icons.refresh))],child:FutureBuilder<List<dynamic>>(future:_future,builder:(context,s){
  if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
  if(s.hasError)return Center(child:Text('Could not load sessions: ${s.error}'));
  final sessions=List<Map<String,dynamic>>.from(s.data![0]);
  final subjects=List<Map<String,dynamic>>.from(s.data![1]);
  final teachers=List<Map<String,dynamic>>.from(s.data![2]);
  final rooms=List<Map<String,dynamic>>.from(s.data![3]);
  if(sessions.isEmpty)return const Center(child:Text('No lecture sessions available.'));
  return RefreshIndicator(onRefresh:()async{setState(_load);},child:ListView(padding:const EdgeInsets.all(16),children:sessions.map((r){
   final subject=_lookup(subjects,'subject_id','subject_name',r['subject_id']);
   final teacher=teachers.where((x)=>'${x['teacher_id']}'=='${r['teacher_id']}');
   final teacherName=teacher.isEmpty?'ID ${r['teacher_id']}':'${teacher.first['fname']} ${teacher.first['lname']}';
   final room=rooms.where((x)=>'${x['classroom_id']}'=='${r['classroom_id']}');
   final roomName=room.isEmpty?'ID ${r['classroom_id']}':'${room.first['room_name']} • ${room.first['building_name']}';
   return Card(color:Colors.white,elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),margin:const EdgeInsets.only(bottom:12),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[const Icon(Icons.event_note,color:Color(0xFF1479E8)),const SizedBox(width:8),Expanded(child:Text('${r['session_id']??'Session'}',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16))),Chip(label:Text('${r['status']??'—'}'))]),
    const SizedBox(height:8),Text('Subject: $subject'),Text('Teacher: $teacherName'),Text('Classroom: $roomName'),Text('Date: ${r['session_date']??'—'}'),Text('Start: ${r['start_time']??'—'}'),Text('End: ${r['end_time']??'—'}'),Text('Duration: ${r['duration_minutes']??'—'} minutes')
   ])));
  }).toList()));
 }));
}
