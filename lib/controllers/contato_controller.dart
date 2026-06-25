import '../models/contato.dart';
import '../services/database_helper.dart';

class ContatoController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Contato>> buscarContatos() async {
    return await _dbHelper.queryAllContatos();
  }

  Future<bool> salvarContato({int? id, required String nome, required String email, required double lat, required double lng}) async {
    if (nome.isEmpty || email.isEmpty) return false;
    
    final contato = Contato(id: id, nome: nome, email: email, latitude: lat, longitude: lng);
    
    if (id == null) {
      await _dbHelper.insertContato(contato);
    } else {
      await _dbHelper.updateContato(contato);
    }
    return true;
  }

  Future<void> excluirContato(int id) async {
    await _dbHelper.deleteContato(id);
  }
}