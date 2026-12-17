import 'package:flutter/material.dart';

import '../models/book.dart';
import '../pages/app_pages.dart';
import 'kerangka_navigasi.dart';

class AppRoutes {
  static const beranda = '/',
      katalog = '/katalog',
      detail = '/buku/detail',
      keranjang = '/keranjang',
      tentang = '/tentang';
  static Map<String, WidgetBuilder> daftarRoute() => {
    beranda: (_) => const KerangkaNavigasi(),
    keranjang: (_) => const KeranjangPage(),
    tentang: (_) => const InformasiPage(),
  };
  static Route<dynamic>? bentukRoute(RouteSettings settings) =>
      settings.name == detail && settings.arguments is Book
      ? MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DetailBukuPage(book: settings.arguments! as Book),
        )
      : null;
  static Route<dynamic> routeTidakDikenal(RouteSettings settings) =>
      MaterialPageRoute<void>(
        builder: (_) => RuteTidakDikenal(nama: settings.name ?? ''),
      );
}
