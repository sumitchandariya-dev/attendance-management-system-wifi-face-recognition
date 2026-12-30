
import 'package:flutter/material.dart';

import 'admin_crud_page.dart';

class ManageTeachers extends StatelessWidget {
 const ManageTeachers({super.key});

 @override
 Widget build(BuildContext context) {
  return const AdminCrudPage(
   title: 'Manage Teachers',
   endpoint: '/teachers/',
   icon: Icons.co_present_outlined,
   idKey: 'teacher_id',
   titleKey: 'fname',
   subtitleKey: 'employee_id',
   fields: [
    AdminField(
     'user_id',
     'Teacher Login Account',
     numeric: true,
     optionsEndpoint: '/users/',
     optionLabel: 'username',
     optionValue: 'user_id',
     optionFilterKey: 'userroleid',
     optionFilterValue: 2,
    ),

    AdminField(
     'employee_id',
     'Employee ID',
    ),

    AdminField(
     'fname',
     'First Name',
    ),

    AdminField(
     'lname',
     'Last Name',
    ),

    AdminField(
     'department_id',
     'Department',
     numeric: true,
     optionsEndpoint: '/departments/',
     optionLabel: 'department_name',
     optionValue: 'department_id',
    ),

    AdminField(
     'address',
     'Address',
     required: false,
    ),

    AdminField(
     'city',
     'City',
     required: false,
    ),

    AdminField(
     'contact_number',
     'Contact Number',
     required: false,
    ),
   ],
  );
 }
}
