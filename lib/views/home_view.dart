import 'package:flutter/material.dart';
import '../controllers/mbolospot_controller.dart';
import '../models/structure.dart';
import 'detail_view.dart';

class HomeView extends StatefulWidget {
  final MboloSpotController controller;

  const HomeView({super.key, required this.controller});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  // Palette Premium Tropical Chic
  static const Color bgColor = Color(0xFFF6F8F5);
  static const Color emeraldGreen = Color(0xFF0E5A3E);
  static const Color emeraldLight = Color(0xFF147A54);
  static const Color solarGold = Color(0xFFF4A261);

  String? quartierSelectionne;
  String? categorieSelectionnee;
  double budgetMax = 200000;

  final List<String> quartiers = ['Tous', 'Glass', 'Louis', 'Sablière', 'Charbonnages', 'Angondjé'];
  
  final List<Map<String, String>> categories = [
    {'nom': 'Restaurant', 'icon': '🍽️'},
    {'nom': 'Hôtel', 'icon': '🏨'},
    {'nom': 'Salle de sport', 'icon': '🏋️'},
    {'nom': 'Bar', 'icon': '🍹'},
    {'nom': 'Aire de jeu', 'icon': '🎠'},
  ];

  @override
  void initState() {
    super.initState();
    quartierSelectionne = 'Tous';
  }

  void _rafraichirRecherche() {
    setState(() {}); 
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.controller.utilisateurConnecte;
    
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Premium
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mbolo, ${user?.nom.split(' ')[0] ?? 'Invité'} 👋',
                        style: const TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Découvrez le Gabon',
                        style: TextStyle(color: emeraldGreen, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                      ),
                    ],
                  ),
                  if (user?.role == 'SUPER_ADMIN')
                    Container(
                      decoration: BoxDecoration(
                        color: emeraldGreen.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add_business, color: emeraldGreen),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Menu Super Admin')));
                        },
                      ),
                    ),
                ],
              ),
            ),

            // Barre de filtres ultra-compacte
            _buildFiltresCompact(),
            
            const SizedBox(height: 10),
            
            // Catégories élégantes
            _buildCategories(),
            
            const SizedBox(height: 10),
            
            // Liste des lieux (avec gestion du vide)
            Expanded(
              child: _buildListeStructures(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltresCompact() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: emeraldGreen.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: emeraldGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.location_on, color: emeraldGreen, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: quartierSelectionne,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                      style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w600),
                      items: quartiers.map((q) => DropdownMenuItem(value: q, child: Text(q))).toList(),
                      onChanged: (val) {
                        setState(() => quartierSelectionne = val);
                        _rafraichirRecherche();
                      },
                    ),
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Divider(height: 1, color: Color(0xFFEEEEEE)),
            ),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: solarGold.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.account_balance_wallet, color: solarGold, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  'Max: ${budgetMax.toInt()} FCFA',
                  style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                    ),
                    child: Slider(
                      value: budgetMax,
                      min: 5000,
                      max: 200000,
                      divisions: 39,
                      activeColor: solarGold,
                      inactiveColor: Colors.grey.shade200,
                      onChanged: (val) => setState(() => budgetMax = val),
                      onChangeEnd: (val) => _rafraichirRecherche(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = categorieSelectionnee == cat['nom'];

          return GestureDetector(
            onTap: () {
              setState(() {
                categorieSelectionnee = isSelected ? null : cat['nom'];
              });
              _rafraichirRecherche();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? solarGold : Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: isSelected 
                    ? [BoxShadow(color: solarGold.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))]
                    : [const BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1))],
              ),
              alignment: Alignment.center,
              child: Text(
                '${cat['icon']} ${cat['nom']}',
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildListeStructures() {
    return FutureBuilder<List<Structure>>(
      future: widget.controller.chercherStructures(
        quartier: quartierSelectionne == 'Tous' ? null : quartierSelectionne,
        categorie: categorieSelectionnee,
        budgetMax: budgetMax.toInt(),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: emeraldGreen));
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
        }

        final structures = snapshot.data ?? [];
        if (structures.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.travel_explore, size: 80, color: emeraldGreen.withOpacity(0.3)),
                const SizedBox(height: 16),
                const Text("Aucun lieu trouvé", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: emeraldGreen)),
                const SizedBox(height: 8),
                const Text("Élargissez vos critères de recherche 🌴", style: TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          itemCount: structures.length,
          itemBuilder: (context, index) {
            return _buildStructureCard(structures[index]);
          },
        );
      },
    );
  }

  Widget _buildStructureCard(Structure structure) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => DetailView(controller: widget.controller, structure: structure),
        ));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        height: 240, // Cartes un peu plus grandes
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(color: emeraldGreen.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 10)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                structure.photoPrincipale,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: const Center(child: Icon(Icons.broken_image, color: Colors.grey, size: 50)),
                  );
                },
              ),
              Positioned(
                bottom: 0, left: 0, right: 0,
                height: 140,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black87, Colors.transparent],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 20, right: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: solarGold, 
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
                  ),
                  child: Text(
                    '${structure.prixMoyen.toInt()} FCFA',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                  ),
                ),
              ),
              Positioned(
                bottom: 20, left: 20, right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      structure.nom,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: solarGold, size: 18),
                        const SizedBox(width: 4),
                        Text(structure.quartier, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                          child: Text(structure.categorie, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
