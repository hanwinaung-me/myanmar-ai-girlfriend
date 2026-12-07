import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/chat_service.dart';
import '../services/voice_service.dart';
import 'voice_call_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();
  final _chat = ChatService();
  final _voice = VoiceService();
  final List<ChatMessage> _messages = [];
  String _personality = 'ချစ်စရာကောင်းတဲ့';
  bool _busy = false;

  Future<void> _send([String? voiceText]) async {
    final text = (voiceText ?? _controller.text).trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _messages.add(ChatMessage(text: text, isUser: true));
      _controller.clear();
    });
    try {
      final reply = await _chat.sendMessage(
        message: text,
        personality: _personality,
        history: _messages.take(_messages.length - 1)
            .map((m) => {'role': m.isUser ? 'user' : 'assistant', 'content': m.text})
            .toList(),
      );
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage(text: reply, isUser: false)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage(
        text: 'ချိတ်ဆက်မှု မအောင်မြင်ပါ။ Backend URL နဲ့ Server ကို စစ်ပေးပါ။',
        isUser: false,
      )));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _voice.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('မြန်မာ AI အဖော်'),
        actions: [
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const VoiceCallScreen())),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: DropdownButtonFormField<String>(
            value: _personality,
            decoration: const InputDecoration(labelText: 'စကားပြောပုံစံ'),
            items: const [
              DropdownMenuItem(value: 'ချစ်စရာကောင်းတဲ့', child: Text('ချစ်စရာကောင်းတဲ့')),
              DropdownMenuItem(value: 'ဟာသဉာဏ်ရှိတဲ့', child: Text('ဟာသဉာဏ်ရှိတဲ့')),
              DropdownMenuItem(value: 'ဂရုစိုက်တတ်တဲ့', child: Text('ဂရုစိုက်တတ်တဲ့')),
              DropdownMenuItem(value: 'တည်ငြိမ်ယဉ်ကျေးတဲ့', child: Text('တည်ငြိမ်ယဉ်ကျေးတဲ့')),
            ],
            onChanged: (v) => setState(() => _personality = v ?? _personality),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _messages.length,
            itemBuilder: (_, i) {
              final m = _messages[i];
              return Align(
                alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(maxWidth: 300),
                  decoration: BoxDecoration(
                    color: m.isUser ? Colors.pink.shade100 : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(m.text),
                ),
              );
            },
          ),
        ),
        if (_busy) const LinearProgressIndicator(),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(children: [
              Expanded(child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: const InputDecoration(hintText: 'စာရေးပြီး ပို့ပါ...', border: OutlineInputBorder()),
              )),
              IconButton(onPressed: _busy ? null : () async {
                final spoken = await _voice.listenOnce();
                if (spoken != null && spoken.trim().isNotEmpty) _send(spoken);
              }, icon: const Icon(Icons.mic)),
              IconButton(onPressed: _busy ? null : () => _send(), icon: const Icon(Icons.send)),
            ]),
          ),
        ),
      ]),
    );
  }
}
