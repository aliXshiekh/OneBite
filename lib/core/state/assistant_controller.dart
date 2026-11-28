import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../../data/models/menu.dart';
import '../tenant/restaurant.dart';

class AssistantMessage {
  AssistantMessage(this.text, {required this.fromUser}) : at = DateTime.now();
  final String text;
  final bool fromUser;
  final DateTime at;
}

/// In-app food assistant. Uses an LLM when an API key is configured and falls
/// back to answering from the live menu, so it always works.
class AssistantController extends ChangeNotifier {
  final List<AssistantMessage> _messages = [];
  bool _typing = false;

  List<AssistantMessage> get messages => List.unmodifiable(_messages);
  bool get typing => _typing;

  String get _key =>
      dotenv.isInitialized ? (dotenv.env['GROQ_API_KEY'] ?? '').trim() : '';

  void reset() {
    _messages.clear();
    notifyListeners();
  }

  Future<void> send(
    String text,
    Restaurant r,
    List<MenuCategory> cats,
    List<MenuItem> items,
  ) async {
    final q = text.trim();
    if (q.isEmpty || _typing) return;
    _messages.add(AssistantMessage(q, fromUser: true));
    _typing = true;
    notifyListeners();

    String answer;
    try {
      answer = _key.isEmpty
          ? _local(q, r, cats, items)
          : await _remote(q, r, cats, items);
    } catch (_) {
      answer = _local(q, r, cats, items);
    }
    _messages.add(AssistantMessage(answer, fromUser: false));
    _typing = false;
    notifyListeners();
  }

  String _menuText(
    Restaurant r,
    List<MenuCategory> cats,
    List<MenuItem> items,
  ) {
    final b = StringBuffer();
    for (final c in cats) {
      final inCat = items.where((i) => i.categoryId == c.id && i.isAvailable);
      if (inCat.isEmpty) continue;
      b.writeln('${c.name}:');
      for (final i in inCat) {
        b.writeln(
          '- ${i.name} (${r.money(i.price)})${i.description.isEmpty ? '' : ': ${i.description}'}',
        );
      }
    }
    return b.toString();
  }

  String _policy(Restaurant r) {
    final p = StringBuffer('Delivery fee: ${r.money(r.deliveryFee)}.');
    if (r.freeDeliveryAbove > 0)
      p.write(' Free delivery above ${r.money(r.freeDeliveryAbove)}.');
    if (r.discountPercent > 0)
      p.write(' ${r.discountPercent.toStringAsFixed(0)}% discount on orders.');
    if (r.minOrder > 0) p.write(' Minimum order ${r.money(r.minOrder)}.');
    p.write(r.isOpen ? ' We are open now.' : ' We are currently closed.');
    return p.toString();
  }

  Future<String> _remote(
    String q,
    Restaurant r,
    List<MenuCategory> cats,
    List<MenuItem> items,
  ) async {
    final history = _messages.length > 12
        ? _messages.sublist(_messages.length - 12)
        : _messages;
    final res = await http
        .post(
          Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
          headers: {
            'Authorization': 'Bearer $_key',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': 'llama-3.1-8b-instant',
            'temperature': 0.5,
            'max_tokens': 400,
            'messages': [
              {
                'role': 'system',
                'content':
                    'You are the friendly ordering assistant of "${r.name}". '
                    'Answer briefly using ONLY this information. If something is not covered, '
                    'say you are not sure and suggest contacting the restaurant'
                    '${r.phone.isEmpty ? '' : ' on ${r.phone}'}.\n\n'
                    'MENU:\n${_menuText(r, cats, items)}\nPOLICIES: ${_policy(r)}',
              },
              for (final m in history)
                {'role': m.fromUser ? 'user' : 'assistant', 'content': m.text},
            ],
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw 'status ${res.statusCode}';
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return ((data['choices'] as List).first['message']['content'] as String)
        .trim();
  }

  /// Rule-based answers from the live menu (used when no LLM is available).
  String _local(
    String q,
    Restaurant r,
    List<MenuCategory> cats,
    List<MenuItem> items,
  ) {
    final s = q.toLowerCase();
    final avail = items.where((i) => i.isAvailable).toList();

    // A specific dish mentioned?
    for (final i in avail) {
      if (s.contains(i.name.toLowerCase())) {
        return '${i.name} is ${r.money(i.price)}.'
            '${i.description.isEmpty ? '' : ' ${i.description}'}'
            '${i.prepTime.isEmpty ? '' : ' Ready in about ${i.prepTime}.'}';
      }
    }
    // A category mentioned?
    for (final c in cats) {
      if (s.contains(c.name.toLowerCase())) {
        final list = avail.where((i) => i.categoryId == c.id).toList();
        if (list.isEmpty) return 'We have no ${c.name} available right now.';
        return 'Our ${c.name}: ${list.map((i) => '${i.name} (${r.money(i.price)})').join(', ')}.';
      }
    }
    if (RegExp(r'deliver|fee|charge|free|discount|offer|minimum').hasMatch(s))
      return _policy(r);
    if (RegExp(r'open|close|hour|time').hasMatch(s)) {
      return r.isOpen
          ? 'We are open and taking orders right now.'
          : 'We are closed at the moment.';
    }
    if (RegExp(r'menu|what|food|eat|have|categor').hasMatch(s)) {
      if (cats.isEmpty)
        return 'The menu is being updated. Please check back soon.';
      return 'We serve ${cats.map((c) => c.name).join(', ')}. Ask about any of them for details.';
    }
    if (RegExp(r'cheap|budget|low|afford').hasMatch(s) && avail.isNotEmpty) {
      final sorted = [...avail]..sort((a, b) => a.price.compareTo(b.price));
      return 'Our most affordable picks: ${sorted.take(3).map((i) => '${i.name} (${r.money(i.price)})').join(', ')}.';
    }
    if (RegExp(r'contact|phone|call|address|where').hasMatch(s)) {
      final parts = [
        if (r.phone.isNotEmpty) 'Phone: ${r.phone}',
        if (r.address.isNotEmpty) 'Address: ${r.address}',
      ];
      if (parts.isNotEmpty) return parts.join('\n');
    }
    if (RegExp(r'hi|hello|hey|salam|assalam').hasMatch(s)) {
      return 'Hello! Welcome to ${r.name}. Ask me about our menu, prices or delivery.';
    }
    return 'I can help with our menu, prices, delivery and offers. Try asking "What burgers do you have?"';
  }
}
