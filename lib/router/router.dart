import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:park_me/router/history_parking.dart';
import 'package:park_me/router/map.dart';

import '../customNavigationBar.dart';

final router = GoRouter(
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return Scaffold(
          body: child,
          bottomNavigationBar: CustomNavigationBar(),
        );
      },
      routes: [
        GoRoute(
          path: "/",
          builder: (context, state) {
            return Map();
          },
        ),
        GoRoute(
          path: "/history-parking",
          builder: (context, state) {
            return HistoryParking();
          },
        ),
      ],
    ),
  ],
);
