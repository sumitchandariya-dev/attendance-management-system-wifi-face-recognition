import 'package:flutter/material.dart';
import 'ams_screen.dart';

class RoleHome extends StatelessWidget {
  final String role, greeting;
  final List<Widget> stats;
  final List<AmsActionTile> actions;
  const RoleHome({super.key, required this.role, required this.greeting, required this.stats, required this.actions});
  @override
  Widget build(BuildContext context) => AmsScreen(title: '$role Dashboard', child: AmsPageBody(children: [Container(padding: const EdgeInsets.all(20), margin: const EdgeInsets.only(bottom: 16), decoration: BoxDecoration(gradient: const LinearGradient(colors: [amsBlue, Color(0xFF4A9AF2)]), borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(greeting, style: const TextStyle(color: Colors.white70)), const SizedBox(height: 6), Text('Welcome to your $role panel', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)), const SizedBox(height: 8), const Text('Attendance Management System', style: TextStyle(color: Colors.white70, fontSize: 12))])), ...stats, const Padding(padding: EdgeInsets.only(top: 4, bottom: 12), child: Text('Quick actions', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: amsNavy))), ...actions]));
}

class FeaturePage extends StatelessWidget {
  final String title, description;
  final IconData icon;
  final List<Widget> children;
  const FeaturePage({super.key, required this.title, required this.description, required this.icon, this.children = const []});
  @override
  Widget build(BuildContext context) => AmsScreen(title: title, child: AmsPageBody(children: [AmsCard(child: Row(children: [CircleAvatar(radius: 25, backgroundColor: amsBlue.withOpacity(.10), child: Icon(icon, color: amsBlue, size: 27)), const SizedBox(width: 14), Expanded(child: Text(description, style: const TextStyle(color: amsMuted, height: 1.4)))])), ...children]));
}
