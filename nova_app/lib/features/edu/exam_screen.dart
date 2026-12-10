import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api.dart';
import '../progress/store.dart';

class ExamScreen extends ConsumerStatefulWidget {
  const ExamScreen({super.key, required this.grade, required this.subject});
  final String grade, subject;
  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  final topic = TextEditingController();
  List<Question>? qs;
  int i = 0, right = 0;
  int? picked;
  bool loading = false, done = false;
  String? error;

  Future<void> start() async {
    if (topic.text.trim().isEmpty) return;
    setState(() { loading = true; error = null; });
    try {
      final r = await ref.read(apiProvider).exam(widget.grade, widget.subject, topic.text.trim());
      setState(() { qs = r; i = 0; right = 0; picked = null; done = false; });
      ref.invalidate(creditsProvider);
    } catch (e) {
      setState(() => error = '$e'.replaceFirst('Exception: ', ''));
    } finally {
      setState(() => loading = false);
    }
  }

  void next() {
    if (i + 1 >= qs!.length) {
      ref.read(progressProvider.notifier).addScore(widget.subject, right, qs!.length);
      setState(() => done = true);
    } else {
      setState(() { i++; picked = null; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (qs == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('امتحان تدريبي بنمط الوزارة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          TextField(controller: topic, decoration: const InputDecoration(labelText: 'موضوع الدرس (مثال: قانون أوم)', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          FilledButton(onPressed: loading ? null : start, child: Text(loading ? 'بجهّز الأسئلة…' : 'ابدأ الامتحان · ٣ رصيد')),
          if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: TextStyle(color: cs.error))),
        ]),
      );
    }
    if (done) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$right / ${qs!.length}', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(right >= qs!.length * .7 ? 'ممتاز!' : 'كمّل تدريب وهتتحسن'),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => setState(() => qs = null), child: const Text('امتحان جديد')),
        ]),
      );
    }
    final q = qs![i];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('سؤال ${i + 1} من ${qs!.length}'),
      const SizedBox(height: 6),
      LinearProgressIndicator(value: (i + 1) / qs!.length, borderRadius: BorderRadius.circular(6)),
      const SizedBox(height: 16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(q.q, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.7)))),
      const SizedBox(height: 8),
      for (var k = 0; k < q.options.length; k++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              alignment: AlignmentDirectional.centerStart,
              backgroundColor: picked == null ? null : (k == q.answer ? Colors.green.withOpacity(.18) : (k == picked ? cs.error.withOpacity(.15) : null)),
            ),
            onPressed: picked != null ? null : () => setState(() { picked = k; if (k == q.answer) right++; }),
            child: Text(q.options[k]),
          ),
        ),
      if (picked != null) ...[
        if (q.why.isNotEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(q.why)),
        FilledButton(onPressed: next, child: Text(i + 1 >= qs!.length ? 'إنهاء' : 'السؤال التالي')),
      ],
    ]);
  }
}
