import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class Search {
  final token = const Uuid().v4();

  Future<List<dynamic>> searchSuggestions(String query) async {
    if (query.isEmpty) return [];
    
    final encodedquery=Uri.encodeComponent(query);

    final url =
        'https://api.mapbox.com/search/searchbox/v1/suggest?q=$encodedquery&session_token=$token&access_token=pk.eyJ1IjoiamF5ZXNoMjAwNCIsImEiOiJjbWk2NDk0eWIwOHEzMmlzOWYyYmt2cGNoIn0.Fhabyr-c3VTA6NDHWvDsBw';
    final response = await http.get(Uri.parse(url));

    final data = jsonDecode(response.body);
    print(data);

    return data['suggestions'];
  }

  Future<List<double>> boxCoordinates(String suggestionId) async {
    final url =
        'https://api.mapbox.com/search/searchbox/v1/retrieve/$suggestionId?session_token=$token&access_token=pk.eyJ1IjoiamF5ZXNoMjAwNCIsImEiOiJjbWk2NDk0eWIwOHEzMmlzOWYyYmt2cGNoIn0.Fhabyr-c3VTA6NDHWvDsBw';
    final response = await http.get(Uri.parse(url));

    final data = jsonDecode(response.body);

    final coordinates = data['features'][0]['geometry']['coordinates'];
    print(coordinates);

    return [coordinates[1], coordinates[0]];
  }
}
