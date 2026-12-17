import 'package:flutter/material.dart';
import '../tubes/modul3_demo.dart';
class AppRoutes {
  static const beranda = '/';
  static const sensor = '/sensor/detail';
  static const tentang = '/tentang';
  static Map<String, WidgetBuilder> daftarRoute() => {
    beranda: (_) => const AgriShell(), tentang: (_) => const AboutPage(),
  };
  static Route<dynamic>? bentukRoute(RouteSettings settings) {
    if (settings.name == sensor && settings.arguments is String) {
      return MaterialPageRoute<void>(settings: settings,
        builder: (_) => SensorDetailPage(name: settings.arguments! as String));
    }
    return null;
  }
  static Route<dynamic> routeTidakDikenal(RouteSettings settings) =>
      MaterialPageRoute<void>(builder: (_) => UnknownPage(name: settings.name ?? ''));
}
