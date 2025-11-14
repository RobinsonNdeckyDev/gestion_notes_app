import 'package:flutter/material.dart';
import 'package:gestion_notes_app/services/auth.service.dart';
import 'package:gestion_notes_app/views/auth/login.interface.dart';
import 'package:gestion_notes_app/views/notes.interface.dart';
import '../models/note.dart';
import '../models/user.dart';
import '../database/daos/note_dao.dart';

class CreateInterface extends StatefulWidget {
  final User user;
  const CreateInterface({super.key, required this.user});

  @override
  State<CreateInterface> createState() => _CreateInterfaceState();
}

class _CreateInterfaceState extends State<CreateInterface> {

  // Formulaire de creation de note
  final _formKey = GlobalKey<FormState>();
  // Injection de NoteDAO
  final NoteDao _noteDao = NoteDao();

  // Injection de AuthService
  final authService = AuthService();

  // Controleurs des champs de saisie
  final TextEditingController _libelleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  // Variables pour stocker les données de creation de note
  String libelle = '', description = '';
  bool isFavoris = false;
  int userId = 0;

  // Enregistrement d'une tache
  Future<void> _saveNote() async {
    if (!_formKey.currentState!.validate()) return;

    final newNote = Note(
      libelle: libelle,
      description: description,
      isFavoris: isFavoris,
      userId: widget.user.id!,
    );

    await _noteDao.insertNote(newNote);
    Navigator.pop(context, true);
    _afficherMessage('Note crée avec succès');
  }

  // Méthode pour vider les champs du formulaire
  void _clearForm() {
    setState(() {
      _libelleController.clear();
      _descriptionController.clear();
      libelle = '';
      description = '';
      isFavoris = false;
    });
  }

  // Afficher un message de confirmation
  Future <void> _afficherMessage(String message, {bool isError = false}) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  // Méthode pour se déconnecter
  Future<void> _logout() async {
    await authService.logout();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LoginInterface(),
      ),
    );
    _afficherMessage('Deconnecté avec succès');
  }

  // Méthode pour nettoyer les ressources
  @override
  void dispose() {
    _libelleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // App Bar
      appBar: AppBar(
        centerTitle: true, 
        title: const Text(
          'Nouvelle Note', 
          style: TextStyle(color: Colors.white)
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined, color: Colors.white),
            onPressed: _logout,
          ),
        ],
        backgroundColor: Color(0xFF0d25ff),
      ),

      // Body
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                
                const Text(
                  'Créer une note', 
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0d25ff),
                  ),
                ),

                const SizedBox(height: 50),
                
                TextFormField(
                  maxLines: 2,
                  controller: _libelleController,
                  decoration: InputDecoration(
                    labelText: "Titre / libellé", 
                    alignLabelWithHint: true,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    labelStyle: TextStyle(
                      color: Color(0xFF0d25ff),
                      fontSize: 16
                    ),
                    hintText: "Titre de la note",
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                    ),
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Champ requis' : null,
                  onChanged: (v) => libelle = v,
                ),
                
                const SizedBox(height: 25),

                TextFormField(
                  maxLines: 5,
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: "Description", 
                    alignLabelWithHint: true,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    labelStyle: TextStyle(
                      color: Color(0xFF0d25ff),
                      fontSize: 16
                    ),
                    hintText: "Description de la note",
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                    ),
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Champ requis' : null,
                  onChanged: (v) => description = v,
                ),

                const SizedBox(height: 25),

                SwitchListTile(
                  onChanged: (v) => setState(() => isFavoris = v),
                  activeThumbColor: Color(0xFF0d25ff),
                  inactiveThumbColor: Colors.grey,
                  thumbColor: WidgetStateProperty.all(Color(0xFF0d25ff)),
                  title: const Text(
                    "Marquer comme favoris",
                    style: TextStyle(
                      color: Color(0xFF0d25ff),
                      fontSize: 16,
                    ),
                  ),
                  value: isFavoris,
                ),
                
                const SizedBox(height: 40),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () {
                            _clearForm();
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade600,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Annuler',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 50),

                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: _saveNote,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF0d25ff),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Ajouter',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )

              ],
            ),
          ),
        ),
      ),

    );
  }
}
