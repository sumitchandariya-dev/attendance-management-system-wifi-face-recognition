import 'package:flutter/material.dart';
import 'admin_crud_page.dart';
class ManageClassrooms extends StatelessWidget {
 const ManageClassrooms({super.key});
 @override Widget build(BuildContext context) => const AdminCrudPage(title:'Manage Classrooms', endpoint:'/classrooms/', icon:Icons.meeting_room_outlined, idKey:'classroom_id', titleKey:'room_name', subtitleKey:'building_name', fields:[AdminField('room_name','Room Name'),AdminField('building_name','Building Name'),AdminField('authorized_wifi_ssid','Authorized Wi-Fi SSID'),AdminField('notes','Notes',required:false)]);
}
