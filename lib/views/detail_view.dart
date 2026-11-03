import 'package:flutter/material.dart';
import '../controllers/mbolospot_controller.dart';
import '../models/structure.dart';

class DetailView extends StatefulWidget {
  final MboloSpotController controller;
  final Structure structure;

  const DetailView({Key? key, required this.controller, required this.structure}) : super(key: key);

  @override
  State<DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<DetailView> {
  static const Color bgColor = Color(0xFFF6F8F5);
  static const Color emeraldGreen = Color(0xFF0E5A3E);
  static const Color solarGold = Color(0xFFF4A261);

  @override
  Widget build(BuildContext context) {
    // Vérification: l'utilisateur connecté est-il le gestionnaire de cette structure ?
    final estGestionnaire = widget.controller.utilisateurConnecte?.id == widget.structure.gestionnaireId;

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        slivers: [
          // Header immersif
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: emeraldGreen,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.structure.nom,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, shadows: [
                  Shadow(color: Colors.black45, blurRadius: 4)
                ]),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(widget.structure.photoPrincipale, fit: BoxFit.cover),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Contenu de la page
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges et Infos de base
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(
                        backgroundColor: emeraldGreen.withOpacity(0.1),
                        label: Text(widget.structure.categorie, style: const TextStyle(color: emeraldGreen, fontWeight: FontWeight.bold)),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: solarGold),
                          const Icon(Icons.star, color: solarGold),
                          const Icon(Icons.star, color: solarGold),
                          const Icon(Icons.star, color: solarGold),
                          const Icon(Icons.star_half, color: solarGold),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Description', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: emeraldGreen)),
                  const SizedBox(height: 8),
                  Text(
                    widget.structure.description,
                    style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Section Menus / Chambres
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Menus & Services', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: emeraldGreen)),
                      if (estGestionnaire)
                        ElevatedButton.icon(
                          onPressed: () {
                            // Appel théorique à widget.controller.ajouterMenuOuChambre(...)
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Menu Ajout (Gestionnaire)')));
                          },
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Ajouter'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: solarGold,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Mock d'une liste horizontale de médias
                  SizedBox(
                    height: 150,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildMenuCard('Spécialité Locale', '15000 FCFA'),
                        _buildMenuCard('Boissons', '5000 FCFA'),
                        _buildMenuCard('Dessert du Chef', '8000 FCFA'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Section Avis
                  const Text('Avis Clients', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: emeraldGreen)),
                  const SizedBox(height: 16),
                  _buildAvisCard('Marc K.', 5.0, 'Excellent service, le cadre est somptueux !'),
                  _buildAvisCard('Sophie T.', 4.0, 'Très bien situé. Le rapport qualité/prix est correct.'),
                  
                  const SizedBox(height: 100), // Espace pour le FAB
                ],
              ),
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Appel théorique à widget.controller.posterCommentaire(...)
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ouverture du formulaire d\'avis')));
        },
        backgroundColor: emeraldGreen,
        icon: const Icon(Icons.rate_review, color: Colors.white),
        label: const Text('Laisser un avis', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildMenuCard(String titre, String prix) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 90,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              color: Colors.grey, // Placeholder pour l'image photoUrl
              image: DecorationImage(image: NetworkImage('https://via.placeholder.com/150'), fit: BoxFit.cover),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(prix, style: const TextStyle(color: solarGold, fontWeight: FontWeight.w900, fontSize: 12)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildAvisCard(String nom, double note, String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(nom, style: const TextStyle(fontWeight: FontWeight.bold, color: emeraldGreen)),
              Row(
                children: List.generate(5, (index) => Icon(
                  index < note ? Icons.star : Icons.star_border,
                  size: 16, color: solarGold,
                )),
              )
            ],
          ),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }
}
