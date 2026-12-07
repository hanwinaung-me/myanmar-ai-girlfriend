import 'package:flutter/material.dart';
import '../services/chat_service.dart';
import '../services/voice_service.dart';

class VoiceCallScreen extends StatefulWidget {
  const VoiceCallScreen({super.key});
  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen> {
  final _voice = VoiceService();
  final _chat = ChatService();
  String _status = 'မိုက်ခလုတ်ကိုနှိပ်ပြီး စကားပြောပါ';
  bool _busy = false;

  Future<void> _talk() async {
    if (_busy) return;
    setState(() { _busy = true; _status = 'နားထောင်နေပါတယ်...'; });
    try {
      final text = await _voice.listenOnce();
      if (text == null || text.trim().isEmpty) {
        setState(() => _status = 'အသံမကြားရပါ။ ထပ်ပြောကြည့်ပါ။');
      } else {
        setState(() => _status = 'သင်: $text\nအဖြေစဉ်းစားနေပါတယ်...');
        final reply = await _chat.sendMessage(message: text, personality: 'ဂရုစိုက်တတ်တဲ့');
        if (!mounted) return;
        setState(() => _status = reply);
        await _voice.speak(reply);
      }
    } catch (_) {
      setState(() => _status = 'Server ချိတ်ဆက်မှု မအောင်မြင်ပါ။');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() { _voice.stop(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('အသံဖြင့် စကားပြောရန်')),
    body: Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.favorite, size: 72, color: Colors.pink),
        const SizedBox(height: 24),
        Text(_status, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: _busy ? null : _talk,
          icon: const Icon(Icons.mic),
          label: Text(_busy ? 'ခဏစောင့်ပါ' : 'စကားပြောမယ်'),
        ),
        const SizedBox(height: 12),
        const Text('ဤဗားရှင်းသည် အလှည့်ကျ အသံပြောစနစ်ဖြစ်ပြီး Live ဖုန်းခေါ်ဆိုမှု မဟုတ်ပါ။',
          textAlign: TextAlign.center),
      ]),
    )),
  );
}
