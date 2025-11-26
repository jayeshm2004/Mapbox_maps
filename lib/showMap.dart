import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:practice/directions.dart';
import 'package:practice/location.dart';
import 'package:practice/permission.dart';
import 'package:practice/search.dart';

class Showmap extends StatefulWidget {
  const Showmap({super.key});

  @override
  State<Showmap> createState() => _ShowmapState();
}

class _ShowmapState extends State<Showmap> {
  MapboxMap? map;
  PolylineAnnotationManager? polylineAnnotationManager;
  PointAnnotationManager? pointAnnotationManager;
  PointAnnotationManager? sourceAnnotationManager;
  PointAnnotationManager? destinationAnnotationManager;
  bool showRouteButton = false;
  LocationService location = LocationService();
  final TextEditingController sourceController = TextEditingController();
  final TextEditingController destinationController = TextEditingController();
  final Search search = Search();
  List<dynamic> sourceSuggestions = [];
  List<dynamic> destinationSuggestions = [];
  double? srcLat, srcLng;
  double? destLat, destLng;

  Future<Uint8List> image() async {
    final ByteData bytes = await rootBundle.load("assets/img_1.png");
    return bytes.buffer.asUint8List();
  }

  Future<Uint8List> image2() async {
    final ByteData bytes = await rootBundle.load("assets/img.png");
    return bytes.buffer.asUint8List();
  }

  Future<void> addBuilding() async {
    await map!.style.addLayer(
      FillExtrusionLayer(
        id: "3d-buildings",
        sourceId: "composite",
        sourceLayer: "building",
        fillExtrusionColor: Colors.grey.value,
        fillExtrusionOpacity: 0.6,
        fillExtrusionHeight: 30.0,
        fillExtrusionBase: 0.0,
      ),
    );
  }

  Future<void> drawRoute(List coords) async {
    if (polylineAnnotationManager == null) return;

    final List<Position> points = coords.map<Position>((c) {
      return Position(c[0], c[1]);
    }).toList();

    await polylineAnnotationManager!.deleteAll();

    await polylineAnnotationManager!.create(
      PolylineAnnotationOptions(
        geometry: LineString(coordinates: points),
        lineColor: Colors.blue.value,
        lineWidth: 5.0,
        lineOpacity: 0.5,
      ),
    );
  }

