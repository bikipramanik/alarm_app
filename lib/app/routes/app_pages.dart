// ignore_for_file: constant_identifier_names

import 'package:flutter/material.dart';

import '../modules/home/views/home_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = Routes.home;
  static const INITIAL = Routes.home;

  static final Map<String, WidgetBuilder> routes = {
    _Paths.home: (context) => const HomeView(),
  };
}
