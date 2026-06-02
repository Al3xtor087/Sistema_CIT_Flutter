import 'package:flutter/material.dart';
import 'widgets/app_bar.dart';
import 'screens/panel_incidencias_screen.dart';

void main() => runApp(PanelIncidencias());

class PanelIncidencias extends StatelessWidget {
  const PanelIncidencias({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Sistema CIT Incidencias",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B396A)),
        useMaterial3: true,
      ),
      home:
          const Inicio(),
    );
  }
}
