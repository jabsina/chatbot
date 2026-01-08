import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';

class ChatBot extends StatefulWidget {
  const ChatBot({super.key});

  @override
  State<ChatBot> createState() => _ChatBotState();
}

class _ChatBotState extends State<ChatBot> {
  List<Map<String, dynamic>> messages = [];
  bool isLoading = false;
  TextEditingController inputTextEditingController = TextEditingController();
  ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    inputTextEditingController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Gemini call with typewriter animation
  void geminiCall(String prompt) async {
    setState(() => isLoading = true);

    try {
      final response = await Gemini.instance.prompt(parts: [Part.text(prompt)]);

      if (response != null && response.output != null) {
        String fullText = response.output.toString();
        List<String> words = fullText.split(' ');

        String animatedText = "";
        DateTime time = DateTime.now();

        messages.add({
          "text": "",
          "isUser": false,
          "timestamp": time,
        });

        for (int i = 0; i < words.length; i++) {
          await Future.delayed(Duration(milliseconds: 80));
          animatedText += (i == 0 ? '' : ' ') + words[i];

          setState(() {
            messages[messages.length - 1] = {
              "text": animatedText,
              "isUser": false,
              "timestamp": time,
            };
          });

          _scrollToBottom();
        }
      }
    } catch (e) {
      setState(() {
        messages.add({
          "text": "⚠️ Error: Failed to get response. Try again later.",
          "isUser": false,
          "timestamp": DateTime.now(),
        });
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget chatBubble(String text, bool isUser, DateTime timestamp) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Column(
          crossAxisAlignment:
          isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (isUser)
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  text,
                  style: TextStyle(color: Colors.white, fontSize: 15),
                ),
              )
            else
              Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                ),
              ),
            SizedBox(height: 4),
            Text(
              "${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}",
              style: TextStyle(color: Colors.white38, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.black26,
        title: Text(
          "NodeGPT",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
            fontSize: 25,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child:
              messages.isEmpty
                  ? Center(
                child: Text(
                  "What can I help with?",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              )
            :  ListView.builder(
                controller: _scrollController,
                itemCount: messages.length,
                padding: EdgeInsets.symmetric(vertical: 10),
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  return chatBubble(
                    msg['text'],
                    msg['isUser'],
                    msg['timestamp'] ?? DateTime.now(),
                  );
                },
              ),
            ),
            Container(
              padding: EdgeInsets.all(8),
              color: Colors.grey.shade900,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: inputTextEditingController,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.grey.shade800,
                        hintText: "Type your message...",
                        hintStyle: TextStyle(color: Colors.white54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                      ),
                      onSubmitted: (_) => sendUserMessage(),
                    ),
                  ),
                  SizedBox(width: 8),
                  isLoading
                      ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2,color: Colors.white,),
                  )
                      : CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: Icon(Icons.arrow_upward_outlined, color: Colors.black),
                      onPressed: sendUserMessage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void sendUserMessage() {
    final text = inputTextEditingController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({
        "text": text,
        "isUser": true,
        "timestamp": DateTime.now(),
      });
    });

    geminiCall(text);
    inputTextEditingController.clear();
    _scrollToBottom();
  }
}
