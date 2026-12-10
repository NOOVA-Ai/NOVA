import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// تقدم الطالب محلياً على الجهاز (يتحول لسيرفر بعد تسجيل الدخول).
class Progress {
  Progress({this.streak = 0, this.lastDay = '', this.minutes = 0, Map<String, List<int>>? scores})
      : scores = scores ?? {};
  int streak, minutes;
  String lastDay;
  /// المادة -> [عدد الصحيح, عدد الأسئلة]
  Map<String, List<int>> scores;

  double rate(String s) => (scores[s]?[1] ?? 0) == 0 ? 0 : scores[s]![0] / scores[s]![1];
  String? get weakest {
    final e = scores.entries.where((e) => e.value[1] > 0).toList()
      ..sort((a, b) => rate(a.key).compareTo(rate(b.key)));
    return e.isEmpty ? null : e.first.key;
  }
}

String _today() => DateTime.now().toIso8601String().substring(0, 10);

class ProgressNotifier extends AsyncNotifier<Progress> {
  late SharedPreferences _p;

  @override
  Future<Progress> build() async {
    _p = await SharedPreferences.getInstance();
    final pr = Progress(streak: _p.getInt('streak') ?? 0, lastDay: _p.getString('last') ?? '', minutes: _p.getInt('min') ?? 0);
    for (final k in _p.getKeys().where((k) => k.startsWith('sc_'))) {
      final v = _p.getStringList(k)!;
      pr.scores[k.substring(3)] = [int.parse(v[0]), int.parse(v[1])];
    }
    return pr;
  }

  /// تسجيل نشاط اليوم وتحديث السلسلة.
  Future<void> touch() async {
    final pr = state.value ?? await future;
    final t = _today();
    if (pr.lastDay == t) return;
    final y = DateTime.now().subtract(const Duration(days: 1)).toIso8601String().substring(0, 10);
    pr.streak = pr.lastDay == y ? pr.streak + 1 : 1;
    pr.lastDay = t;
    await _p.setInt('streak', pr.streak);
    await _p.setString('last', t);
    state = AsyncData(pr);
  }

  Future<void> addScore(String subject, int right, int total) async {
    final pr = state.value ?? await future;
    final s = pr.scores.putIfAbsent(subject, () => [0, 0]);
    s[0] += right;
    s[1] += total;
    await _p.setStringList('sc_$subject', ['${s[0]}', '${s[1]}']);
    await touch();
    state = AsyncData(pr);
  }
}

final progressProvider = AsyncNotifierProvider<ProgressNotifier, Progress>(ProgressNotifier.new);
