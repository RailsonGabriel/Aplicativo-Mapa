import '../services/database_helper.dart';

class AuthController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<bool> efetuarLogin(String email, String senha) async {
    if (email.isEmpty || senha.isEmpty) return false;
    return await _dbHelper.verificarLogin(email.trim(), senha);
  }

  Future<bool> cadastrarNovaConta(String email, String senha) async {
    if (!email.contains('@') || senha.length < 6) return false;
    try {
      await _dbHelper.cadastrarUsuario(email.trim(), senha);
      return true;
    } catch (e) {
      // Retorna false caso o email já esteja cadastrado (Restrição UNIQUE do banco)
      return false;
    }
  }
}