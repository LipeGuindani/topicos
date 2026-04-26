import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import '../lib/controllers/autor_controller.dart';
import '../lib/controllers/livro_controller.dart';
import '../lib/routes/autor_routes.dart';
import '../lib/routes/livro_routes.dart';

void main() async {
  // Instancia os controllers (repositórios em memória)
  final autorController = AutorController();
  final livroController = LivroController();

  // Configura o roteador principal
  final router = Router();

  // Monta as rotas de cada entidade
  final autorRouter = autorRoutes(autorController);
  final livroRouter = livroRoutes(livroController, autorController);

  // Registra todas as rotas no roteador principal
  router.mount('/', autorRouter.call);
  router.mount('/', livroRouter.call);

  // Rota raiz com informações da API
  router.get('/', (Request request) {
    return Response.ok(
      '{"mensagem": "Bem-vindo à API da Biblioteca!", "versao": "1.0.0", "rotas": ["/autores", "/livros"]}',
      headers: {'Content-Type': 'application/json'},
    );
  });

  // Middleware para logging e CORS
  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(_corsMiddleware())
      .addHandler(router.call);

  // Inicia o servidor na porta 8080
  final server = await shelf_io.serve(handler, InternetAddress.anyIPv4, 8080);
  print('Servidor iniciado em http://${server.address.host}:${server.port}');
  print('API da Biblioteca disponível em http://localhost:8080');
}

/// Middleware para configurar cabeçalhos CORS.
Middleware _corsMiddleware() {
  return (Handler innerHandler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _corsHeaders());
      }
      final response = await innerHandler(request);
      return response.change(headers: _corsHeaders());
    };
  };
}

Map<String, String> _corsHeaders() {
  return {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  };
}
