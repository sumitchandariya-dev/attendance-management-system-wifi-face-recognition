import 'package:flutter/material.dart';
import 'admin_crud_page.dart';
class ManageSubjects extends StatelessWidget {
 const ManageSubjects({super.key});
 @override Widget build(BuildContext context)=>const AdminCrudPage(
 title:'Manage Subjects',endpoint:'/subjects/',icon:Icons.menu_book_outlined,idKey:'subject_id',titleKey:'subject_name',subtitleKey:'subject_code',
 fields:[
 AdminField('subject_name','Subject Name'),AdminField('subject_code','Subject Code'),
 AdminField('department_id','Department',numeric:true,optionsEndpoint:'/departments/',optionLabel:'department_name',optionValue:'department_id'),
 AdminField('course_id','Course',numeric:true,optionsEndpoint:'/courses/',optionLabel:'course_name',optionValue:'course_id'),
 AdminField('semester','Semester',numeric:true),
 AdminField('teacher_id','Assigned Teacher',numeric:true,optionsEndpoint:'/teachers/',optionLabel:'fname',optionValue:'teacher_id')
 ]);
}
