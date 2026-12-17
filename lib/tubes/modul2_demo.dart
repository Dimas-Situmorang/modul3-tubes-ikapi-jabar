import 'package:flutter/material.dart';

class TubesDemoApp extends StatelessWidget {
  const TubesDemoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'AgriSense',
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff27664d))),
    initialRoute: '/', routes: {'/': (_) => const AgriShell(), '/sensor': (_) => const SensorDetailPage()},
    onGenerateRoute: (settings) => MaterialPageRoute<void>(builder: (_) => UnknownPage(name: settings.name ?? '')),
  );
}

class AgriShell extends StatefulWidget {
  const AgriShell({super.key});
  @override
  State<AgriShell> createState() => _AgriShellState();
}
class _AgriShellState extends State<AgriShell> {
  int index = 0;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
    final wide = box.maxWidth >= 600;
    const pages = [AgriHomePage(), SensorListPage(), ReadingHistoryPage()];
    return Scaffold(
      appBar: AppBar(title: const Text('AgriSense')),
      drawer: NavigationDrawer(children: [
        const Padding(padding: EdgeInsets.all(20), child: Text('Pemantauan Pertanian')),
        NavigationDrawerDestination(icon: const Icon(Icons.dashboard_outlined), label: const Text('Ringkasan')),
        NavigationDrawerDestination(icon: const Icon(Icons.sensors_outlined), label: const Text('Sensor')),
        NavigationDrawerDestination(icon: const Icon(Icons.history), label: const Text('Riwayat')),
        ListTile(leading: const Icon(Icons.info_outline), title: const Text('Tentang'), onTap: () {
          Navigator.pop(context); Navigator.pushNamed(context, '/sensor');
        }),
      ], onDestinationSelected: (i) { Navigator.pop(context); setState(() => index = i); }),
      body: Row(children: [
        if (wide) NavigationRail(selectedIndex: index, labelType: NavigationRailLabelType.all,
          onDestinationSelected: (i) => setState(() => index = i),
          destinations: const [
            NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: Text('Ringkasan')),
            NavigationRailDestination(icon: Icon(Icons.sensors_outlined), selectedIcon: Icon(Icons.sensors), label: Text('Sensor')),
            NavigationRailDestination(icon: Icon(Icons.history), selectedIcon: Icon(Icons.history), label: Text('Riwayat')),
          ]),
        Expanded(child: IndexedStack(index: index, children: pages)),
      ]),
      bottomNavigationBar: wide ? null : NavigationBar(selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Ringkasan'),
          NavigationDestination(icon: Icon(Icons.sensors_outlined), selectedIcon: Icon(Icons.sensors), label: 'Sensor'),
          NavigationDestination(icon: Icon(Icons.history), selectedIcon: Icon(Icons.history), label: 'Riwayat'),
        ]),
    );
  });
}
class AgriHomePage extends StatelessWidget {
  const AgriHomePage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: const [
    Text('Pantau kondisi lahan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    SizedBox(height: 5), Text('Kabupaten Bandung'),
    Card(child: ListTile(leading: Icon(Icons.water_drop), title: Text('Kelembapan tanah'), trailing: Text('68%'))),
    Card(child: ListTile(leading: Icon(Icons.thermostat), title: Text('Suhu lahan'), trailing: Text('27 °C'))),
  ]);
}
class SensorListPage extends StatelessWidget {
  const SensorListPage({super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(length: 2, child: Column(children: [
    const TabBar(tabs: [Tab(text: 'Lahan Utara'), Tab(text: 'Lahan Selatan')]),
    Expanded(child: TabBarView(children: ['Utara','Selatan'].map((area) => ListView(
      children: ['Kelembapan ' + area, 'Suhu ' + area, 'pH ' + area].map((name) => Card(child:
        ListTile(leading: const Icon(Icons.sensors), title: Text('Sensor ' + name), subtitle: const Text('Aktif'),
          onTap: () => Navigator.pushNamed(context, '/sensor')))).toList(),
    )).toList())),
  ]));
}
class ReadingHistoryPage extends StatelessWidget {
  const ReadingHistoryPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: const [
    Text('Pembacaan terbaru', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    Card(child: ListTile(leading: Icon(Icons.water_drop), title: Text('68% kelembapan'), subtitle: Text('08.00'))),
    Card(child: ListTile(leading: Icon(Icons.thermostat), title: Text('27 °C suhu'), subtitle: Text('08.00'))),
  ]);
}
class SensorDetailPage extends StatelessWidget {
  const SensorDetailPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Detail Sensor')),
    body: const Padding(padding: EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Sensor Kelembapan Lahan Utara', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      SizedBox(height: 12), Text('Nilai terkini: 68%'), Text('Status: Normal'),
    ])));
}
class UnknownPage extends StatelessWidget {
  const UnknownPage({required this.name});
  final String name;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Route tidak ditemukan')),
    body: Center(child: Text('Route ' + name + ' tidak terdaftar.')));
}
