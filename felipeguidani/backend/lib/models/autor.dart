/// Modelo que representa um Autor na biblioteca.
class Autor {
  final int id;
  final String nome;
  final String nacionalidade;
  final int anoNascimento;

  Autor({
    required this.id,
    required this.nome,
    required this.nacionalidade,
    required this.anoNascimento,
  });

  /// Cria um [Autor] a partir de um mapa JSON.
  factory Autor.fromJson(Map<String, dynamic> json) {
    return Autor(
      id: json['id'] as int,
      nome: json['nome'] as String,
      nacionalidade: json['nacionalidade'] as String,
      anoNascimento: json['anoNascimento'] as int,
    );
  }

  /// Converte o [Autor] para um mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'nacionalidade': nacionalidade,
      'anoNascimento': anoNascimento,
    };
  }

  /// Cria uma cópia do [Autor] com campos opcionalmente alterados.
  Autor copyWith({
    int? id,
    String? nome,
    String? nacionalidade,
    int? anoNascimento,
  }) {
    return Autor(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      nacionalidade: nacionalidade ?? this.nacionalidade,
      anoNascimento: anoNascimento ?? this.anoNascimento,
    );
  }
}
