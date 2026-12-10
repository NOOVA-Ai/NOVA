import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../edu/edu_screen.dart';
import 'store.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    return ref.watch(progressProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (p) => ListView(padding: const EdgeInsets.all(16), children: [
            Card(
              color: const Color(0xFFFFE3D6),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  Text('${p.streak}', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.black)),
                  const SizedBox(width: 10),
                  const Text('يوم متتالي', style: TextStyle(color: Colors.black, fontSize: 16)),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            const Text('نقاط القوة والضعف', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            if (p.scores.isEmpty) const Text('خد أول امتحان عشان نعرف مستواك.'),
            for (final e in p.scores.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${subjects[e.key] ?? e.key} · ${(p.rate(e.key) * 100).round()}٪'),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: p.rate(e.key),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(6),
                    color: p.rate(e.key) < .5 ? Colors.deepOrange : cs.primary,
                  ),
                ]),
              ),
            if (p.weakest != null) ...[
              const SizedBox(height: 12),
              Card(child: ListTile(title: const Text('المراجعة المقترحة اليوم'), subtitle: Text(subjects[p.weakest] ?? p.weakest!))),
            ],
          ]),
        );
  }
}
