import 'package:flutter/material.dart';

import '../modules/home/views/home_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.HOME;

  static final Map<String, WidgetBuilder> routes = {
    _Paths.HOME: (context) => const HomeView(),
  };
}
