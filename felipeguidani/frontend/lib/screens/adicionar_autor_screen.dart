import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';

/// Tela de formulário para criação de um novo Autor.
///
/// Realiza a requisição POST /autores na API ao confirmar o formulário.
class AdicionarAutorScreen extends StatefulWidget {
  final ApiService apiService;

  const AdicionarAutorScreen({super.key, required this.apiService});

  @override
  State<AdicionarAutorScreen> createState() => _AdicionarAutorScreenState();
}

class _AdicionarAutorScreenState extends State<AdicionarAutorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _nacionalidadeController = TextEditingController();
  final _anoNascimentoController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nomeController.dispose();
    _nacionalidadeController.dispose();
    _anoNascimentoController.dispose();
    super.dispose();
  }

  /// Submete o formulário e cria o autor via API.
  Future<void> _submeter() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await widget.apiService.criarAutor(
        nome: _nomeController.text.trim(),
        nacionalidade: _nacionalidadeController.text.trim(),
        anoNascimento: int.parse(_anoNascimentoController.text),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Autor criado com sucesso.'),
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
        title: const Text('Novo Autor'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Ícone decorativo
              const Center(
                child: Icon(Icons.person_add_alt_1, size: 64, color: Colors.blue),
              ),
              const SizedBox(height: 24),
              // Campo Nome
              TextFormField(
                controller: _nomeController,
                decoration: InputDecoration(
                  labelText: 'Nome completo *',
                  hintText: 'Ex: Machado de Assis',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'O nome é obrigatório.';
                  }
                  if (value.trim().length < 3) {
                    return 'O nome deve ter pelo menos 3 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Campo Nacionalidade
              TextFormField(
                controller: _nacionalidadeController,
                decoration: InputDecoration(
                  labelText: 'Nacionalidade *',
                  hintText: 'Ex: Brasileiro',
                  prefixIcon: const Icon(Icons.flag),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'A nacionalidade é obrigatória.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Campo Ano de Nascimento
              TextFormField(
                controller: _anoNascimentoController,
                decoration: InputDecoration(
                  labelText: 'Ano de nascimento *',
                  hintText: 'Ex: 1839',
                  prefixIcon: const Icon(Icons.cake),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'O ano de nascimento é obrigatório.';
                  }
                  final ano = int.tryParse(value);
                  if (ano == null || ano < 1000 || ano > DateTime.now().year) {
                    return 'Informe um ano válido.';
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
                label: Text(_isLoading ? 'Salvando...' : 'Salvar Autor'),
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
