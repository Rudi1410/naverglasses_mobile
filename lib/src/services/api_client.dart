import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  final String base;
  final String apiKey;
  ApiClient({required this.base, required this.apiKey});

  Map<String,String> get _h => {'X-API-Key': apiKey, 'Content-Type':'application/json'};

  Future<Map<String,dynamic>> getJson(String path) async {
    final r = await http.get(Uri.parse('$base$path'), headers: _h);
    return jsonDecode(r.body) as Map<String,dynamic>;
    }

  Future<void> postJson(String path, Map<String,dynamic> body) async {
    await http.post(Uri.parse('$base$path'), headers:_h, body: jsonEncode(body));
  }
}
