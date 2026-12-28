import 'package:flutter_glass_ui/flutter_glass_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const GlassExampleApp());

class GlassExampleApp extends StatefulWidget {
  const GlassExampleApp({super.key});

  @override
  State<GlassExampleApp> createState() => _GlassExampleAppState();
}

class _GlassExampleAppState extends State<GlassExampleApp> {
  bool _dark = true;

  @override
  Widget build(BuildContext context) {
    final brightness = _dark ? Brightness.dark : Brightness.light;
    final gradientColors = _dark
        ? const [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)]
        : const [Color(0xFF74ABE2), Color(0xFF9B7EDE), Color(0xFFF6A6B2)];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: brightness, useMaterial3: true),
      home: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
          ),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: GlassCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            StatusBadge(
                              label: WindowSize.ofContext(context).name,
                              color: Colors.tealAccent,
                              semanticsLabel:
                                  'Viewport ${WindowSize.ofContext(context).name}',
                            ),
                            TextButton(
                              onPressed: () => setState(() => _dark = !_dark),
                              child: Text(_dark ? 'Light Mode' : 'Dark Mode'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Flutter Glass UI',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Frosted BackdropFilter surfaces with Semantics, '
                          'overflow-safe badges, and disabled states.',
                        ),
                        const SizedBox(height: 20),
                        PressableScale(
                          onTap: () {},
                          child: GlassButton(
                            label: 'Continue',
                            semanticsLabel: 'Continue to next step',
                            tooltip: 'Enabled glass button',
                            onPressed: () {},
                          ),
                        ),
                        const SizedBox(height: 12),
                        const GlassButton(
                          label: 'Unavailable',
                          semanticsLabel: 'Unavailable action',
                          onPressed: null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
