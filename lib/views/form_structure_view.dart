import 'package:flutter/material.dart';
import '../controllers/mbolospot_controller.dart';

class FormStructureView extends StatefulWidget {
  final MboloSpotController controller;

  const FormStructureView({super.key, required this.controller});

  @override
  State<FormStructureView> createState() => _FormStructureViewState();
}

class _FormStructureViewState extends State<FormStructureView> {
  // Palette Tropical Chic
  static const Color bgColor = Color(0xFFF6F8F5);
  static const Color emeraldGreen = Color(0xFF0E5A3E);
  static const Color solarGold = Color(0xFFF4A261);

  final _formKey = GlobalKey<FormState>();

  // Contrôleurs de texte pour récupérer ce que l'utilisateur tape
  final _nomController = TextEditingController();
  final _prixController = TextEditingController();
  final _descController = TextEditingController();
  final _photoController = TextEditingController();
  final _gestionnaireController = TextEditingController();

  // Valeurs par défaut pour les menus déroulants
  String _quartierSelectionne = 'Glass';
  String _categorieSelectionnee = 'Restaurant';

  final List<String> quartiers = ['Glass', 'Louis', 'Sablière', 'Charbonnages', 'Angondjé', 'Nzeng-Ayong', 'Akanda'];
  final List<String> categories = ['Restaurant', 'Hôtel', 'Salle de sport', 'Bar', 'Aire de jeu', 'Pharmacie', 'Librairie', 'Station', 'Banque'];

  bool _isLoading = false;

  Future<void> _soumettreFormulaire() async {
    // 1. Vérifie si tous les champs requis sont bien remplis
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // 2. Appel de la méthode métier du contrôleur (qui fera le INSERT SQL)
        await widget.controller.ajouterStructure(
          nom: _nomController.text,
          categorie: _categorieSelectionnee,
          quartier: _quartierSelectionne,
          prixMoyen: double.parse(_prixController.text),
          description: _descController.text,
          photoPrincipale: _photoController.text,
          gestionnaireId: _gestionnaireController.text,
        );

        // 3. Succès : On affiche un message et on retourne à l'accueil
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Structure ajoutée avec succès !'), backgroundColor: emeraldGreen),
          );
          Navigator.pop(context, true); // true = indique à l'accueil qu'il faut rafraîchir la liste
        }
      } catch (e) {
        // 4. Erreur SQL ou de réseau
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Erreur : ${e.toString()}'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prixController.dispose();
    _descController.dispose();
    _photoController.dispose();
    _gestionnaireController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: emeraldGreen,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Nouvelle Structure', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionTitle('Informations générales'),
              _buildTextField(_nomController, 'Nom de l\'établissement', Icons.business, isRequired: true),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(child: _buildDropdown('Catégorie', categories, _categorieSelectionnee, (val) => setState(() => _categorieSelectionnee = val!))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildDropdown('Quartier', quartiers, _quartierSelectionne, (val) => setState(() => _quartierSelectionne = val!))),
                ],
              ),
              const SizedBox(height: 16),

              _buildTextField(_prixController, 'Prix Moyen (FCFA)', Icons.money, isRequired: true, isNumber: true),
              const SizedBox(height: 24),

              _buildSectionTitle('Détails & Médias'),
              _buildTextField(_descController, 'Description', Icons.description, maxLines: 3),
              const SizedBox(height: 16),
              _buildTextField(_photoController, 'URL de la photo (Ex: https://...)', Icons.image, isRequired: true),
              const SizedBox(height: 24),

              _buildSectionTitle('Administration'),
              _buildTextField(_gestionnaireController, 'ID du Gestionnaire (Ex: gest1)', Icons.person, isRequired: true),
              
              const SizedBox(height: 40),

              // Bouton Valider
              SizedBox(
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: solarGold,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 5,
                  ),
                  onPressed: _isLoading ? null : _soumettreFormulaire,
                  child: _isLoading 
                      ? const CircularProgressIndicator(color: Colors.white) 
                      : const Text('Créer l\'établissement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widgets Utilitaires pour un code propre ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: emeraldGreen)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isRequired = false, bool isNumber = false, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      validator: (value) {
        if (isRequired && (value == null || value.isEmpty)) {
          return 'Ce champ est obligatoire';
        }
        if (isNumber && value != null && double.tryParse(value) == null) {
          return 'Veuillez entrer un nombre valide';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: emeraldGreen),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: emeraldGreen, width: 2)),
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String currentValue, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: currentValue,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }
}
