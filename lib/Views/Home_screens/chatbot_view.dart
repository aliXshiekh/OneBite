import 'package:flutter/material.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/ViewModels/chatbot_viewModel.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class ChatbotView extends StatefulWidget {
  const ChatbotView({super.key});

  @override
  State<ChatbotView> createState() => _ChatbotViewState();
}

class _ChatbotViewState extends State<ChatbotView> {

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // This helper scrolls the list to the bottom whenever a new message arrives
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<ChatbotViewModel>(context);

    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        title: const Text("OneBite AI Support", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: MyColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // 1. The Message List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: viewModel.messages.length,
              itemBuilder: (context, index) {
                final message = viewModel.messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),

          // 2. Typing Indicator (Shows when AI is thinking)
          if (viewModel.isTyping)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text("OneBite AI is typing...", style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
            ),

          // 3. Input Area
          _buildInputArea(viewModel),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: message.isUser ? MyColors.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(message.isUser ? 15 : 0),
            bottomRight: Radius.circular(message.isUser ? 0 : 15),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
        ),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: message.isUser
            ? Text(message.text, style: const TextStyle(color: Colors.white))
            : MarkdownBody(data: message.text), // AI responses can have bold text/lists!
      ),
    );
  }

  Widget _buildInputArea(ChatbotViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: "Ask about your order...",
                border: InputBorder.none,
              ),
              onSubmitted: (_) => _handleSend(viewModel),
            ),
          ),
          IconButton(
            icon: Icon(Icons.send, color: MyColors.primary),
            onPressed: () => _handleSend(viewModel),
          ),
        ],
      ),
    );
  }

  void _handleSend(ChatbotViewModel viewModel) {
    final text = _controller.text;
    if (text.isNotEmpty) {
      viewModel.sendMessage(text);
      _controller.clear();
      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
    }
  }
}
