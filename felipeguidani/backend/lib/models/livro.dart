/// Modelo que representa um Livro na biblioteca.
/// Cada Livro pertence a um [Autor] (relacionamento N:1).
class Livro {
  final int id;
  final String titulo;
  final String genero;
  final int anoPublicacao;
  final String isbn;
  final int autorId;

  Livro({
    required this.id,
    required this.titulo,
    required this.genero,
    required this.anoPublicacao,
    required this.isbn,
    required this.autorId,
  });

  /// Cria um [Livro] a partir de um mapa JSON.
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

  /// Converte o [Livro] para um mapa JSON.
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

  /// Cria uma cópia do [Livro] com campos opcionalmente alterados.
  Livro copyWith({
    int? id,
    String? titulo,
    String? genero,
    int? anoPublicacao,
    String? isbn,
    int? autorId,
  }) {
    return Livro(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      genero: genero ?? this.genero,
      anoPublicacao: anoPublicacao ?? this.anoPublicacao,
      isbn: isbn ?? this.isbn,
      autorId: autorId ?? this.autorId,
    );
  }
}
