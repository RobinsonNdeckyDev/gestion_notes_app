class User {
    final int? id;
    final String prenom;
    final String nom;
    final String email;
    final String username;
    final String telephone;
    final String password;

    // Constructeur avec id
    User({
      this.id,
      required this.prenom,
      required this.nom,
      required this.email,
      required this.username,
      required this.telephone,
      required this.password,
    });

    // Constructeur sans id
    User.sansId({
      required this.prenom,
      required this.nom,
      required this.email,
      required this.username,
      required this.telephone,
      required this.password,
    }) : id = null;

    // Conversion d'un user en Map pour l'insertion dans la base de données
    Map<String, dynamic> toMap() {
      return {
        'id': id,
        'prenom': prenom,
        'nom': nom,
        'username': username,
        'email': email,
        'telephone': telephone,
        'password': password,
      };
    }

    // Conversion d'un Map en user pour la lecture de la base de données
    factory User.fromMap(Map<String, dynamic> map) {
      return User(
        id: map['id'],
        prenom: map['prenom'],
        nom: map['nom'],
        email: map['email'],
        username: map['username'],
        telephone: map['telephone'],
        password: map['password'],
      );
    }

    // Conversion d'un user en String
    @override
    String toString() {
      return 'User(id: $id, prenom: $prenom, nom: $nom, email: $email, username: $username, telephone: $telephone, password: $password)';
    }

  User? copyWith({required int id}) {
    return User(
      id: id,
      prenom: prenom,
      nom: nom,
      email: email,
      username: username,
      telephone: telephone,
      password: password,
    );
  }
}
