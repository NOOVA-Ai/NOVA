import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api.dart';

/// شاشة محادثة عامة، تُستخدم للشات والبرمجة بتغيير [path].
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.section, required this.path, this.extra = const {}, this.onReply});
  final String section, path;
  final Map<String, dynamic> extra;
  final VoidCallback? onReply;
  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> with AutomaticKeepAliveClientMixin {
  final msgs = <Msg>[];
  final ctl = TextEditingController();
  final scroll = ScrollController();
  bool busy = false;

  @override
  bool get wantKeepAlive => true;

  Future<void> send() async {
    final t = ctl.text.trim();
    if (t.isEmpty || busy) return;
    ctl.clear();
    final reply = Msg('assistant', '');
    setState(() {
      msgs..add(Msg('user', t))..add(reply);
      busy = true;
    });
    try {
      final body = {
        ...widget.extra,
        'messages': [for (final m in msgs.where((m) => m.text.isNotEmpty)) m.toJson()],
      };
      await for (final chunk in ref.read(apiProvider).stream(widget.path, body)) {
        setState(() => reply.text += chunk);
        if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
      }
      ref.invalidate(creditsProvider);
      widget.onReply?.call();
    } catch (e) {
      setState(() => reply.text = 'حصلت مشكلة: $e');
    } finally {
      setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final cs = Theme.of(context).colorScheme;
    return Column(children: [
      Expanded(
        child: msgs.isEmpty
            ? const Center(child: Text('اسأل أي حاجة…'))
            : ListView.builder(
                controller: scroll,
                padding: const EdgeInsets.all(16),
                itemCount: msgs.length,
                itemBuilder: (_, k) {
                  final m = msgs[k], me = m.role == 'user';
                  return Align(
                    alignment: me ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .82),
                      decoration: BoxDecoration(
                        color: me ? cs.primary : Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: SelectableText(m.text.isEmpty ? '…' : m.text,
                          style: TextStyle(height: 1.7, color: me ? Colors.white : cs.onSurface)),
                    ),
                  );
                },
              ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: ctl,
                minLines: 1,
                maxLines: 4,
                onSubmitted: (_) => send(),
                decoration: InputDecoration(
                  hintText: 'اكتب رسالتك…',
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'إرسال',
              onPressed: busy ? null : send,
              icon: const Icon(Icons.send),
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
            ),
          ]),
        ),
      ),
    ]);
  }
}
