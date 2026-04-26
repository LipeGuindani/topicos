import '../models/livro.dart';

/// Repositório em memória para gerenciamento de [Livro].
/// Mantém os dados em uma lista Dart sem necessidade de banco de dados.
class LivroController {
  static int _nextId = 7;

  /// Lista em memória contendo todos os livros cadastrados.
  static final List<Livro> _livros = [
    Livro(
      id: 1,
      titulo: 'Dom Casmurro',
      genero: 'Romance',
      anoPublicacao: 1899,
      isbn: '978-85-359-0277-5',
      autorId: 1,
    ),
    Livro(
      id: 2,
      titulo: 'Memórias Póstumas de Brás Cubas',
      genero: 'Romance',
      anoPublicacao: 1881,
      isbn: '978-85-359-0278-2',
      autorId: 1,
    ),
    Livro(
      id: 3,
      titulo: 'Quincas Borba',
      genero: 'Romance',
      anoPublicacao: 1891,
      isbn: '978-85-359-0279-9',
      autorId: 1,
    ),
    Livro(
      id: 4,
      titulo: 'A Hora da Estrela',
      genero: 'Romance',
      anoPublicacao: 1977,
      isbn: '978-85-359-0280-5',
      autorId: 2,
    ),
    Livro(
      id: 5,
      titulo: 'A Paixão Segundo G.H.',
      genero: 'Romance',
      anoPublicacao: 1964,
      isbn: '978-85-359-0281-2',
      autorId: 2,
    ),
    Livro(
      id: 6,
      titulo: 'Gabriela, Cravo e Canela',
      genero: 'Romance',
      anoPublicacao: 1958,
      isbn: '978-85-359-0282-9',
      autorId: 3,
    ),
  ];

  /// Retorna todos os livros cadastrados.
  List<Livro> listarTodos() => List.unmodifiable(_livros);

  /// Busca um livro pelo [id]. Retorna `null` se não encontrado.
  Livro? buscarPorId(int id) {
    try {
      return _livros.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Retorna todos os livros pertencentes a um autor específico pelo [autorId].
  List<Livro> listarPorAutor(int autorId) {
    return _livros.where((l) => l.autorId == autorId).toList();
  }

  /// Cria um novo livro a partir dos dados fornecidos.
  /// Retorna o livro criado com o ID gerado automaticamente.
  Livro criar(Map<String, dynamic> dados) {
    final novoLivro = Livro(
      id: _nextId++,
      titulo: dados['titulo'] as String,
      genero: dados['genero'] as String,
      anoPublicacao: dados['anoPublicacao'] as int,
      isbn: dados['isbn'] as String,
      autorId: dados['autorId'] as int,
    );
    _livros.add(novoLivro);
    return novoLivro;
  }

  /// Atualiza os dados de um livro existente pelo [id].
  /// Retorna o livro atualizado ou `null` se não encontrado.
  Livro? atualizar(int id, Map<String, dynamic> dados) {
    final index = _livros.indexWhere((l) => l.id == id);
    if (index == -1) return null;

    final livroAtual = _livros[index];
    final livroAtualizado = livroAtual.copyWith(
      titulo: dados['titulo'] as String? ?? livroAtual.titulo,
      genero: dados['genero'] as String? ?? livroAtual.genero,
      anoPublicacao: dados['anoPublicacao'] as int? ?? livroAtual.anoPublicacao,
      isbn: dados['isbn'] as String? ?? livroAtual.isbn,
      autorId: dados['autorId'] as int? ?? livroAtual.autorId,
    );
    _livros[index] = livroAtualizado;
    return livroAtualizado;
  }

  /// Remove um livro pelo [id].
  /// Retorna `true` se removido com sucesso, `false` se não encontrado.
  bool remover(int id) {
    final index = _livros.indexWhere((l) => l.id == id);
    if (index == -1) return false;
    _livros.removeAt(index);
    return true;
  }
}
