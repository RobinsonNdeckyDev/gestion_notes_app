import '../database/daos/user_dao.dart';
import '../models/user.dart';

class AuthService {

  final UserDao _userDao = UserDao();
  User? _currentUser;

  User? get currentUser => _currentUser;

  Future<bool> register(User user, String nom) async {
    final existing = await _userDao.getUserByEmail(user.email);
    if (existing != null) {
      return false; // email déjà utilisé
    }
    await _userDao.insertUser(user);
    return true;
  }

  Future<bool> login(String email, String password) async {
    final user = await _userDao.getUserByCredentials(email, password);
    if (user != null) {
      _currentUser = user;
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _currentUser = null;
  }
}
