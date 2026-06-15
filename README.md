# Minhas Finanças (Flutter)

App simples de controle de receitas e despesas, com banco de dados local
(SQLite) e gráficos que mostram a evolução do saldo ao longo dos meses —
incluindo em quais meses você ficou no vermelho e a partir de quando o
saldo acumulado passou a ficar no verde.

## Funcionalidades

- Cadastro de receitas e despesas (descrição, valor, categoria, data)
- Dados salvos localmente no aparelho (SQLite via `sqflite`) — funcionam
  offline e persistem entre aberturas do app
- Dashboard com:
  - Saldo total
  - Receitas e despesas do mês atual
  - Gráfico de barras do **saldo mensal** (verde = positivo, vermelho = negativo)
  - Gráfico de barras do **saldo acumulado** (mostra claramente quando você
    saiu do vermelho e passou para o verde)
  - Gráfico de pizza com despesas por categoria
- Histórico de lançamentos com opção de excluir (arraste para a esquerda)

## Como rodar o projeto

Este pacote contém apenas a pasta `lib/` e o `pubspec.yaml` — não inclui as
pastas nativas (`android/`, `ios/`, etc.), que são geradas automaticamente
pelo próprio Flutter. Para rodar:

1. Tenha o [Flutter SDK](https://docs.flutter.dev/get-started/install)
   instalado e um emulador/dispositivo configurado.

2. Crie um novo projeto Flutter (isso gera as pastas nativas):
   ```bash
   flutter create js_financas
   cd js_financas
   ```

3. Substitua o `pubspec.yaml` gerado pelo `pubspec.yaml` deste pacote, e
   substitua a pasta `lib/` gerada pela pasta `lib/` deste pacote.

4. Baixe as dependências:
   ```bash
   flutter pub get
   ```

5. Rode o app (com um emulador aberto ou dispositivo conectado):
   ```bash
   flutter run
   ```

## Estrutura do código

```
lib/
├── main.dart                     # ponto de entrada do app
├── models/transaction.dart       # modelo de um lançamento
├── database/database_helper.dart # banco local (SQLite) e consultas
├── utils/
│   ├── categories.dart           # categorias de receita/despesa
│   └── formatters.dart           # formatação de moeda, data, mês
├── widgets/
│   ├── summary_card.dart
│   ├── balance_bar_chart.dart    # gráfico verde/vermelho reutilizável
│   └── category_pie_chart.dart
└── screens/
    ├── main_screen.dart          # navegação inferior + botão "+"
    ├── dashboard_screen.dart     # tela inicial com gráficos
    ├── history_screen.dart       # lista de lançamentos
    └── add_transaction_screen.dart
```

## Personalizações fáceis

- **Categorias**: edite as listas em `lib/utils/categories.dart`.
- **Cores de verde/vermelho**: estão centralizadas em
  `BalanceBarChart.positiveColor` e `BalanceBarChart.negativeColor`
  (`lib/widgets/balance_bar_chart.dart`).
- **Cor principal do app**: `seedColor` em `lib/main.dart`.
