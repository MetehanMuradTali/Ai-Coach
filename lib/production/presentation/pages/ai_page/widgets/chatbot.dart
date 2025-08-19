import 'package:ai_coach/production/presentation/pages/ai_page/widgets/loading_dialog_widget_ai.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_vertexai/firebase_vertexai.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;

// ------------------ custom syntax highlighter ------------------
// ------------------ custom syntax highlighter ------------------
class WrappingSyntaxHighlighter extends SyntaxHighlighter {
  @override
  TextSpan format(String source) {
    return TextSpan(
      text: source,
      style: const TextStyle(
        fontFamily: 'monospace',
        fontSize: 14,
        height: 1.4,
      ),
    );
  }
}

// uzun kelimelere görünmez kırılma ekle
String softWrapBreaks(String s) =>
    s.replaceAllMapped(RegExp(r'([/_\-.])'), (m) => '${m[0]}\u200B');

// ------------------ Math için custom InlineSyntax ------------------
class MathSyntax extends md.InlineSyntax {
  MathSyntax()
      : super(
          // 1) $$...$$ veya $...$
          // 2) Ya da '\' ile başlayan LaTeX komutları (ör: \lim, \frac, \sqrt ...)
          r'(\$\$.*?\$\$|\$.*?\$|\\[a-zA-Z]+(?:[_^{][^}]*[}]?)*[a-zA-Z0-9{}_^\\ ]*)',
        );

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final raw = match[0]!;
    // $ işaretlerini temizle (sadece latex içeriği bırak)
    final latex = raw.startsWith(r'$') ? raw.replaceAll(r'$', '') : raw;
    parser.addNode(md.Element.text('math', latex));
    return true;
  }
}

// ------------------ Math Builder (scrollable) ------------------
class MathBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Math.tex(
        element.textContent,
        textStyle: preferredStyle?.copyWith(fontSize: 16),
        mathStyle: MathStyle.text,
      ),
    );
  }
}

// ------------------ MessageRenderer (Markdown + Math) ------------------
class MessageRenderer extends StatelessWidget {
  final String text;

  const MessageRenderer({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return MarkdownBody(
      data: softWrapBreaks(text),
      softLineBreak: true,
      selectable: true,
      syntaxHighlighter: WrappingSyntaxHighlighter(),
      styleSheet: MarkdownStyleSheet(
        codeblockDecoration: BoxDecoration(
          color: const Color(0x11000000),
          borderRadius: BorderRadius.circular(8),
        ),
        p: const TextStyle(fontSize: 16, height: 1.5),
      ),
      builders: {
        'math': MathBuilder(),
      },
      inlineSyntaxes: [MathSyntax()],
    );
  }
}

// ------------------ ChatBot widget'ı ------------------
class ChatBot extends StatefulWidget {
  String chatbotText = "";
  ChatBot({super.key, required this.chatbotText});
  @override
  State<ChatBot> createState() => _ChatBotState();
}

class _ChatBotState extends State<ChatBot> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  final model =
      FirebaseAI.vertexAI().generativeModel(model: 'gemini-2.5-flash');
  List<Content> history = [];
  bool isAiAnswering = false;

  @override
  void initState() {
    // TODO: implement initState
    _messageController.text = widget.chatbotText;
    super.initState();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    if (_messageController.text.isNotEmpty) {
      setState(() {
        isAiAnswering = true;
      });
      final chat = model.startChat(history: history);
      Content prompt = Content.text(
          "${_messageController.text}. \n Cevap olarak sadece cevabın olduğu markdown'ı ver");
      final response = await chat.sendMessage(prompt);
      setState(() {
        _messages.addAll([
          {"role": "user", "text": "${_messageController.text}"},
          {"role": "model", "text": "${response.text!}"}
        ]);
        history.addAll([
          Content("user", [TextPart(_messageController.text)]),
          Content("model", [TextPart(response.text.toString())])
        ]);
        _messageController.clear();
        isAiAnswering = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 500,
      height: 600,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: EdgeInsetsGeometry.only(top: 10),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages.reversed.toList()[index];
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  child: Align(
                    alignment: msg["role"] == "user"
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: 400,
                      ),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: MessageRenderer(
                        text: softWrapBreaks(msg["text"] ?? ''),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 10,
          ),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Mesaj yazın...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    maxLines: null,
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  child: !isAiAnswering
                      ? IconButton(
                          icon: Icon(Icons.send, color: Colors.white),
                          onPressed: isAiAnswering ? null : _sendMessage,
                        )
                      : LoadingDialogAi(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
