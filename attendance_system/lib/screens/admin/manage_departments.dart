import 'package:flutter/material.dart';
import 'admin_crud_page.dart';
class ManageDepartments extends StatelessWidget {
 const ManageDepartments({super.key});
 @override Widget build(BuildContext context)=>const AdminCrudPage(
 title:'Manage Departments',endpoint:'/departments/',icon:Icons.account_balance_outlined,idKey:'department_id',titleKey:'department_name',subtitleKey:'department_code',
 fields:[AdminField('department_name','Department Name'),AdminField('department_code','Department Code')]);
}
