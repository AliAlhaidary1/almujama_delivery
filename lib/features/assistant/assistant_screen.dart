import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common.dart';

/// Lightweight courier assistant. Short Arabic answers, large controls,
/// and no unsafe interactions while driving. Role is resolved by Laravel.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _Msg {
  _Msg(this.role, this.text);
  final String role;
  final String text;
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _controller = TextEditingController();
  final List<_Msg> _messages = <_Msg>[];
  List<Map<String, String>> _history = <Map<String, String>>[];
  List<Map<String, dynamic>> _alerts = <Map<String, dynamic>>[];
  String? _conversationId;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    final r = await app.api.listAlerts(limit: 3);
    if (!mounted || !r.ok) return;
    setState(() => _alerts = r.dataMaps);
  }

  Future<void> _send() async {
    final question = _controller.text.trim();
    if (question.isEmpty || _loading) return;
    _controller.clear();
    setState(() {
      _messages.add(_Msg('user', question));
      _loading = true;
    });

    final result = await app.api.assistantAsk(question,
        history: _history, conversationId: _conversationId);
    if (!mounted) return;
    setState(() => _loading = false);

    if (!result.ok) {
      setState(() => _messages.add(_Msg('assistant',
          result.failMessage.isNotEmpty
              ? result.failMessage
              : 'تعذر الاتصال، حاول لاحقاً.')));
      return;
    }
    final data = result.dataMap;
    final text = (data['message'] ?? '').toString();
    final answer = text.isEmpty ? 'لم أتمكن من الحصول على إجابة.' : text;
    final meta = data['meta'] is Map ? Map<String, dynamic>.from(data['meta'] as Map) : <String, dynamic>{};
    final conv = (meta['conversation_id'] ?? '').toString();
    if (conv.isNotEmpty) _conversationId = conv;
    setState(() {
      _messages.add(_Msg('assistant', answer));
      _history = <Map<String, String>>[
        ..._history,
        {'role': 'user', 'text': question},
        {'role': 'assistant', 'text': answer},
      ];
      if (_history.length > 30) {
        _history = _history.sublist(_history.length - 30);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مساعد المندوب'),
        actions: [
          IconButton(
            tooltip: 'محادثة جديدة',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {
              _messages.clear();
              _history = <Map<String, String>>[];
              _conversationId = null;
              _controller.clear();
            }),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_alerts.isNotEmpty)
            Container(
              width: double.infinity,
              color: AppColors.greyBg,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Wrap(
                spacing: 12,
                children: _alerts.map((a) => Text(
                  "• ${a['title'] ?? ''}",
                  style: TextStyle(color: AppColors.errorText, fontSize: 12),
                )).toList(),
              ),
            ),
          Expanded(
            child: _messages.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'اسأل عن توصيلاتك المسندة أو التحصيل أو المهام المتأخرة.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length + (_loading ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (_loading && i == _messages.length) {
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(child: BusySpinner()),
                        );
                      }
                      final m = _messages[i];
                      final mine = m.role == 'user';
                      return Align(
                        alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(14),
                          constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.82),
                          decoration: BoxDecoration(
                            color: mine ? AppColors.greyBg : AppColors.orange.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(m.text, style: const TextStyle(fontSize: 16)),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      maxLength: 1000,
                      decoration: const InputDecoration(
                        hintText: 'اكتب سؤالك...',
                        counterText: '',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    icon: const Icon(Icons.send),
                    tooltip: 'إرسال',
                    iconSize: 28,
                    onPressed: _loading ? null : _send,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void showAssistantSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: const AssistantScreen(),
    ),
  );
}
