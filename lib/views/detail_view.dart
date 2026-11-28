import 'package:flutter/material.dart';
import '../controllers/mbolospot_controller.dart';
import '../models/structure.dart';
import '../models/commentaire.dart';

class DetailView extends StatefulWidget {
  final MboloSpotController controller;
  final Structure structure;

  const DetailView({super.key, required this.controller, required this.structure});

  @override
  State<DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<DetailView> {
  static const Color bgColor = Color(0xFFF6F8F5);
  static const Color emeraldGreen = Color(0xFF0E5A3E);
  static const Color solarGold = Color(0xFFF4A261);

  late Future<List<Commentaire>> _futureCommentaires;

  @override
  void initState() {
    super.initState();
    _rafraichirAvis();
  }

  void _rafraichirAvis() {
    setState(() {
      _futureCommentaires = widget.controller.getCommentaires(widget.structure.id);
    });
  }

  // Affiche le fameux popup pour ajouter un avis
  void _afficherPopupAvis(BuildContext context) {
    final _nomController = TextEditingController(text: widget.controller.utilisateurConnecte?.nom ?? '');
    final _messageController = TextEditingController();
    int _noteSaisie = 5;
    bool _isLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder( // Permet de mettre à jour uniquement le contenu du popup (les étoiles)
          builder: (context, setStatePopup) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Text('Laisser un avis', style: TextStyle(color: emeraldGreen, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _nomController,
                      decoration: InputDecoration(
                        labelText: 'Votre nom',
                        filled: true,
                        fillColor: bgColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Votre note', style: TextStyle(color: Colors.grey)),
                    // Sélecteur d'étoiles interactif
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < _noteSaisie ? Icons.star : Icons.star_border,
                            color: solarGold,
                            size: 32,
                          ),
                          onPressed: () => setStatePopup(() => _noteSaisie = index + 1),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _messageController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Votre message',
                        filled: true,
                        fillColor: bgColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: emeraldGreen,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _isLoading ? null : () async {
                    if (_nomController.text.isEmpty || _messageController.text.isEmpty) {
                      return;
                    }
                    setStatePopup(() => _isLoading = true);
                    try {
                      await widget.controller.posterCommentaire(
                        structureId: widget.structure.id,
                        clientNom: _nomController.text,
                        note: _noteSaisie.toDouble(),
                        message: _messageController.text,
                      );
                      Navigator.pop(context);
                      _rafraichirAvis(); // Rafraîchit la liste des avis en arrière-plan
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Avis publié avec succès !')));
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Erreur : $e')));
                    } finally {
                      setStatePopup(() => _isLoading = false);
                    }
                  },
                  child: _isLoading 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Publier', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  Image.network(
                    widget.structure.photoPrincipale, 
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: Colors.grey[300]),
                  ),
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
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: emeraldGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(widget.structure.categorie, style: const TextStyle(color: emeraldGreen, fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: solarGold,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('${widget.structure.prixMoyen.toInt()} FCFA', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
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
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ouvrir formulaire Ajout Menu (Mission 3)')));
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
                  SizedBox(
                    height: 150,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildMenuCardMock('Spécialité Locale', '15000 FCFA'),
                        _buildMenuCardMock('Boissons', '5000 FCFA'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Section Avis
                  const Text('Avis Clients', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: emeraldGreen)),
                  const SizedBox(height: 16),
                  
                  // Chargement asynchrone des avis depuis XMLForge
                  FutureBuilder<List<Commentaire>>(
                    future: _futureCommentaires,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: solarGold));
                      }
                      if (snapshot.hasError) {
                        return Text('Erreur: ${snapshot.error}', style: const TextStyle(color: Colors.red));
                      }

                      final avis = snapshot.data ?? [];
                      if (avis.isEmpty) {
                        return const Text('Aucun avis pour le moment. Soyez le premier à donner votre opinion !', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic));
                      }

                      return Column(
                        children: avis.map((c) => _buildAvisCard(c)).toList(),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 100), // Espace pour le FAB
                ],
              ),
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _afficherPopupAvis(context),
        backgroundColor: emeraldGreen,
        icon: const Icon(Icons.rate_review, color: Colors.white),
        label: const Text('Laisser un avis', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // Placeholder Menu (Mission 3)
  Widget _buildMenuCardMock(String titre, String prix) {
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
              color: Colors.grey,
            ),
            child: const Center(child: Icon(Icons.fastfood, color: Colors.white)),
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

  // Construit la carte d'un vrai avis provenant de la base de données
  Widget _buildAvisCard(Commentaire commentaire) {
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
              Text(commentaire.clientNom, style: const TextStyle(fontWeight: FontWeight.bold, color: emeraldGreen, fontSize: 16)),
              Row(
                children: List.generate(5, (index) => Icon(
                  index < commentaire.note ? Icons.star : Icons.star_border,
                  size: 16, color: solarGold,
                )),
              )
            ],
          ),
          const SizedBox(height: 8),
          Text(commentaire.message, style: const TextStyle(color: Colors.black87, height: 1.4)),
        ],
      ),
    );
  }
}
