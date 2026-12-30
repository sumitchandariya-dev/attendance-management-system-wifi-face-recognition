import 'package:flutter/material.dart';

const amsBlue = Color(0xFF1479E8);
const amsNavy = Color(0xFF16345B);
const amsBg = Color(0xFFF4F7FC);
const amsMuted = Color(0xFF7A8798);

class AmsScreen extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  const AmsScreen({super.key, required this.title, required this.child, this.actions, this.bottomNavigationBar, this.floatingActionButton});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: amsBg,
    appBar: AppBar(title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: amsNavy)), backgroundColor: Colors.white, surfaceTintColor: Colors.white, elevation: 0, actions: actions),
    body: SafeArea(child: child), bottomNavigationBar: bottomNavigationBar, floatingActionButton: floatingActionButton,
  );
}

class AmsPageBody extends StatelessWidget {
  final List<Widget> children;
  const AmsPageBody({super.key, required this.children});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: children);
}

class AmsCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const AmsCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 14), padding: padding, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: const Color(0xFF183B65).withOpacity(.05), blurRadius: 18, offset: const Offset(0, 5))]), child: child);
}

class AmsStatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const AmsStatCard({super.key, required this.label, required this.value, required this.icon, this.color = amsBlue});
  @override
  Widget build(BuildContext context) => AmsCard(child: Row(children: [Container(width: 44, height: 44, decoration: BoxDecoration(color: color.withOpacity(.10), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: color)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: amsNavy)), const SizedBox(height: 3), Text(label, style: const TextStyle(color: amsMuted, fontSize: 12))]))]));
}

class AmsActionTile extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  const AmsActionTile({super.key, required this.title, required this.subtitle, required this.icon, this.onTap});
  @override
  Widget build(BuildContext context) => AmsCard(child: ListTile(contentPadding: EdgeInsets.zero, leading: CircleAvatar(backgroundColor: amsBlue.withOpacity(.10), child: Icon(icon, color: amsBlue)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: amsNavy)), subtitle: Text(subtitle, style: const TextStyle(color: amsMuted, fontSize: 12)), trailing: const Icon(Icons.chevron_right, color: amsMuted), onTap: onTap));
}

class AmsEmptyState extends StatelessWidget {
  final String title, message;
  const AmsEmptyState({super.key, required this.title, required this.message});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 42), child: Column(children: [Icon(Icons.inbox_outlined, size: 48, color: amsBlue.withOpacity(.55)), const SizedBox(height: 12), Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: amsNavy)), const SizedBox(height: 5), Text(message, textAlign: TextAlign.center, style: const TextStyle(color: amsMuted))]));
}
