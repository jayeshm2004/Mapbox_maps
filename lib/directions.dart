import 'dart:convert';

import 'package:http/http.dart' as http;

class Directions {
  Future<List<List<double>>> getRoutes(
    double srcLat,
    double srcLng,
    double destLat,
    double destLng,
  ) async {
    final staticURL =
        'https://api.mapbox.com/directions/v5/mapbox/driving-traffic/$srcLng,$srcLat;$destLng,$destLat?geometries=geojson&access_token=pk.eyJ1IjoiamF5ZXNoMjAwNCIsImEiOiJjbWk2NDk0eWIwOHEzMmlzOWYyYmt2cGNoIn0.Fhabyr-c3VTA6NDHWvDsBw';
    final response = await http.get(Uri.parse(staticURL));

    final data = jsonDecode(response.body);

    final route = data['routes'][0]['geometry']['coordinates'];
    print(route);
    return (route as List)
        .map<List<double>>((item) => List<double>.from(item))
        .toList();
  }
}
