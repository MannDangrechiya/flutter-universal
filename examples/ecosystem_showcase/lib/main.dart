import 'package:dart_api_response_kit/dart_api_response_kit.dart';
import 'package:dart_core_toolkit/dart_core_toolkit.dart' as toolkit;
import 'package:flutter_book_viewer/flutter_book_viewer.dart';
import 'package:flutter_glass_ui/flutter_glass_ui.dart';
import 'package:flutter_universal_core/flutter_universal_core.dart' as core;
import 'package:material_ui/material_ui.dart';

void main() => runApp(const EcosystemShowcaseApp());

class EcosystemShowcaseApp extends StatefulWidget {
  const EcosystemShowcaseApp({super.key});

  @override
  State<EcosystemShowcaseApp> createState() => _EcosystemShowcaseAppState();
}

class _EcosystemShowcaseAppState extends State<EcosystemShowcaseApp> {
  bool _dark = true;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Universal Showcase',
      theme: ThemeData(
        brightness: _dark ? Brightness.dark : Brightness.light,
        useMaterial3: true,
      ),
      home: Builder(
        builder: (context) {
          final sizeClass = WindowSize.ofContext(context);
          return Scaffold(
            appBar: AppBar(
              title: const Text('Flutter Universal Ecosystem'),
              actions: [
                IconButton(
                  tooltip:
                      _dark ? 'Switch to light mode' : 'Switch to dark mode',
                  icon: Icon(_dark ? Icons.light_mode : Icons.dark_mode),
                  onPressed: () => setState(() => _dark = !_dark),
                ),
              ],
            ),
            body: SafeArea(
              child: IndexedStack(
                index: _tab,
                children: [
                  _DashboardTab(sizeClass: sizeClass),
                  const _BookAndGlassTab(),
                  const _CoreAndNetworkTab(),
                ],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  label: 'Overview',
                ),
                NavigationDestination(
                  icon: Icon(Icons.auto_stories_outlined),
                  label: 'UI & Book',
                ),
                NavigationDestination(
                  icon: Icon(Icons.hub_outlined),
                  label: 'Core & API',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab({required this.sizeClass});

  final WindowSize sizeClass;

  @override
  Widget build(BuildContext context) {
    final packages = const [
      ('flutter_universal_core', 'Failure, Evidence & AuditReport contracts'),
      ('flutter_universal_testing', '6-case responsive & a11y test harness'),
      ('dart_core_toolkit', 'Result, Money, PhoneValidator & AppLogger'),
      ('dart_api_response_kit', 'ApiResponse, PagedResult & RetryPolicy'),
      ('flutter_glass_ui', 'Accessible frosted glass & breakpoints'),
      ('flutter_book_viewer', 'Two-page spreads & normalized collages'),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusBadge(label: 'Window: ${sizeClass.name}', color: Colors.teal),
            const StatusBadge(label: '6 Packages', color: Colors.indigo),
            const StatusBadge(label: 'Zero External Deps', color: Colors.green),
          ],
        ),
        const SizedBox(height: 16),
        for (final (name, desc) in packages)
          Card(
            child: ListTile(
              title: Text(name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(desc),
            ),
          ),
      ],
    );
  }
}

class _BookAndGlassTab extends StatelessWidget {
  const _BookAndGlassTab();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A2980), Color(0xFF26D0CE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'flutter_glass_ui + flutter_book_viewer',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                BookFlipViewer(
                  twoPageSpread: true,
                  config: const BookPageConfig(
                    aspectRatio: 1.6,
                    backgroundColor: Colors.white,
                    padding: EdgeInsets.all(6),
                  ),
                  pages: [
                    Container(
                      color: const Color(0xFF283593),
                      child: const Center(
                        child: Text('Cover',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    CollageGrid(
                      slots: CollageTemplates.fiveUp(),
                      children: [
                        for (var i = 0; i < 5; i++)
                          Container(
                            color:
                                Colors.primaries[i % Colors.primaries.length],
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GlassButton(
                  label: 'Explore Showcase',
                  semanticsLabel: 'Explore Flutter Universal Showcase',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CoreAndNetworkTab extends StatelessWidget {
  const _CoreAndNetworkTab();

  @override
  Widget build(BuildContext context) {
    final price = toolkit.Money.parse('USD 24.99');
    final phoneOk = toolkit.PhoneValidator.isPossible('+14155552671');
    const api = ApiResponse.ok({'items': 2});
    const failure = core.Failure(
      source: core.FailureSource.network,
      code: 'net.offline',
      message: 'Offline demo contract',
      retryable: true,
    );
    final evidence = core.Evidence.passed(
      check: 'showcase self-check',
      command: 'flutter test',
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          title: const Text('dart_core_toolkit Money & Phone'),
          subtitle: Text('${price.formatted} | Phone possible: $phoneOk'),
        ),
        ListTile(
          title: const Text('dart_api_response_kit ApiResponse'),
          subtitle: Text('isOk=${api.isOk}, data=${api.data}'),
        ),
        ListTile(
          title: const Text('flutter_universal_core Failure & Evidence'),
          subtitle: Text('${failure.toJson()}\n$evidence'),
        ),
      ],
    );
  }
}
