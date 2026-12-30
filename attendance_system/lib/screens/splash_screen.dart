import 'package:flutter/material.dart';
import 'shared/ams_screen.dart';

class SplashScreen extends StatelessWidget {
  final VoidCallback? onContinue;
  const SplashScreen({super.key, this.onContinue});
  @override
  Widget build(BuildContext context) => Scaffold(backgroundColor: Colors.white, body: Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Container(width: 86, height: 86, decoration: BoxDecoration(color: amsBlue, borderRadius: BorderRadius.circular(26)), child: const Icon(Icons.fact_check_rounded, color: Colors.white, size: 46)), const SizedBox(height: 24), const Text('AttendEase', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800, color: amsNavy)), const SizedBox(height: 8), const Text('Smart Attendance Management', style: TextStyle(color: amsMuted)), const SizedBox(height: 38), const CircularProgressIndicator(color: amsBlue), const SizedBox(height: 20), TextButton(onPressed: onContinue, child: const Text('Continue'))]))));
}
