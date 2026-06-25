class Contato {
  final int? id;
  final String nome;
  final String email;
  final double latitude;
  final double longitude;

  Contato({
    this.id,
    required this.nome,
    required this.email,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory Contato.fromMap(Map<String, dynamic> map) {
    return Contato(
      id: map['id'],
      nome: map['nome'],
      email: map['email'],
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
    );
  }
}