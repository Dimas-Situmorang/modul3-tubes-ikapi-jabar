import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../navigation/app_routes.dart';

class SensorPracticeModel extends ChangeNotifier {
  final Set<String> _favorites = {};
  int _readingsAdded = 0;
  Set<String> get favorites => Set.unmodifiable(_favorites);
  int get readingsAdded => _readingsAdded;
  void toggleFavorite(String name) {
    if (!_favorites.add(name)) _favorites.remove(name);
    notifyListeners();
  }
  void addReading() { _readingsAdded++; notifyListeners(); }
}

class TubesDemoApp extends StatelessWidget {
  const TubesDemoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'AgriSense',
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff27664d))),
    initialRoute: AppRoutes.beranda,
    routes: AppRoutes.daftarRoute(), onGenerateRoute: AppRoutes.bentukRoute,
    onUnknownRoute: AppRoutes.routeTidakDikenal,
  );
}

class AgriShell extends StatefulWidget {
  const AgriShell({super.key});
  @override
  State<AgriShell> createState() => _AgriShellState();
}
class _AgriShellState extends State<AgriShell> {
  int index = 0;
  final pages = const [HomePage(), SensorPage(), RecordsPage()];
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
    final wide = box.maxWidth >= 600;
    final count = context.select<SensorPracticeModel, int>((model) => model.readingsAdded);
    void select(int value) => setState(() => index = value);
    return Scaffold(
      appBar: AppBar(title: const Text('AgriSense')),
      drawer: NavigationDrawer(
        selectedIndex: index,
        onDestinationSelected: (value) { Navigator.pop(context); select(value); },
        children: const [
          Padding(padding: EdgeInsets.fromLTRB(28, 16, 16, 8), child: Text('Pemantauan Pertanian')),
          NavigationDrawerDestination(icon: Icon(Icons.dashboard_outlined), label: Text('Ringkasan')),
          NavigationDrawerDestination(icon: Icon(Icons.sensors_outlined), label: Text('Sensor')),
          NavigationDrawerDestination(icon: Icon(Icons.history), label: Text('Riwayat')),
          Padding(padding: EdgeInsets.fromLTRB(28, 18, 16, 4), child: Text('Menu pendukung')),
          NavigationDrawerDestination(icon: Icon(Icons.info_outline), label: Text('Tentang')),
        ],
      ),
      body: Row(children: [
        if (wide) NavigationRail(selectedIndex: index, labelType: NavigationRailLabelType.all,
          onDestinationSelected: select,
          destinations: [
            const NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: Text('Ringkasan')),
            const NavigationRailDestination(icon: Icon(Icons.sensors_outlined), selectedIcon: Icon(Icons.sensors), label: Text('Sensor')),
            NavigationRailDestination(icon: Badge(isLabelVisible: count > 0, label: Text(count.toString()), child: const Icon(Icons.history)), selectedIcon: const Icon(Icons.history), label: const Text('Riwayat')),
          ]),
        Expanded(child: IndexedStack(index: index, children: pages)),
      ]),
      bottomNavigationBar: wide ? null : NavigationBar(selectedIndex: index, onDestinationSelected: select,
        destinations: [
          const NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Beranda'),
          const NavigationDestination(icon: Icon(Icons.sensors_outlined), selectedIcon: Icon(Icons.sensors), label: 'Sensor'),
          NavigationDestination(icon: Badge(isLabelVisible: count > 0, label: Text(count.toString()), child: const Icon(Icons.history)), selectedIcon: const Icon(Icons.history), label: 'Riwayat'),
        ]),
    );
  });
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<SensorPracticeModel>();
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Pantau kondisi lahan', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const Text('Kabupaten Bandung'),
      const Card(child: ListTile(leading: Icon(Icons.water_drop), title: Text('Kelembapan tanah'), trailing: Text('68%'))),
      Text('Sensor favorit: ' + model.favorites.length.toString()),
      Text('Pembacaan baru: ' + model.readingsAdded.toString()),
      const SizedBox(height: 8),
      ...model.favorites.map((name) => Card(child: ListTile(leading: const Icon(Icons.star), title: Text(name)))),
    ]);
  }
}

class SensorPage extends StatefulWidget {
  const SensorPage({super.key});
  @override
  State<SensorPage> createState() => _SensorPageState();
}
class _SensorPageState extends State<SensorPage> {
  bool loading = false;
  Future<void> saveReading() async {
    setState(() => loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    context.read<SensorPracticeModel>().addReading();
    setState(() => loading = false);
  }
  @override
  Widget build(BuildContext context) => DefaultTabController(length: 3, child: Column(children: [
    const TabBar(tabs: [Tab(text: 'Kelembapan'), Tab(text: 'Suhu'), Tab(text: 'Kualitas tanah')]),
    Expanded(child: TabBarView(children: [
      sensorList(context, ['Kelembapan Lahan Utara','Kelembapan Lahan Selatan']),
      sensorList(context, ['Suhu Lahan Utara','Suhu Lahan Selatan']),
      sensorList(context, ['pH Lahan Utara','pH Lahan Selatan']),
    ])),
    Padding(padding: const EdgeInsets.all(12), child: FilledButton.icon(
      onPressed: loading ? null : saveReading,
      icon: loading ? const SizedBox(width: 18,height: 18,child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.sync),
      label: Text(loading ? 'Menyimpan...' : 'Simpan pembacaan'))),
  ]));
  Widget sensorList(BuildContext context, List<String> names) => ListView(children: names.map((name) {
    final favorite = context.watch<SensorPracticeModel>().favorites.contains(name);
    return Card(child: ListTile(leading: const Icon(Icons.sensors), title: Text(name), subtitle: const Text('Aktif'),
      trailing: IconButton(icon: Icon(favorite ? Icons.star : Icons.star_border),
        onPressed: () => context.read<SensorPracticeModel>().toggleFavorite(name)),
      onTap: () => Navigator.pushNamed(context, AppRoutes.sensor, arguments: name)));
  }).toList());
}

class RecordsPage extends StatelessWidget {
  const RecordsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<SensorPracticeModel>();
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Riwayat pembacaan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      Text('Jumlah baru: ' + model.readingsAdded.toString()),
      const SizedBox(height: 8), const Text('Sensor favorit'),
      ...model.favorites.map((name) => Card(child: ListTile(leading: const Icon(Icons.star), title: Text(name)))),
      if (model.favorites.isEmpty) const Text('Tandai sensor dari tab Sensor untuk melihat daftar di sini.'),
    ]);
  }
}
class SensorDetailPage extends StatelessWidget {
  const SensorDetailPage({super.key, required this.name});
  final String name;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Detail Sensor')),
    body: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(name, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 12), const Text('Lokasi: Kabupaten Bandung'), const Text('Status: Aktif'),
    ])));
}
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Tentang AgriSense')),
    body: const Center(child: Text('Aplikasi pemantauan sensor pertanian.')));
}
class UnknownPage extends StatelessWidget {
  const UnknownPage({super.key, required this.name});
  final String name;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Route tidak dikenal')),
    body: Center(child: Text('Route ' + name + ' tidak terdaftar.')));
}
