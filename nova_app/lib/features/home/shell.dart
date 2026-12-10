import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api.dart';
import '../chat/chat_screen.dart';
import '../edu/edu_screen.dart';

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  int i = 0;
  static const tabs = [
    (Icons.chat_bubble_outline, 'الشات'),
    (Icons.image_outlined, 'صور'),
    (Icons.movie_outlined, 'فيديو'),
    (Icons.school_outlined, 'تعليم'),
    (Icons.code, 'برمجة'),
  ];

  @override
  Widget build(BuildContext context) {
    final credits = ref.watch(creditsProvider);
    final pages = <Widget>[
      const ChatScreen(section: 'chat', path: '/chat'),
      const _Soon('صور'),
      const _Soon('فيديو'),
      const EduScreen(),
      const ChatScreen(section: 'code', path: '/code'),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('نوفا', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Chip(label: Text(credits.maybeWhen(data: (v) => '$v رصيد', orElse: () => '…'))),
          ),
        ],
      ),
      body: IndexedStack(index: i, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (v) => setState(() => i = v),
        destinations: [for (final t in tabs) NavigationDestination(icon: Icon(t.$1), label: t.$2)],
      ),
    );
  }
}

class _Soon extends StatelessWidget {
  const _Soon(this.name);
  final String name;
  @override
  Widget build(BuildContext context) => Center(child: Text('قسم $name قريباً'));
}
