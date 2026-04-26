# Trabalho Prático — Full Stack com Dart

Este repositório contém o desenvolvimento completo do Trabalho Prático para a disciplina de **Tópicos Especiais**, ministrada pelo professor **Matheus Henrique Barquette**.

## 📚 Tema: Biblioteca (Autores × Livros)

O domínio escolhido foi uma Biblioteca Digital, implementando um relacionamento **1:N** entre as entidades **Autor** (pai) e **Livro** (filho).

### Entregáveis:
1.  **API REST (Backend)**: Desenvolvida em Dart com o pacote `Shelf`.
2.  **Documentação Postman**: Coleção exportada com 11 requests documentados.
3.  **App Flutter (Frontend)**: Tela de listagem de livros consumindo a API.
4.  **Apresentação da Arquitetura**: Slides detalhando o System Design.

---

## 🚀 Como Executar o Projeto

### 1. Backend (API REST)
A API armazena os dados em memória e escuta na porta `8080`.

```bash
cd backend
dart pub get
dart bin/server.dart
```
A API estará disponível em: `http://localhost:8080`

### 2. Frontend (Flutter)
O app Flutter consome a API local para listar os autores e seus respectivos livros.

```bash
cd frontend
fluuter create .
flutter pub get
flutter run
```
*Nota: Certifique-se de que o backend está rodando antes de iniciar o frontend.*

### 3. Postman
Importe o arquivo `postman/collection.json` no seu Postman para testar os 11 endpoints.

---

## 🛠️ Tecnologias Utilizadas

-   **Dart SDK**: 3.11.4
-   **Shelf**: Framework HTTP para o backend.
-   **Flutter**: Framework para a interface mobile.
-   **Postman**: Para documentação e testes de API.

---

## 📐 Estrutura do Repositório

```text
felipeguindani/
├── backend/          # Código Dart/Shelf (API)
├── frontend/         # Projeto Flutter (App)
├── postman/          # Coleção exportada (JSON)
└── README.md         # Instruções de execução
```

---

## 📋 Requisitos da API (11 Rotas)

### Autores (Entidade Pai)
- `GET /autores`: Listar todos
- `GET /autores/:id`: Buscar por ID
- `POST /autores`: Criar novo
- `PUT /autores/:id`: Atualizar
- `DELETE /autores/:id`: Remover

### Livros (Entidade Filho)
- `GET /livros`: Listar todos
- `GET /livros/:id`: Buscar por ID
- `GET /autores/:id/livros`: Listar livros de um autor (**Rota Aninhada**)
- `POST /livros`: Criar novo (informando `autorId`)
- `PUT /livros/:id`: Atualizar
- `DELETE /livros/:id`: Remover

--- 

## 👤 Autor
Felipe Guindani - Projeto desenvolvido como parte da disciplina de Tópicos Especiais.