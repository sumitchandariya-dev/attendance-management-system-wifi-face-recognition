import 'package:flutter/material.dart';
import '../shared/live_list_page.dart';
import '../../services/lecture_session_service.dart';
class MySubjects extends StatelessWidget{const MySubjects({super.key});@override Widget build(BuildContext context)=>LiveListPage(title:'My Subjects',description:'Subjects assigned to your teacher account.',icon:Icons.menu_book_outlined,loader:()async{final list=await LectureSessionService().getTeacherSubjects();return list.map((s)=>{'subject_id':s.subjectId,'subject_name':s.subjectName,'course_id':s.courseId,'semester':s.semester}).toList();},titleKeys:const ['subject_name'],subtitleKeys:const ['course_id','semester']);}
