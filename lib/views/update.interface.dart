import 'package:flutter/material.dart';
import 'package:gestion_notes_app/database/daos/note_dao.dart';
import 'package:gestion_notes_app/models/note.dart';
import 'package:gestion_notes_app/services/auth.service.dart';
import 'package:gestion_notes_app/views/auth/login.interface.dart';
import 'package:gestion_notes_app/views/create.interface.dart';
import 'package:gestion_notes_app/views/profile.interface.dart';

class UpdateInterface extends StatefulWidget {
  final Note note;
  const UpdateInterface({super.key, required this.note});

  @override
  State<UpdateInterface> createState() => _UpdateInterfaceState();
}

class _UpdateInterfaceState extends State<UpdateInterface> {

  // Controleurs des champs de saisie
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  bool _isFavoris = false;
  
  final _formKey = GlobalKey<FormState>();
  
  // Dao de la table note
  final NoteDao noteDao = NoteDao();

  // Injection de AuthService
  final authService = AuthService();

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.note.libelle;
    _contentController.text = widget.note.description;
    _isFavoris = widget.note.isFavoris;
  }

  // Fonction de mise à jour de la note
  Future<void> _updateNote() async {
    if (!_formKey.currentState!.validate()) return;

    final updatedNote = widget.note.copyWith(
      libelle: _titleController.text,
      description: _contentController.text,
      isFavoris: _isFavoris,
    );

    await noteDao.updateNote(updatedNote);
    Navigator.pop(context, true);
    await _afficherMessage('La note a été mise à jour avec succés');
  }

  // Méthode pour supprimer une note avec confirmation
  Future<void> _supprimerNote(Note note) async {
    // Afficher dialogue de confirmation
    bool? confirmer = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          title: const Text('Confirmation'),
          content: Text(
            'Voulez-vous vraiment supprimer ${note.libelle} ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.pink),
              child: const Text(
                'Supprimer',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    // Si confirmé, supprimer la note
    if (confirmer == true) {
      try {
        await noteDao.deleteNote(note.id!);

        _afficherMessage('Note supprimé avec succès');
      } catch (e) {
        _afficherMessage('Erreur lors de la suppression', isError: true);
      }
    }
  }

  // Retour aux détails de la note
  void _goBack() {
    Navigator.pop(context);
  }

  // Méthode pour afficher un message SnackBar
  Future<void> _afficherMessage(String message, {bool isError = false}) async {
    await ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.blue.shade800,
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

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // App Bar
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Modification de la note',
          style: TextStyle(
            color: Colors.white, 
            fontSize: 25, 
            fontWeight: FontWeight.bold
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined, color: Colors.white, size: 30),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
        backgroundColor: Color(0xFF0d25ff),
      ),

      // Body
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 30),
            
            Align(
              alignment: Alignment.center,
              child: Text(
                'Modifier la note', 
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0d25ff),
                ),
              ),
            ),

            const SizedBox(height: 40),

            Form(
              key: _formKey,
              child: Column(
                children: [

                  TextFormField(
                    maxLines: 2,
                    controller: _titleController,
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
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer un titre';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 50),
                  
                  TextFormField(
                    maxLines: 5,
                    controller: _contentController,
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
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer une description';
                      }
                      return null;
                    },
                  ),
                
                  const SizedBox(height: 20),
                
                  SwitchListTile(
                    title: const Text('Favoris'),
                    value: _isFavoris,
                    activeThumbColor: Color(0xFF0d25ff),
                    inactiveThumbColor: Colors.grey,
                    thumbColor: WidgetStateProperty.all(Color(0xFF0d25ff)),
                    onChanged: (value) {
                      setState(() {
                        _isFavoris = value;
                      });
                    },
                  ),
                
                ],
              ),
            ),

            const SizedBox(height: 50),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: () => _goBack(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade400,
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
                      onPressed: () => _updateNote(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF0d25ff),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Enregistrer',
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

    );
  }
}