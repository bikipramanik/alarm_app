// ignore_for_file: constant_identifier_names

part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const home = _Paths.home;
  static const HOME = _Paths.home;
}

abstract class _Paths {
  _Paths._();
  static const home = '/home';
}
