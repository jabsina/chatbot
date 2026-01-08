import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:flutter_gemini_bot/flutter_gemini_bot.dart';
import 'package:flutter_gemini_bot/models/chat_model.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  List<ChatModel> chatList = []; // Your list of ChatModel objects
  String apiKey = 'AIzaSyB_fyolJrYJ-1nre0NSOA8YV51rT042KvY';

  geminiCall() {
    Gemini.instance
        .prompt(parts: [Part.text('Write a story about a magic backpack')])
        .then((value) {
          print(value?.output);
          // chatList.add(value?.output);

        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:
          ListView.builder(itemCount:chatList.length,itemBuilder: (BuildContext context, int index) {
          return ListTile(
            title: Text("No text"),
          );
          },
          ),
      floatingActionButton: Row(
        children: [
          TextField(decoration: InputDecoration(border: OutlineInputBorder(), labelText: 'Password'),),
        ],
      ),
      // Column(
      //   mainAxisAlignment: MainAxisAlignment.center,
      //   crossAxisAlignment: CrossAxisAlignment.center,
      //   children: [
      //     ElevatedButton(
      //       onPressed: () {
      //         print("object");
      //         geminiCall();
      //       },
      //       child: Text("send"),
      //     ),
      //   ],
      // ),
      // FlutterGeminiChat(
      //   chatContext: 'example_context',
      //   chatList: chatList,
      //   apiKey: apiKey,
      //   onRecorderTap: (){
      //     geminiCall();
      //   },
      // ),
    );
  }
}
