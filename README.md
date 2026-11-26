# Saborê

Aplicativo Flutter para descobrir receitas usando a API pública [DummyJSON Recipes](https://dummyjson.com/docs/recipes).

## Funcionalidades

- Lista receitas e imagens recebidas da API.
- Pesquisa remota por nome, com validação de consulta vazia.
- Exibe ingredientes, instruções, tempo, porções, avaliação e outras informações disponíveis.
- Permite adicionar e remover favoritos durante a sessão.
- Mostra estados de carregamento, erro, nova tentativa e ausência de resultados.

## Organização

- `lib/models`: modelo e leitura dos dados de receita.
- `lib/services`: acesso à API e estado dos favoritos.
- `lib/screens`: exploração, pesquisa, detalhes e favoritos.
- `lib/widgets`: cartão, imagem e mensagens reutilizáveis.

## Dependências e SDK

- Flutter SDK 3.50.1
- Dart SDK 3.14.0
- `material_ui: ^1.11.1` para os componentes Material do Flutter.

## Executar

1. Instale o Flutter SDK compatível.
2. Na pasta do projeto, execute `flutter pub get`.
3. Inicie um emulador ou conecte um dispositivo Android com acesso à internet.
4. Execute `flutter run`.
