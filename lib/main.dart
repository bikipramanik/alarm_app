import 'package:flutter/material.dart';

import 'app/routes/app_pages.dart';

void main() {
  runApp(
    MaterialApp(
      title: "Application",
      initialRoute: AppPages.INITIAL,
      routes: AppPages.routes,
    ),
  );
}
