/// Modelo que representa um Autor na aplicação Flutter.
class Autor {
  final int id;
  final String nome;
  final String nacionalidade;
  final int anoNascimento;

  const Autor({
    required this.id,
    required this.nome,
    required this.nacionalidade,
    required this.anoNascimento,
  });

  /// Cria um [Autor] a partir de um mapa JSON recebido da API.
  factory Autor.fromJson(Map<String, dynamic> json) {
    return Autor(
      id: json['id'] as int,
      nome: json['nome'] as String,
      nacionalidade: json['nacionalidade'] as String,
      anoNascimento: json['anoNascimento'] as int,
    );
  }

  /// Converte o [Autor] para um mapa JSON para envio à API.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'nacionalidade': nacionalidade,
      'anoNascimento': anoNascimento,
    };
  }
}
