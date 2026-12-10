import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:smart_grocery_ai/core/models/product.dart';

class AiService {
  AiService._();
  static final instance = AiService._();

  // TODO: Replace with your actual Gemini API Key or load from .env
  static const _apiKey = 'YOUR_GEMINI_API_KEY_HERE';
  
  GenerativeModel get _model => GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: _apiKey,
      );

  Future<String> chatWithAssistant(String userMessage, List<Map<String, String>> history) async {
    if (_apiKey == 'YOUR_GEMINI_API_KEY_HERE') {
      return "Hello! I am your AI assistant. To use me, please configure your Gemini API Key in the source code (lib/core/services/ai_service.dart).";
    }

    try {
      final chat = _model.startChat(
        history: history.map((msg) {
          final role = msg['role'] == 'user' ? 'user' : 'model';
          return Content(role, [TextPart(msg['content'] ?? '')]);
        }).toList(),
      );

      final response = await chat.sendMessage(Content.text(userMessage));
      return response.text ?? 'I could not process that request.';
    } catch (e) {
      return "I encountered an error: $e";
    }
  }

  Future<List<Map<String, dynamic>>> generateDietPlan(List<Product> availableProducts, String goal, int familySize) async {
    if (_apiKey == 'YOUR_GEMINI_API_KEY_HERE') {
      // Return a mock result if no API key is provided
      return [
        {
          "name": "Healthy Mock Plan",
          "products": availableProducts.take(3).map((p) => {"id": p.id, "qty": 1}).toList()
        }
      ];
    }

    final catalogString = availableProducts.map((p) => "${p.name} (ID: ${p.id}, Price: ${p.price})").join(', ');

    final prompt = '''
    You are an AI Diet Planner. The user wants a diet plan for the goal: "$goal" for a family size of $familySize.
    Here is the available catalog of products:
    $catalogString
    
    Please generate a list of recommended products from this catalog to fulfill the goal. 
    Return ONLY a valid JSON array of objects. Each object should have:
    - "id": the product ID
    - "qty": the recommended quantity (integer)
    - "reason": a short string explaining why it was chosen.
    
    Do not include markdown blocks, just the JSON.
    ''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '[]';
      
      final cleanedText = text.replaceAll('```json', '').replaceAll('```', '').trim();
      final List<dynamic> jsonList = jsonDecode(cleanedText);
      
      return jsonList.cast<Map<String, dynamic>>();
    } catch (e) {
      print("Diet planner error: $e");
      return [];
    }
  }
}
