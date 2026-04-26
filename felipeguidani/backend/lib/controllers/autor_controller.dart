import '../models/autor.dart';

/// Repositório em memória para gerenciamento de [Autor].
/// Mantém os dados em uma lista Dart sem necessidade de banco de dados.
class AutorController {
  static int _nextId = 4;

  /// Lista em memória contendo todos os autores cadastrados.
  static final List<Autor> _autores = [
    Autor(
      id: 1,
      nome: 'Machado de Assis',
      nacionalidade: 'Brasileiro',
      anoNascimento: 1839,
    ),
    Autor(
      id: 2,
      nome: 'Clarice Lispector',
      nacionalidade: 'Brasileira',
      anoNascimento: 1920,
    ),
    Autor(
      id: 3,
      nome: 'Jorge Amado',
      nacionalidade: 'Brasileiro',
      anoNascimento: 1912,
    ),
  ];

  /// Retorna todos os autores cadastrados.
  List<Autor> listarTodos() => List.unmodifiable(_autores);

  /// Busca um autor pelo [id]. Retorna `null` se não encontrado.
  Autor? buscarPorId(int id) {
    try {
      return _autores.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Cria um novo autor a partir dos dados fornecidos.
  /// Retorna o autor criado com o ID gerado automaticamente.
  Autor criar(Map<String, dynamic> dados) {
    final novoAutor = Autor(
      id: _nextId++,
      nome: dados['nome'] as String,
      nacionalidade: dados['nacionalidade'] as String,
      anoNascimento: dados['anoNascimento'] as int,
    );
    _autores.add(novoAutor);
    return novoAutor;
  }

  /// Atualiza os dados de um autor existente pelo [id].
  /// Retorna o autor atualizado ou `null` se não encontrado.
  Autor? atualizar(int id, Map<String, dynamic> dados) {
    final index = _autores.indexWhere((a) => a.id == id);
    if (index == -1) return null;

    final autorAtual = _autores[index];
    final autorAtualizado = autorAtual.copyWith(
      nome: dados['nome'] as String? ?? autorAtual.nome,
      nacionalidade:
          dados['nacionalidade'] as String? ?? autorAtual.nacionalidade,
      anoNascimento: dados['anoNascimento'] as int? ?? autorAtual.anoNascimento,
    );
    _autores[index] = autorAtualizado;
    return autorAtualizado;
  }

  /// Remove um autor pelo [id].
  /// Retorna `true` se removido com sucesso, `false` se não encontrado.
  bool remover(int id) {
    final index = _autores.indexWhere((a) => a.id == id);
    if (index == -1) return false;
    _autores.removeAt(index);
    return true;
  }

  /// Verifica se um autor com o [id] existe.
  bool existe(int id) => _autores.any((a) => a.id == id);
}
