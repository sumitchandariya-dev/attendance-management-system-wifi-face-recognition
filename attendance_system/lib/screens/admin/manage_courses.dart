import 'package:flutter/material.dart';
import 'admin_crud_page.dart';
class ManageCourses extends StatelessWidget {
 const ManageCourses({super.key});
 @override Widget build(BuildContext context)=>const AdminCrudPage(
 title:'Manage Courses',endpoint:'/courses/',icon:Icons.school_outlined,idKey:'course_id',titleKey:'course_name',subtitleKey:'course_code',
 fields:[
 AdminField('course_name','Course Name'),AdminField('course_code','Course Code'),
 AdminField('department_id','Department',numeric:true,optionsEndpoint:'/departments/',optionLabel:'department_name',optionValue:'department_id'),
 AdminField('duration_years','Duration (Years)',numeric:true)
 ]);
}
