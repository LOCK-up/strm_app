import 'dart:convert';
import 'package:http/http.dart' as http;

class APIService {
  // Fetching a random "Agent Tip" from a public REST API
  Future<String> fetchAgentTip() async {
    try {
      final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/todos/1'));

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        return "Daily Mission: ${data['title']}";
      } else {
        return "Could not load data.";
      }
    } catch (e) {
      return "No Internet Connection.";
    }
  }
}