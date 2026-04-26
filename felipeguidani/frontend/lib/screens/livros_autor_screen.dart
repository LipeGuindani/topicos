import 'package:flutter/material.dart';
import '../models/autor.dart';
import '../models/livro.dart';
import '../services/api_service.dart';
import '../widgets/livro_card.dart';
import 'adicionar_livro_screen.dart';

/// Tela que exibe os livros de um [Autor] específico.
///
/// Utiliza a rota GET /autores/:id/livros para buscar os livros
/// pertencentes ao autor selecionado.
class LivrosAutorScreen extends StatefulWidget {
  final Autor autor;
  final ApiService apiService;

  const LivrosAutorScreen({
    super.key,
    required this.autor,
    required this.apiService,
  });

  @override
  State<LivrosAutorScreen> createState() => _LivrosAutorScreenState();
}

class _LivrosAutorScreenState extends State<LivrosAutorScreen> {
  List<Livro> _livros = [];
  bool _isLoading = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarLivros();
  }

  /// Carrega os livros do autor usando a rota aninhada da API.
  Future<void> _carregarLivros() async {
    setState(() {
      _isLoading = true;
      _erro = null;
    });

    try {
      final livros = await widget.apiService.listarLivrosPorAutor(widget.autor.id);
      setState(() {
        _livros = livros;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _erro = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  /// Exibe diálogo de confirmação antes de remover um livro.
  Future<void> _confirmarRemocao(Livro livro) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar remoção'),
        content: Text(
          'Deseja remover o livro "${livro.titulo}"?\n\nEsta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remover'),
          ),
        ],
      ),
    );

    if (confirmado == true && mounted) {
      try {
        await widget.apiService.removerLivro(livro.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Livro "${livro.titulo}" removido com sucesso.'),
              backgroundColor: Colors.green,
            ),
          );
          _carregarLivros();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro: ${e.toString().replaceFirst('Exception: ', '')}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Livros de ${widget.autor.nome}'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar lista',
            onPressed: _carregarLivros,
          ),
        ],
      ),
      body: Column(
        children: [
          // Cabeçalho com informações do autor
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Theme.of(context).colorScheme.tertiary,
                  child: Text(
                    widget.autor.nome[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onTertiary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.autor.nome,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${widget.autor.nacionalidade} • Nascido em ${widget.autor.anoNascimento}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onTertiaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Contador de livros
          if (!_isLoading && _erro == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    '${_livros.length} livro(s) encontrado(s)',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          // Lista de livros
          Expanded(child: _buildContent()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final criado = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (context) => AdicionarLivroScreen(
                apiService: widget.apiService,
                autorId: widget.autor.id,
                nomeAutor: widget.autor.nome,
              ),
            ),
          );
          if (criado == true) {
            _carregarLivros();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Novo Livro'),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Carregando livros...'),
          ],
        ),
      );
    }

    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Erro ao carregar livros',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _erro!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _carregarLivros,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    if (_livros.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Nenhum livro cadastrado',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Toque no botão "+" para adicionar um livro\nde ${widget.autor.nome}.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _carregarLivros,
      child: ListView.builder(
        itemCount: _livros.length,
        padding: const EdgeInsets.only(bottom: 80),
        itemBuilder: (context, index) {
          final livro = _livros[index];
          return LivroCard(
            livro: livro,
            nomeAutor: widget.autor.nome,
            onDelete: () => _confirmarRemocao(livro),
          );
        },
      ),
    );
  }
}
