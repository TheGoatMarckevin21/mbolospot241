import 'package:flutter/material.dart';

import 'controllers/mbolospot_controller.dart';
import 'models/utilisateur.dart';
import 'services/xmlforge_service.dart';
import 'views/home_view.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  final dbService = XmlForgeService();
  
  try {
    // WI-FI LOCAL : Utilisation de l'IP du PC (192.168.0.6) et du vrai mot de passe actif XMLForge
    await dbService.connect('192.168.0.6', 'marckevin@example.com', 'PZFiUijxVJlS6IVaprWXA');
  } catch (e) {
    debugPrint("❌ ERREUR DE CONNEXION XMLFORGE : $e");
  }


  final controller = MboloSpotController(dbService);


  controller.utilisateurConnecte = Utilisateur(
    id: 'admin_001',
    nom: 'Marc (Admin)',
    email: 'admin@mbolospot.ga',
    role: 'SUPER_ADMIN',
  );

  runApp(MboloSpotApp(controller: controller));
}

class MboloSpotApp extends StatelessWidget {
  final MboloSpotController controller;

  const MboloSpotApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      title: 'MboloSpot241',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F8F5),
        primaryColor: const Color(0xFF0E5A3E),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0E5A3E),
          primary: const Color(0xFF0E5A3E),
          secondary: const Color(0xFFF4A261),
        ),
        fontFamily: 'Roboto',
      ),

      home: HomeView(controller: controller), 
    );
  }
}
