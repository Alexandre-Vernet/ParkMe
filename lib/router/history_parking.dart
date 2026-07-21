import 'package:flutter/material.dart';

class HistoryParking extends StatefulWidget {
  const HistoryParking({super.key});

  @override
  State createState() => HistoryParkingState();
}

class HistoryParkingState extends State<HistoryParking> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Historique")),
      body: Center(child: Text("coucou")),
    );
  }
}
