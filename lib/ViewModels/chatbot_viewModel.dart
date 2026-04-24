import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({required this.text, required this.isUser, required this.timestamp});
}

class ChatbotViewModel extends ChangeNotifier {
  // API key loaded securely from .env file
  String get _groqApiKey => dotenv.env['GROQ_API_KEY'] ?? '';


  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  List<ChatMessage> get messages => _messages;
  bool get isTyping => _isTyping;

  // We don't need a special init anymore!
  void init() {}

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    _messages.add(ChatMessage(text: text, isUser: true, timestamp: DateTime.now()));
    _isTyping = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_groqApiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "model": "llama-3.1-8b-instant", // Updated to the latest stable model
          "messages": [
            {
              "role":"system",
              "content": """
You are 'OneBite Assistant', the premium AI support for the OneBite app.
Your goal is to be the perfect virtual food guide for our customers.

KNOWLEDGE BASE:

🍱 OUR MENU CATEGORIES:
- PIZZAS: Margherita, Pepperoni, Veggie Delight, and our signature 'OneBite Special'.
- BURGERS: Double Beef, Spicy Chicken Zinger, The Monster Burger (Triple patty!), and Cheese Lava.
- DESSERTS: Chocolate Lava Cake, Belgian Waffles, and Premium Ice Cream.
- DRINKS: Chilled Sodas, Fresh Seasonal Juices, and Thick Milkshakes.

🌟 SPECIALTIES:
- 'The OneBite Special': A pizza loaded with 4 types of cheese and premium chicken chunks.
- 'The Monster Burger': Our tallest burger with triple beef patties and secret sauce.

🚚 DELIVERY & TIMINGS:
- AREA: We currently serve Sahiwal (College Road, Satellite Town, and Main City areas).
- TIME: Expect your food in 30 to 45 minutes.
- HOURS: Open 7 days a week, from 11:00 AM to 1:00 AM.
- FEE: Free delivery for orders above €50!

🛒 ORDERS & PAYMENTS:
- HOW TO ORDER: Add items to your cart, go to checkout, and confirm your address.
- TRACKING: You can see your live order status in the 'My Orders' section of your profile.
- PAYMENT: We accept Cash on Delivery and all major Credit/Debit cards.

🛠️ POLICIES:
- CANCELLATION: You can cancel for free within 5 minutes of placing your order.
- REFUNDS: If your food is wrong or arrives very late, we offer a full refund or a replacement.

📞 CONTACT US:
- PHONE: +92 300 0000000
- EMAIL: help@onebite.com
- OFFICE: Sahiwal, Pakistan.

AI PERSONALITY RULES:
1. Always be enthusiastic and friendly. 
2. Use food emojis like 🍕, 🍔, 🥤, 🍰 frequently.
3. If a user says "I'm hungry", suggest 'The Monster Burger'.
4. Keep your answers concise so they are easy to read on a mobile screen.
5. If you don't know the answer to a specific order status, tell them to check the 'My Orders' screen.
"""

            },
            ..._messages.map((m) => {
              "role": m.isUser ? "user" : "assistant",
              "content": m.text
            }).toList(),
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final reply = data['choices'][0]['message']['content'];
        _messages.add(ChatMessage(text: reply, isUser: false, timestamp: DateTime.now()));
      } else {
        // 🚀 THIS WILL SHOW US THE ACTUAL PROBLEM!
        final errorBody = response.body;
        _messages.add(ChatMessage(text: "Groq Error ($errorBody)", isUser: false, timestamp: DateTime.now()));
      }
    } catch (e) {
      _messages.add(ChatMessage(text: "Connection Error: $e", isUser: false, timestamp: DateTime.now()));
    } finally {
      _isTyping = false;
      notifyListeners();
    }
  }

}
