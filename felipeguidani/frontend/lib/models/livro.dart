/// Modelo que representa um Livro na aplicação Flutter.
/// Cada Livro pertence a um Autor (relacionamento N:1).
class Livro {
  final int id;
  final String titulo;
  final String genero;
  final int anoPublicacao;
  final String isbn;
  final int autorId;

  const Livro({
    required this.id,
    required this.titulo,
    required this.genero,
    required this.anoPublicacao,
    required this.isbn,
    required this.autorId,
  });

  /// Cria um [Livro] a partir de um mapa JSON recebido da API.
  factory Livro.fromJson(Map<String, dynamic> json) {
    return Livro(
      id: json['id'] as int,
      titulo: json['titulo'] as String,
      genero: json['genero'] as String,
      anoPublicacao: json['anoPublicacao'] as int,
      isbn: json['isbn'] as String,
      autorId: json['autorId'] as int,
    );
  }

  /// Converte o [Livro] para um mapa JSON para envio à API.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'genero': genero,
      'anoPublicacao': anoPublicacao,
      'isbn': isbn,
      'autorId': autorId,
    };
  }
}
