import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/backend_ai_service.dart';

class AIChatScreen extends ConsumerStatefulWidget {
  const AIChatScreen({super.key});

  @override
  ConsumerState<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends ConsumerState<AIChatScreen>
    with TickerProviderStateMixin {

  final TextEditingController _msgController = TextEditingController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  bool _isLoading = false;

  List<Map<String, String>> messages = [];

  Future<void> sendMessage() async {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    // Add user message
    messages.add({"role": "user", "text": text});
    _listKey.currentState?.insertItem(messages.length - 1);

    _msgController.clear();
    setState(() => _isLoading = true);

    final aiService = BackendAIService();
    final response = await aiService.sendAction("Chat", text);

    setState(() => _isLoading = false);

    await _animateAIResponse(response);
  }

  Future<void> _animateAIResponse(String fullText) async {
    messages.add({"role": "ai", "text": ""});
    final index = messages.length - 1;

    _listKey.currentState?.insertItem(index);

    for (int i = 0; i <= fullText.length; i++) {
      await Future.delayed(const Duration(milliseconds: 15));
      setState(() {
        messages[index]["text"] = fullText.substring(0, i);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6F9),

      appBar: AppBar(
        title: const Text("AI Assistant 🤖"),
        centerTitle: true,
        elevation: 0,
      ),

      body: Column(
        children: [

          Expanded(
            child: AnimatedList(
              key: _listKey,
              initialItemCount: messages.length,
              padding: const EdgeInsets.all(12),
              itemBuilder: (context, index, animation) {
                final msg = messages[index];
                final isUser = msg["role"] == "user";

                return SizeTransition(
                  sizeFactor: animation,
                  child: Align(
                    alignment:
                    isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(maxWidth: 260),
                      decoration: BoxDecoration(
                        color: isUser
                            ? Colors.deepPurple
                            : const Color(0xFFEDE7F6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        msg["text"]!,
                        style: TextStyle(
                          color: isUser ? Colors.white : Colors.black87,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(color: Colors.deepPurple),
            ),

          Container(
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    decoration: InputDecoration(
                      hintText: "Ask something...",
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.deepPurple,
                  child: IconButton(
                    onPressed: _isLoading ? null : sendMessage,
                    icon: const Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}