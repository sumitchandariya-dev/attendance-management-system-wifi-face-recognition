
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/student_service.dart';
import '../shared/ams_screen.dart';

class StudentRegistrationScreen extends StatefulWidget{
 const StudentRegistrationScreen({super.key});
 @override State<StudentRegistrationScreen> createState()=>_StudentRegistrationScreenState();
}
class _StudentRegistrationScreenState extends State<StudentRegistrationScreen>{
 final _form=GlobalKey<FormState>();
 final Map<String,TextEditingController> c={for(final k in ['username','password','email','enrollment_no','fname','lname','address','city','contact_number','division'])k:TextEditingController()};
 late Future<Map<String,dynamic>> _options;
 int? _departmentId,_courseId,_semester;File? _photo;bool _busy=false;
 @override void initState(){super.initState();_options=StudentService().getRegistrationOptions();}
 @override void dispose(){for(final x in c.values)x.dispose();super.dispose();}
 Future<void> _pick()async{final x=await ImagePicker().pickImage(source:ImageSource.camera,imageQuality:85);if(x!=null)setState(()=>_photo=File(x.path));}
 Future<void> _submit()async{
  if(!_form.currentState!.validate()||_photo==null||_departmentId==null||_courseId==null||_semester==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Complete required fields and capture your face.')));return;}
  setState(()=>_busy=true);
  try{
   final data=<String,dynamic>{for(final e in c.entries)if(e.value.text.trim().isNotEmpty)e.key:e.value.text.trim(),
    'department_id':_departmentId,'course_id':_courseId,'semester':_semester};
   await StudentService().registerWithFace(studentData:data,image:_photo!);
   if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Registration successful. You can now log in.')));
  }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Registration failed: $e')));}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 Widget _field(String key,{bool required=true,bool password=false,TextInputType? type})=>Padding(padding:const EdgeInsets.only(top:12),child:TextFormField(controller:c[key],obscureText:password,keyboardType:type,decoration:InputDecoration(labelText:key.replaceAll('_',' '),border:const OutlineInputBorder()),validator:required?(v)=>v==null||v.trim().isEmpty?'${key.replaceAll('_',' ')} is required':(password&&v.length<8?'Minimum 8 characters':null):null));
 @override Widget build(BuildContext context)=>AmsScreen(title:'Student Registration',child:FutureBuilder<Map<String,dynamic>>(future:_options,builder:(context,s){
  if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
  if(s.hasError)return Center(child:Padding(padding:const EdgeInsets.all(20),child:Text('Registration options could not load: ${s.error}')));
  final departments=List<Map<String,dynamic>>.from(s.data!['departments']??[]);
  final allCourses=List<Map<String,dynamic>>.from(s.data!['courses']??[]);
  final courses=allCourses.where((x)=>_departmentId==null||x['department_id']==_departmentId).toList();
  return Form(key:_form,child:ListView(padding:const EdgeInsets.all(16),children:[
   const Text('Create student account',style:TextStyle(fontSize:22,fontWeight:FontWeight.w800,color:amsNavy)),
   const SizedBox(height:6),const Text('Enter your details and register your face for attendance verification.',style:TextStyle(color:amsMuted)),
   _field('username'),_field('password',password:true),_field('email',type:TextInputType.emailAddress),
   _field('enrollment_no'),_field('fname'),_field('lname'),
   const SizedBox(height:12),
   DropdownButtonFormField<int>(value:_departmentId,decoration:const InputDecoration(labelText:'Department',border:OutlineInputBorder()),items:departments.map((x)=>DropdownMenuItem(value:x['department_id'] as int,child:Text('${x['department_name']}'))).toList(),onChanged:(v)=>setState((){_departmentId=v;_courseId=null;}),validator:(v)=>v==null?'Select department':null),
   const SizedBox(height:12),
   DropdownButtonFormField<int>(value:_courseId,decoration:const InputDecoration(labelText:'Course',border:OutlineInputBorder()),items:courses.map((x)=>DropdownMenuItem(value:x['course_id'] as int,child:Text('${x['course_name']}'))).toList(),onChanged:(v)=>setState(()=>_courseId=v),validator:(v)=>v==null?'Select course':null),
   const SizedBox(height:12),
   DropdownButtonFormField<int>(value:_semester,decoration:const InputDecoration(labelText:'Semester',border:OutlineInputBorder()),items:List.generate(8,(i)=>i+1).map((x)=>DropdownMenuItem(value:x,child:Text('Semester $x'))).toList(),onChanged:(v)=>setState(()=>_semester=v),validator:(v)=>v==null?'Select semester':null),
   _field('division',required:false),_field('address',required:false),_field('city',required:false),_field('contact_number',required:false,type:TextInputType.phone),
   const SizedBox(height:14),if(_photo!=null)ClipRRect(borderRadius:BorderRadius.circular(14),child:Image.file(_photo!,height:170,fit:BoxFit.cover)),
   OutlinedButton.icon(onPressed:_busy?null:_pick,icon:const Icon(Icons.camera_alt),label:Text(_photo==null?'Capture Face':'Retake Face Photo')),
   const SizedBox(height:14),FilledButton(onPressed:_busy?null:_submit,child:_busy?const CircularProgressIndicator():const Text('Register Student'))
  ]));
 }));
}
