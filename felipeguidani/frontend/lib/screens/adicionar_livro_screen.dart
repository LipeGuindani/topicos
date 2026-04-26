import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';

/// Tela de formulário para criação de um novo Livro.
///
/// Realiza a requisição POST /livros na API ao confirmar o formulário.
class AdicionarLivroScreen extends StatefulWidget {
  final ApiService apiService;
  final int autorId;
  final String nomeAutor;

  const AdicionarLivroScreen({
    super.key,
    required this.apiService,
    required this.autorId,
    required this.nomeAutor,
  });

  @override
  State<AdicionarLivroScreen> createState() => _AdicionarLivroScreenState();
}

class _AdicionarLivroScreenState extends State<AdicionarLivroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _generoController = TextEditingController();
  final _anoPublicacaoController = TextEditingController();
  final _isbnController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _tituloController.dispose();
    _generoController.dispose();
    _anoPublicacaoController.dispose();
    _isbnController.dispose();
    super.dispose();
  }

  /// Submete o formulário e cria o livro via API.
  Future<void> _submeter() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await widget.apiService.criarLivro(
        titulo: _tituloController.text.trim(),
        genero: _generoController.text.trim(),
        anoPublicacao: int.parse(_anoPublicacaoController.text),
        isbn: _isbnController.text.trim(),
        autorId: widget.autorId,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Livro criado com sucesso.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: ${e.toString().replaceFirst('Exception: ', '')}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo Livro'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Indicador do autor
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Autor: ${widget.nomeAutor}',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Campo Título
              TextFormField(
                controller: _tituloController,
                decoration: InputDecoration(
                  labelText: 'Título *',
                  hintText: 'Ex: Dom Casmurro',
                  prefixIcon: const Icon(Icons.menu_book),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'O título é obrigatório.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Campo Gênero
              TextFormField(
                controller: _generoController,
                decoration: InputDecoration(
                  labelText: 'Gênero *',
                  hintText: 'Ex: Romance, Ficção, Poesia...',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'O gênero é obrigatório.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Campo Ano de Publicação
              TextFormField(
                controller: _anoPublicacaoController,
                decoration: InputDecoration(
                  labelText: 'Ano de publicação *',
                  hintText: 'Ex: 1899',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'O ano de publicação é obrigatório.';
                  }
                  final ano = int.tryParse(value);
                  if (ano == null || ano < 1000 || ano > DateTime.now().year + 5) {
                    return 'Informe um ano válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Campo ISBN
              TextFormField(
                controller: _isbnController,
                decoration: InputDecoration(
                  labelText: 'ISBN *',
                  hintText: 'Ex: 978-85-359-0277-5',
                  prefixIcon: const Icon(Icons.qr_code),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'O ISBN é obrigatório.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              // Botão de salvar
              FilledButton.icon(
                onPressed: _isLoading ? null : _submeter,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save),
                label: Text(_isLoading ? 'Salvando...' : 'Salvar Livro'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