  // Future<void> showMarkers(double lat, double lng) async {
  //   await map!.style.addStyleImage("user-marker-image", marker);
  //   await map!.style.addSource(
  //     GeoJsonSource(
  //       id: "user-marker-source",
  //       data: jsonEncode({
  //         "type": "Feature",
  //         "geometry": {
  //           "type": "Point",
  //           "coordinates": [lng, lat],
  //         },
  //       }),
  //     ),
  //   );
  //
  //   await map!.style.addLayer(
  //     SymbolLayer(
  //       id: "user-marker-layer",
  //       sourceId: "user-marker-source",
  //       iconImage: "marker-11",
  //       iconSize: 1.5,
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            MapWidget(
              cameraOptions: CameraOptions(
                center: Point(coordinates: Position(77.216721, 28.644800)),
                zoom: 15.5,
                pitch: 60,
                bearing: 245,
              ),
              onMapCreated: (controller) async {
                map = controller;

                await map!.style.setStyleURI("mapbox://styles/mapbox/dark-v11");
              },
              onStyleLoadedListener: (StyleLoadedEventData data) async {
                final permission = LocationPermission();
                bool granted = await permission.getPermission();

                if (!granted) {
                  print("permission denied");
                }

                await addBuilding();

                final now = await location.getCurrentLocation();
                if (now != null) {
                  final lat = now.latitude;
                  final lng = now.longitude;
                  final Uint8List imageData = await image();

                  pointAnnotationManager = await map!.annotations
                      .createPointAnnotationManager();

                  PointAnnotationOptions pointAnnotationOptions =
                      PointAnnotationOptions(
                        geometry: Point(coordinates: Position(lng, lat)),
                        image: imageData,
                        iconSize: 0.2,
                      );
                  pointAnnotationManager?.create(pointAnnotationOptions);
                  map!.setCamera(
                    CameraOptions(
                      center: Point(coordinates: Position(lng, lat)),
                      zoom: 15,
                      pitch: 45.0,
                    ),
                  );
                }
                polylineAnnotationManager = await map!.annotations
                    .createPolylineAnnotationManager();
              },
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextField(
                          controller: sourceController,
                          textAlign: TextAlign.start,
                          showCursor: true,
                          decoration: InputDecoration(
                            fillColor: Colors.white,
                            filled: true,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            hintText: "Source",
                            hintStyle: TextStyle(color: Colors.grey),
                          ),
                          onChanged: (value) async {
                            sourceSuggestions = await search.searchSuggestions(
                              sourceController.text.toString(),
                            );
                            setState(() {});
                          },
                        ),

                        const SizedBox(height: 20),
                        TextField(
                          controller: destinationController,
                          textAlign: TextAlign.start,
                          showCursor: true,
                          decoration: InputDecoration(
                            fillColor: Colors.white,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            filled: true,
                            hintText: "Destination",
                            hintStyle: TextStyle(color: Colors.grey),
                          ),
                          onChanged: (value) async {
                            destinationSuggestions = await search
                                .searchSuggestions(
                                  destinationController.text.toString(),
                                );
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 30),
            if (sourceSuggestions.isNotEmpty)
              Positioned(
                top: 220,
                left: 16,
                right: 16,
                child: Container(
                  height: 300,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ListView.builder(
                    itemCount: sourceSuggestions.length,
                    itemBuilder: (context, index) {
                      final s = sourceSuggestions[index];

                      return ListTile(
                        title: Text(s["name"]),
                        subtitle: Text(s["place_formatted"] ?? ""),
                        onTap: () async {
                          sourceController.text = s["name"];

                          final coords = await search.boxCoordinates(
                            s["mapbox_id"],
                          );

                          srcLat = coords[0];
                          srcLng = coords[1];

                          final Uint8List imageData = await image2();

                          sourceAnnotationManager ??= await map!.annotations
                              .createPointAnnotationManager();

                          await sourceAnnotationManager!.deleteAll();

                          setState(() {
                            sourceSuggestions = [];

                            sourceAnnotationManager!.create(
                              PointAnnotationOptions(
                                geometry: Point(
                                  coordinates: Position(srcLng!, srcLat!),
                                ),
                                image: imageData,
                                iconSize: 0.25,
                              ),
                            );
                            map!.setCamera(
                              CameraOptions(
                                center: Point(
                                  coordinates: Position(srcLng!, srcLat!),
                                ),
                              ),
                            );
                          });
                        },
                      );
                    },
                  ),
                ),
              ),
            if (destinationSuggestions.isNotEmpty)
              Positioned(
                top: 220,
                left: 16,
                right: 16,
                child: Container(
                  height: 300,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ListView.builder(
                    itemCount: destinationSuggestions.length,
                    itemBuilder: (context, index) {
                      final s = destinationSuggestions[index];

                      return ListTile(
                        title: Text(s["name"]),
                        subtitle: Text(s["place_formatted"] ?? ""),
                        onTap: () async {
                          destinationController.text = s["name"];

                          final coords = await search.boxCoordinates(
                            s["mapbox_id"],
                          );

                          destLat = coords[0];
                          destLng = coords[1];

                          final Uint8List imageData = await image2();

                          destinationAnnotationManager ??= await map!
                              .annotations
                              .createPointAnnotationManager();

                          await destinationAnnotationManager!.deleteAll();

                          setState(() {
                            destinationSuggestions = [];
                          });

                          destinationAnnotationManager!.create(
                            PointAnnotationOptions(
                              geometry: Point(
                                coordinates: Position(destLng!, destLat!),
                              ),
                              image: imageData,
                              iconSize: 0.25,
                            ),
                          );


                          map!.setCamera(
                            CameraOptions(
                              center: Point(
                                coordinates: Position(destLng!, destLat!),
                              ),
                            ),
                          );

                          showRouteButton = true;
                        },
                      );
                    },
                  ),
                ),
              ),

            if (showRouteButton)
              Positioned(
                bottom: 10,
                left: 220,
                right: 16,
                child: ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(Colors.purple),
                    padding: WidgetStateProperty.all(
                      EdgeInsets.symmetric(vertical: 16),
                    ),
                    shape: WidgetStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  onPressed: () async {
                    if (srcLat != null && destLat != null) {
                      final dir = Directions();
                      final route = await dir.getRoutes(
                        srcLat!,
                        srcLng!,
                        destLat!,
                        destLng!,
                      );

                      await drawRoute(route);
                    }

                  },
                  child: Text("Show Directions",style: TextStyle(color: Colors.white),),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
