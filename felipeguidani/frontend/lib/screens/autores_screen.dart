import 'package:flutter/material.dart';
import '../models/autor.dart';
import '../services/api_service.dart';
import '../widgets/autor_card.dart';
import 'livros_autor_screen.dart';
import 'adicionar_autor_screen.dart';

/// Tela principal de listagem de Autores.
///
/// Exibe todos os autores cadastrados na API, com suporte a:
/// - Listagem com pull-to-refresh
/// - Busca por nome
/// - Navegação para os livros de cada autor
/// - Remoção de autores
/// - Adição de novos autores
class AutoresScreen extends StatefulWidget {
  const AutoresScreen({super.key});

  @override
  State<AutoresScreen> createState() => _AutoresScreenState();
}

class _AutoresScreenState extends State<AutoresScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<Autor> _autores = [];
  List<Autor> _autoresFiltrados = [];
  bool _isLoading = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarAutores();
    _searchController.addListener(_filtrarAutores);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Carrega a lista de autores da API.
  Future<void> _carregarAutores() async {
    setState(() {
      _isLoading = true;
      _erro = null;
    });

    try {
      final autores = await _apiService.listarAutores();
      setState(() {
        _autores = autores;
        _autoresFiltrados = autores;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _erro = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  /// Filtra autores pelo texto de busca.
  void _filtrarAutores() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _autoresFiltrados = _autores
          .where((a) =>
              a.nome.toLowerCase().contains(query) ||
              a.nacionalidade.toLowerCase().contains(query))
          .toList();
    });
  }

  /// Exibe diálogo de confirmação antes de remover um autor.
  Future<void> _confirmarRemocao(Autor autor) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar remoção'),
        content: Text(
          'Deseja remover o autor "${autor.nome}"?\n\nEsta ação não pode ser desfeita.',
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
        await _apiService.removerAutor(autor.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Autor "${autor.nome}" removido com sucesso.'),
              backgroundColor: Colors.green,
            ),
          );
          _carregarAutores();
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
        title: const Text('Autores'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar lista',
            onPressed: _carregarAutores,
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
                hintText: 'Buscar por nome ou nacionalidade...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filtrarAutores();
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
          // Contador de resultados
          if (!_isLoading && _erro == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    '${_autoresFiltrados.length} autor(es) encontrado(s)',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          // Conteúdo principal
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final criado = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (context) => AdicionarAutorScreen(apiService: _apiService),
            ),
          );
          if (criado == true) {
            _carregarAutores();
          }
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Novo Autor'),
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
            Text('Carregando autores...'),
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
                'Erro ao carregar autores',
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
                onPressed: _carregarAutores,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    if (_autoresFiltrados.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_search, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _searchController.text.isEmpty
                  ? 'Nenhum autor cadastrado'
                  : 'Nenhum autor encontrado',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Toque no botão "+" para adicionar um autor.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _carregarAutores,
      child: ListView.builder(
        itemCount: _autoresFiltrados.length,
        padding: const EdgeInsets.only(bottom: 80),
        itemBuilder: (context, index) {
          final autor = _autoresFiltrados[index];
          return AutorCard(
            autor: autor,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => LivrosAutorScreen(
                    autor: autor,
                    apiService: _apiService,
                  ),
                ),
              );
            },
            onDelete: () => _confirmarRemocao(autor),
          );
        },
      ),
    );
  }
}
