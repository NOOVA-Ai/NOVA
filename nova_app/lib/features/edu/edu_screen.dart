import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../chat/chat_screen.dart';
import '../progress/progress_screen.dart';
import '../progress/store.dart';
import 'exam_screen.dart';

const grades = {
  'prep1': 'الأول الإعدادي', 'prep2': 'الثاني الإعدادي', 'prep3': 'الثالث الإعدادي',
  'sec1': 'الأول الثانوي', 'sec2': 'الثاني الثانوي', 'sec3': 'الثالث الثانوي',
};
const subjects = {
  'physics': 'فيزياء', 'chemistry': 'كيمياء', 'biology': 'أحياء',
  'math': 'رياضيات', 'arabic': 'عربي', 'english': 'إنجليزي',
};

class EduScreen extends ConsumerStatefulWidget {
  const EduScreen({super.key});
  @override
  ConsumerState<EduScreen> createState() => _EduScreenState();
}

class _EduScreenState extends ConsumerState<EduScreen> {
  String grade = 'sec3', subject = 'physics';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(children: [
            Expanded(child: _pick('الصف', grade, grades, (v) => setState(() => grade = v))),
            const SizedBox(width: 8),
            Expanded(child: _pick('المادة', subject, subjects, (v) => setState(() => subject = v))),
          ]),
        ),
        const TabBar(tabs: [Tab(text: 'المعلم'), Tab(text: 'امتحان'), Tab(text: 'تقدمي')]),
        Expanded(
          child: TabBarView(children: [
            ChatScreen(
              key: ValueKey('$grade-$subject'),
              section: 'edu',
              path: '/edu/ask',
              extra: {'country': 'eg', 'grade': grade, 'subject': subject},
              onReply: () => ref.read(progressProvider.notifier).touch(),
            ),
            ExamScreen(key: ValueKey('x$grade-$subject'), grade: grade, subject: subject),
            const ProgressScreen(),
          ]),
        ),
      ]),
    );
  }

  Widget _pick(String label, String v, Map<String, String> m, ValueChanged<String> on) =>
      DropdownButtonFormField<String>(
        value: v,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        items: [for (final e in m.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
        onChanged: (x) => on(x!),
      );
}
