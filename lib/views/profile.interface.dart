import 'package:flutter/material.dart';
import 'package:gestion_notes_app/database/daos/user_dao.dart';
import 'package:gestion_notes_app/models/user.dart';
import 'package:gestion_notes_app/views/auth/login.interface.dart';
import 'package:gestion_notes_app/views/create.interface.dart';
import 'package:gestion_notes_app/services/auth.service.dart';
import 'package:gestion_notes_app/views/notes.interface.dart';

class ProfileInterface extends StatefulWidget {
  final User user;
  const ProfileInterface({super.key, required this.user});

  @override
  State<ProfileInterface> createState() => _ProfileInterfaceState();
}

class _ProfileInterfaceState extends State<ProfileInterface>  {

  final GlobalKey<FormState> _formKeyModification = GlobalKey<FormState>();

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Injection de UserDAO
  final userDao = UserDao();

  // Injection de AuthService
  final authService = AuthService();

  // Variable pour stocker les infos de l'utilisateur
  List<User> users = [];

  @override
  void initState() {
    super.initState();
    _loadInfosUser();
  }

  // Chargement des infos de l'utilisateur
  Future<void> _loadInfosUser() async {
    final data = await userDao.getUserById(widget.user.id!);
    setState(() {
      users = data as List<User>;
    });
  }

  // Méthode pour modifier un rédacteur existant
  Future<void> _modifierInfosUser(User user) async {

    // Pré-remplir les contrôleurs avec les données actuelles
    _usernameController.text = user.username;
    _prenomController.text = user.prenom;
    _nomController.text = user.nom;
    _emailController.text = user.email;
    _telephoneController.text = user.telephone;
    _passwordController.text = user.password;

    // Affichage du dialogue de modification
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
          title: const Text('Modifier mes infos', style: TextStyle(color: Color(0xFF0d25ff))),
          content: SizedBox(
            width: 400,
            child: Form(
            key: _formKeyModification,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // Champ Prénom
                  TextFormField(
                    controller: _prenomController,
                    decoration: const InputDecoration(
                      labelText: 'Prénom',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez entrer un prénom';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Champ Nom
                  TextFormField(
                    controller: _nomController,
                    decoration: const InputDecoration(labelText: 'Nom'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez entrer un nom';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Champ Email
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez entrer un email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Champ Téléphone
                  TextFormField(
                    controller: _telephoneController,
                    decoration: const InputDecoration(
                      labelText: 'Téléphone',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez entrer un téléphone';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Champ Password
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez entrer un password';
                      }
                      return null;
                    },
                  ),

                ],
              ),
            ),
            ),
          ),
          actions: [
            // Bouton Annuler
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _viderChamps();
              },
              child: const Text(
                'Annuler',
                style: TextStyle(color: Color(0xFF0d25ff)),
              ),
            ),

            // Bouton Enregistrer
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF0d25ff),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              onPressed: () async {
                if (_formKeyModification.currentState!.validate()) {
                  // Créer un user mis à jour
                  User userUpdatedInfos = User(
                    id: user.id,
                    nom: _nomController.text.trim(),
                    prenom: _prenomController.text.trim(),
                    email: _emailController.text.trim(),
                    username: _usernameController.text.trim(),
                    telephone: _telephoneController.text.trim(),
                    password: _passwordController.text.trim(),
                  );

                  try {
                    await userDao.updateUser(userUpdatedInfos);
                    Navigator.of(context).pop();
                    _viderChamps();
                    await authService.logout();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LoginInterface(),
                      ),
                    );
                    _afficherMessage('Informations modifiées avec succès, veuillez reconnecter');
                  } catch (e) {
                    _afficherMessage(
                      'Erreur lors de la modification',
                      isError: true,
                    );
                  }
                }
              },
              child: const Text('Enregistrer', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // Méthode pour supprimer l'utilisateur avec confirmation
  Future<void> _supprimerUtilisateur(User user) async {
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
            'Voulez-vous vraiment supprimer votre compte ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(
                'Annuler',
                style: TextStyle(color: Colors.blue),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800),
              child: const Text(
                'Supprimer',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    // Si confirmé, supprimer le compte
    if (confirmer == true) {
      try {
        await userDao.deleteUser(widget.user.id!);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LoginInterface(),
          ),
        );
        _afficherMessage('Compte supprimé avec succès');
      } catch (e) {
        _afficherMessage('Erreur lors de la suppression', isError: true);
      }
    }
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

  // Méthode pour vider tous les champs du formulaire
  void _viderChamps() {
    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();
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
  Widget build(BuildContext context) {
    return Scaffold(
      // App Bar
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Mon Compte',
          style: TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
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
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 50),

            Align(
              alignment: Alignment.center,
              child: Text(
                'Informations personnelles',
                style: const TextStyle(
                  color: Color(0xFF0d25ff),
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 35),

            Align(
              alignment: Alignment.center,
              child: Icon(
                Icons.person,
                  size: 80,
                  color: Color(0xFF0d25ff),
              ),
            ),

            const SizedBox(height: 35),

            Row(
              children: [
                Text(
                  'Nom d\'utilisateur : ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  widget.user.username,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Text(
                  'Prénom : ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  widget.user.prenom,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Text(
                  'Nom : ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  widget.user.nom,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Text(
                  'Email : ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  widget.user.email,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Text(
                  'Téléphone : ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  widget.user.telephone,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 80),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: () => _modifierInfosUser(widget.user),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF0d25ff),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Modifier',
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
                      onPressed: () => _supprimerUtilisateur(widget.user),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Supprimer',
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

