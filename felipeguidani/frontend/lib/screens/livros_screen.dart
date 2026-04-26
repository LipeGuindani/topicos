import 'package:flutter/material.dart';
import '../models/autor.dart';
import '../models/livro.dart';
import '../services/api_service.dart';
import '../widgets/livro_card.dart';

/// Tela de listagem geral de todos os Livros cadastrados.
///
/// Exibe todos os livros da API com o nome do autor correspondente,
/// com suporte a busca por título e gênero.
class LivrosScreen extends StatefulWidget {
  const LivrosScreen({super.key});

  @override
  State<LivrosScreen> createState() => _LivrosScreenState();
}

class _LivrosScreenState extends State<LivrosScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<Livro> _livros = [];
  List<Livro> _livrosFiltrados = [];
  Map<int, String> _autoresMap = {};
  bool _isLoading = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarDados();
    _searchController.addListener(_filtrarLivros);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Carrega livros e autores em paralelo para exibir o nome do autor em cada livro.
  Future<void> _carregarDados() async {
    setState(() {
      _isLoading = true;
      _erro = null;
    });

    try {
      final results = await Future.wait([
        _apiService.listarLivros(),
        _apiService.listarAutores(),
      ]);

      final livros = results[0] as List<Livro>;
      final autores = results[1] as List<Autor>;

      setState(() {
        _livros = livros;
        _livrosFiltrados = livros;
        _autoresMap = {for (final a in autores) a.id: a.nome};
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _erro = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  /// Filtra livros pelo texto de busca (título ou gênero).
  void _filtrarLivros() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _livrosFiltrados = _livros
          .where((l) =>
              l.titulo.toLowerCase().contains(query) ||
              l.genero.toLowerCase().contains(query))
          .toList();
    });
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
        await _apiService.removerLivro(livro.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Livro "${livro.titulo}" removido com sucesso.'),
              backgroundColor: Colors.green,
            ),
          );
          _carregarDados();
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
        title: const Text('Livros'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar lista',
            onPressed: _carregarDados,
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de busca
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por título ou gênero...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filtrarLivros();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
            ),
          ),
          // Contador
          if (!_isLoading && _erro == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    '${_livrosFiltrados.length} livro(s) encontrado(s)',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          // Conteúdo
          Expanded(child: _buildContent()),
        ],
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
                onPressed: _carregarDados,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    if (_livrosFiltrados.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _searchController.text.isEmpty
                  ? 'Nenhum livro cadastrado'
                  : 'Nenhum livro encontrado',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _carregarDados,
      child: ListView.builder(
        itemCount: _livrosFiltrados.length,
        padding: const EdgeInsets.only(bottom: 16),
        itemBuilder: (context, index) {
          final livro = _livrosFiltrados[index];
          return LivroCard(
            livro: livro,
            nomeAutor: _autoresMap[livro.autorId],
            onDelete: () => _confirmarRemocao(livro),
          );
        },
      ),
    );
  }
}
