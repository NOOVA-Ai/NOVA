import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// غيّر القيم دي لسيرفرك. للتشغيل على محاكي أندرويد: http://10.0.2.2:8000
const kBaseUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8000');
const kApiKey = String.fromEnvironment('API_KEY', defaultValue: 'change-me');

class Msg {
  Msg(this.role, this.text);
  final String role; // user | assistant
  String text;
  Map<String, String> toJson() => {'role': role, 'content': text};
}

class NovaApi {
  Map<String, String> get _h =>
      {'content-type': 'application/json', 'x-api-key': kApiKey, 'x-user-id': 'demo-user'};

  /// يرجّع نصاً يتدفق (SSE) من الباك إند.
  Stream<String> stream(String path, Map<String, dynamic> body) async* {
    final req = http.Request('POST', Uri.parse('$kBaseUrl$path'))
      ..headers.addAll(_h)
      ..body = jsonEncode(body);
    final res = await http.Client().send(req);
    if (res.statusCode == 402) throw Exception('الرصيد خلص');
    if (res.statusCode != 200) throw Exception('خطأ ${res.statusCode}');
    await for (final line in res.stream.transform(utf8.decoder).transform(const LineSplitter())) {
      if (line.startsWith('data: ')) yield line.substring(6);
    }
  }

  Future<int> balance() async {
    final r = await http.get(Uri.parse('$kBaseUrl/credits'), headers: _h);
    return (jsonDecode(r.body)['balance'] as num).toInt();
  }
}

final apiProvider = Provider((_) => NovaApi());
final creditsProvider = FutureProvider.autoDispose((ref) => ref.read(apiProvider).balance());

extension ExamApi on NovaApi {
  Future<List<Question>> exam(String grade, String subject, String topic, {int n = 5}) async {
    final r = await http.post(Uri.parse('$kBaseUrl/edu/exam'),
        headers: _h, body: jsonEncode({'country': 'eg', 'grade': grade, 'subject': subject, 'topic': topic, 'n': n}));
    if (r.statusCode == 402) throw Exception('الرصيد خلص');
    if (r.statusCode != 200) throw Exception('تعذر توليد الامتحان');
    final list = jsonDecode(utf8.decode(r.bodyBytes))['questions'] as List;
    return [for (final q in list) Question.fromJson(q as Map<String, dynamic>)];
  }
}

class Question {
  Question(this.q, this.options, this.answer, this.why);
  final String q, why;
  final List<String> options;
  final int answer;
  factory Question.fromJson(Map<String, dynamic> j) => Question(
      j['q'] as String, List<String>.from(j['options'] as List), (j['answer'] as num).toInt(), (j['why'] ?? '') as String);
}
