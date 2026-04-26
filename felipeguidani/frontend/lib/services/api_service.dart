import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/autor.dart';
import '../models/livro.dart';

/// Serviço responsável pela comunicação com a API REST da Biblioteca.
///
/// Utiliza o pacote [http] para realizar as requisições HTTP e
/// deserializa as respostas JSON nos modelos [Autor] e [Livro].
class ApiService {
  /// URL base da API. Aponta para o servidor Dart/Shelf local.
  static const String baseUrl = 'http://localhost:8080';

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  // ─── Métodos para Autores ────────────────────────────────────────────────

  /// Busca todos os autores cadastrados na API.
  ///
  /// Retorna uma lista de [Autor] em caso de sucesso.
  /// Lança uma [Exception] em caso de erro de comunicação ou status HTTP ≠ 200.
  Future<List<Autor>> listarAutores() async {
    final uri = Uri.parse('$baseUrl/autores');
    final response = await _client.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body) as List<dynamic>;
      return jsonList
          .map((json) => Autor.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Erro ao listar autores: ${response.statusCode}');
    }
  }

  /// Busca um autor específico pelo [id].
  ///
  /// Retorna o [Autor] encontrado ou lança [Exception] se não existir.
  Future<Autor> buscarAutor(int id) async {
    final uri = Uri.parse('$baseUrl/autores/$id');
    final response = await _client.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return Autor.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else if (response.statusCode == 404) {
      throw Exception('Autor com ID $id não encontrado.');
    } else {
      throw Exception('Erro ao buscar autor: ${response.statusCode}');
    }
  }

  /// Cria um novo autor na API.
  ///
  /// Retorna o [Autor] criado com o ID gerado pelo servidor.
  Future<Autor> criarAutor({
    required String nome,
    required String nacionalidade,
    required int anoNascimento,
  }) async {
    final uri = Uri.parse('$baseUrl/autores');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nome': nome,
        'nacionalidade': nacionalidade,
        'anoNascimento': anoNascimento,
      }),
    );

    if (response.statusCode == 201) {
      return Autor.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      final erro = jsonDecode(response.body);
      throw Exception('Erro ao criar autor: ${erro['erro']}');
    }
  }

  /// Atualiza os dados de um autor existente pelo [id].
  Future<Autor> atualizarAutor(
    int id, {
    String? nome,
    String? nacionalidade,
    int? anoNascimento,
  }) async {
    final uri = Uri.parse('$baseUrl/autores/$id');
    final body = <String, dynamic>{};
    if (nome != null) body['nome'] = nome;
    if (nacionalidade != null) body['nacionalidade'] = nacionalidade;
    if (anoNascimento != null) body['anoNascimento'] = anoNascimento;

    final response = await _client.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return Autor.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else if (response.statusCode == 404) {
      throw Exception('Autor com ID $id não encontrado.');
    } else {
      throw Exception('Erro ao atualizar autor: ${response.statusCode}');
    }
  }

  /// Remove um autor pelo [id].
  Future<void> removerAutor(int id) async {
    final uri = Uri.parse('$baseUrl/autores/$id');
    final response = await _client.delete(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 404) {
      throw Exception('Autor com ID $id não encontrado.');
    } else if (response.statusCode != 204) {
      throw Exception('Erro ao remover autor: ${response.statusCode}');
    }
  }

  // ─── Métodos para Livros ─────────────────────────────────────────────────

  /// Busca todos os livros cadastrados na API.
  Future<List<Livro>> listarLivros() async {
    final uri = Uri.parse('$baseUrl/livros');
    final response = await _client.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body) as List<dynamic>;
      return jsonList
          .map((json) => Livro.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Erro ao listar livros: ${response.statusCode}');
    }
  }

  /// Busca todos os livros de um autor específico pelo [autorId].
  Future<List<Livro>> listarLivrosPorAutor(int autorId) async {
    final uri = Uri.parse('$baseUrl/autores/$autorId/livros');
    final response = await _client.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body) as List<dynamic>;
      return jsonList
          .map((json) => Livro.fromJson(json as Map<String, dynamic>))
          .toList();
    } else if (response.statusCode == 404) {
      throw Exception('Autor com ID $autorId não encontrado.');
    } else {
      throw Exception('Erro ao listar livros do autor: ${response.statusCode}');
    }
  }

  /// Cria um novo livro na API.
  Future<Livro> criarLivro({
    required String titulo,
    required String genero,
    required int anoPublicacao,
    required String isbn,
    required int autorId,
  }) async {
    final uri = Uri.parse('$baseUrl/livros');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'titulo': titulo,
        'genero': genero,
        'anoPublicacao': anoPublicacao,
        'isbn': isbn,
        'autorId': autorId,
      }),
    );

    if (response.statusCode == 201) {
      return Livro.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      final erro = jsonDecode(response.body);
      throw Exception('Erro ao criar livro: ${erro['erro']}');
    }
  }

  /// Remove um livro pelo [id].
  Future<void> removerLivro(int id) async {
    final uri = Uri.parse('$baseUrl/livros/$id');
    final response = await _client.delete(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 404) {
      throw Exception('Livro com ID $id não encontrado.');
    } else if (response.statusCode != 204) {
      throw Exception('Erro ao remover livro: ${response.statusCode}');
    }
  }
}
