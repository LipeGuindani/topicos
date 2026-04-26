import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../controllers/autor_controller.dart';

/// Configura e retorna o [Router] com todas as rotas da entidade Autor.
Router autorRoutes(AutorController controller) {
  final router = Router();

  // GET /autores — Listar todos os autores
  router.get('/autores', (Request request) {
    final autores = controller.listarTodos();
    return Response.ok(
      jsonEncode(autores.map((a) => a.toJson()).toList()),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // GET /autores/:id — Buscar autor por ID
  router.get('/autores/<id>', (Request request, String id) {
    final idInt = int.tryParse(id);
    if (idInt == null) {
      return Response(
        400,
        body: jsonEncode({'erro': 'ID inválido. Deve ser um número inteiro.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    final autor = controller.buscarPorId(idInt);
    if (autor == null) {
      return Response(
        404,
        body: jsonEncode({'erro': 'Autor com ID $idInt não encontrado.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    return Response.ok(
      jsonEncode(autor.toJson()),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // POST /autores — Criar novo autor
  router.post('/autores', (Request request) async {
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
    if (dados['nome'] == null ||
        dados['nacionalidade'] == null ||
        dados['anoNascimento'] == null) {
      return Response(
        400,
        body: jsonEncode({
          'erro': 'Campos obrigatórios ausentes.',
          'camposObrigatorios': ['nome', 'nacionalidade', 'anoNascimento'],
        }),
        headers: {'Content-Type': 'application/json'},
      );
    }

    if (dados['nome'] is! String || (dados['nome'] as String).trim().isEmpty) {
      return Response(
        400,
        body: jsonEncode({'erro': 'O campo "nome" deve ser uma string não vazia.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    if (dados['anoNascimento'] is! int) {
      return Response(
        400,
        body: jsonEncode({'erro': 'O campo "anoNascimento" deve ser um número inteiro.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    final novoAutor = controller.criar(dados);
    return Response(
      201,
      body: jsonEncode(novoAutor.toJson()),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // PUT /autores/:id — Atualizar autor
  router.put('/autores/<id>', (Request request, String id) async {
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

    final autorAtualizado = controller.atualizar(idInt, dados);
    if (autorAtualizado == null) {
      return Response(
        404,
        body: jsonEncode({'erro': 'Autor com ID $idInt não encontrado.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    return Response.ok(
      jsonEncode(autorAtualizado.toJson()),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // DELETE /autores/:id — Remover autor
  router.delete('/autores/<id>', (Request request, String id) {
    final idInt = int.tryParse(id);
    if (idInt == null) {
      return Response(
        400,
        body: jsonEncode({'erro': 'ID inválido. Deve ser um número inteiro.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    final removido = controller.remover(idInt);
    if (!removido) {
      return Response(
        404,
        body: jsonEncode({'erro': 'Autor com ID $idInt não encontrado.'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    return Response(204);
  });

  return router;
}
