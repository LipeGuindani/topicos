import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../controllers/autor_controller.dart';
import '../controllers/livro_controller.dart';

/// Configura e retorna o [Router] com todas as rotas da entidade Livro.
Router livroRoutes(LivroController livroController, AutorController autorController) {
  final router = Router();

  // GET /livros — Listar todos os livros
  router.get('/livros', (Request request) {
    final livros = livroController.listarTodos();
    return Response.ok(
      jsonEncode(livros.map((l) => l.toJson()).toList()),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // GET /livros/:id — Buscar livro por ID
  router.get('/livros/<id>', (Request request, String id) {
    final idInt = int.tryParse(id);
    if (idInt == null) {
      return Response(
        400,
        body: jsonEncode({'erro': 'ID inválido. Deve ser um número inteiro.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    final livro = livroController.buscarPorId(idInt);
    if (livro == null) {
      return Response(
        404,
        body: jsonEncode({'erro': 'Livro com ID $idInt não encontrado.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    return Response.ok(
      jsonEncode(livro.toJson()),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // GET /autores/:id/livros — Listar livros de um autor específico
  router.get('/autores/<autorId>/livros', (Request request, String autorId) {
    final autorIdInt = int.tryParse(autorId);
    if (autorIdInt == null) {
      return Response(
        400,
        body: jsonEncode({'erro': 'ID do autor inválido. Deve ser um número inteiro.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    if (!autorController.existe(autorIdInt)) {
      return Response(
        404,
        body: jsonEncode({'erro': 'Autor com ID $autorIdInt não encontrado.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    final livros = livroController.listarPorAutor(autorIdInt);
    return Response.ok(
      jsonEncode(livros.map((l) => l.toJson()).toList()),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // POST /livros — Criar novo livro
  router.post('/livros', (Request request) async {
    final body = await request.readAsString();
    Map<String, dynamic> dados;

    try {
      dados = jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {
      return Response(
        400,
        body: jsonEncode({'erro': 'Corpo da requisição deve ser um JSON válido.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    // Validação dos campos obrigatórios
    if (dados['titulo'] == null ||
        dados['genero'] == null ||
        dados['anoPublicacao'] == null ||
        dados['isbn'] == null ||
        dados['autorId'] == null) {
      return Response(
        400,
        body: jsonEncode({
          'erro': 'Campos obrigatórios ausentes.',
          'camposObrigatorios': ['titulo', 'genero', 'anoPublicacao', 'isbn', 'autorId'],
        }),
        headers: {'Content-Type': 'application/json'},
      );
    }

    if (dados['titulo'] is! String || (dados['titulo'] as String).trim().isEmpty) {
      return Response(
        400,
        body: jsonEncode({'erro': 'O campo "titulo" deve ser uma string não vazia.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    if (dados['anoPublicacao'] is! int) {
      return Response(
        400,
        body: jsonEncode({'erro': 'O campo "anoPublicacao" deve ser um número inteiro.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    if (dados['autorId'] is! int) {
      return Response(
        400,
        body: jsonEncode({'erro': 'O campo "autorId" deve ser um número inteiro.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    // Verifica se o autor referenciado existe
    final autorIdInt = dados['autorId'] as int;
    if (!autorController.existe(autorIdInt)) {
      return Response(
        404,
        body: jsonEncode({'erro': 'Autor com ID $autorIdInt não encontrado. Informe um autorId válido.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    final novoLivro = livroController.criar(dados);
    return Response(
      201,
      body: jsonEncode(novoLivro.toJson()),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // PUT /livros/:id — Atualizar livro
  router.put('/livros/<id>', (Request request, String id) async {
    final idInt = int.tryParse(id);
    if (idInt == null) {
      return Response(
        400,
        body: jsonEncode({'erro': 'ID inválido. Deve ser um número inteiro.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    final body = await request.readAsString();
    Map<String, dynamic> dados;

    try {
      dados = jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {
      return Response(
        400,
        body: jsonEncode({'erro': 'Corpo da requisição deve ser um JSON válido.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    // Se autorId for fornecido, verifica se o autor existe
    if (dados['autorId'] != null) {
      if (dados['autorId'] is! int) {
        return Response(
          400,
          body: jsonEncode({'erro': 'O campo "autorId" deve ser um número inteiro.'}),
          headers: {'Content-Type': 'application/json'},
        );
      }
      final autorIdInt = dados['autorId'] as int;
      if (!autorController.existe(autorIdInt)) {
        return Response(
          404,
          body: jsonEncode({'erro': 'Autor com ID $autorIdInt não encontrado.'}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    }

    final livroAtualizado = livroController.atualizar(idInt, dados);
    if (livroAtualizado == null) {
      return Response(
        404,
        body: jsonEncode({'erro': 'Livro com ID $idInt não encontrado.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    return Response.ok(
      jsonEncode(livroAtualizado.toJson()),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // DELETE /livros/:id — Remover livro
  router.delete('/livros/<id>', (Request request, String id) {
    final idInt = int.tryParse(id);
    if (idInt == null) {
      return Response(
        400,
        body: jsonEncode({'erro': 'ID inválido. Deve ser um número inteiro.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    final removido = livroController.remover(idInt);
    if (!removido) {
      return Response(
        404,
        body: jsonEncode({'erro': 'Livro com ID $idInt não encontrado.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    return Response(204);
  });

  return router;
}
