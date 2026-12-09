# FinanDart — Gerenciador Financeiro de Terminal

Aplicação de linha de comando (CLI) desenvolvida em **Dart** para controle financeiro pessoal diretamente no terminal. Permite registrar receitas e despesas em memória, consultar e filtrar movimentações, remover lançamentos por identificador e visualizar um resumo financeiro completo com cálculo assíncrono e agrupamento de gastos por categoria.

---

## Integrantes e Trilha

* **Integrantes:** `[Seu Nome Completo]` *(e `[Nome da Dupla]`, se aplicável)*
* **Trilha:** `[Nome da Trilha / Turma]`

> *Lembre-se de substituir os campos entre colchetes pelos seus dados antes da entrega.*

---

## Funcionalidades

* **Boas-vindas e menu interativo:** execução contínua no terminal com leitura de opções via `stdin.readLineSync()`.
* **Cadastro de movimentações:** registro de **Receitas** e **Despesas** com identificador único automático (`id`), descrição, valor e categoria (sugestões pré-definidas ou categoria personalizada).
* **Listagem completa:** exibição de todas as movimentações registradas com ID, tipo, categoria, descrição e valor formatado em reais (`R$ 0,00`).
* **Filtros:** consulta filtrada por tipo (`Receita` ou `Despesa`) ou por categoria.
* **Edição e remoção por ID:** alteração de movimentações existentes ou exclusão pelo identificador único com atualização imediata dos totais e do saldo.
* **Auditoria completa do usuário:** histórico cronológico com data e hora de toda atividade no sistema — incluindo início/fim de sessão, criações, edições, exclusões, visualizações (listagem, resumo, planejamento e a própria auditoria), filtros, configurações de limites/metas, alertas e tentativas inválidas.
* **Limites e metas:** definição de limite geral de gastos, limites por categoria (notificando quando atingidos ou ultrapassados sem impedir novos cadastros) e meta de saldo positivo com acompanhamento de progresso.
* **Exportação em PDF (Dart puro):** geração de relatório `.pdf` completo (resumo, limites/metas, movimentações por categoria e auditoria) sem dependências externas.
* **Resumo financeiro assíncrono:** simulação de carregamento com `Future`, `async`, `await` e `Future.delayed`, exibindo total de receitas, total de despesas, saldo disponível (incluindo saldo negativo) e gastos agrupados por categoria em `Map<String, double>`.
* **Validações e tratamento de erros:** uso de `try/catch` para impedir encerramentos inesperados diante de textos inválidos, valores negativos/zero/`NaN`/`Infinity`, descrições ou categorias vazias, opções de menu inválidas e IDs inexistentes.

---

## Estrutura do Projeto

O projeto mantém a estrutura padrão criada com `dart create -t console`:

```text
gerenciador_financeiro/
├── bin/
│   └── gerenciador_financeiro.dart       # Ponto de entrada e fluxo do menu no terminal
├── lib/
│   ├── gerenciador_financeiro.dart       # Exportação central dos módulos da biblioteca
│   ├── data/
│   │   └── dados_ficticios.dart          # Categorias sugeridas e registros fictícios para testes
│   ├── models/
│   │   ├── movimentacao.dart             # Enum TipoMovimentacao e classe Movimentacao
│   │   ├── planejamento_financeiro.dart  # Classes AlertaLimite e StatusPlanejamento
│   │   ├── registro_auditoria.dart       # Enum AcaoAuditoria e classe RegistroAuditoria
│   │   └── resumo_financeiro.dart        # Classe ResumoFinanceiro
│   ├── services/
│   │   └── financeiro_service.dart       # Regras de negócio, List, Map e resumo assíncrono
│   ├── ui/
│   │   └── terminal_ui.dart              # Exibição de menus, tabelas, resumo e leitura de entrada
│   └── utils/
│       ├── formatadores.dart             # Formatação monetária em reais (R$) e linhas
│       └── pdf_exporter.dart             # Gerador de relatório PDF 1.4 em Dart puro
├── test/
│   └── gerenciador_financeiro_test.dart  # Testes unitários das classes e regras financeiras
├── analysis_options.yaml
└── pubspec.yaml
```

---

## Como Executar

1. Acesse a pasta do projeto no terminal:

```powershell
cd gerenciador_financeiro
```

2. Execute o gerenciador financeiro:

```powershell
dart run
```

3. *(Opcional)* Execute os testes unitários e a análise estática:

```powershell
dart test
dart analyze
```

---

## Uso de Inteligência Artificial

* **Como ajudou:** A IA auxiliou na organização modular entre `bin/` e `lib/`, na estruturação das classes `Movimentacao`, `ResumoFinanceiro` e `FinanceiroService`, na criação de dados fictícios iniciais, na escrita da documentação e na elaboração de casos de teste.
* **O que foi adaptado:** Ajustamos o formato de saída no terminal (layout do menu, formatação de valores em reais com separador de milhar e vírgula decimal, suporte a entrada com vírgula ou ponto nos valores e escolha de categorias por número ou texto personalizado) além dos dados de identificação do grupo no `README.md`.
* **Como foi verificado:** O projeto foi verificado com análise estática (`dart analyze`), execução completa pelo terminal (`dart run`) simulando cadastros válidos e inválidos, filtros por tipo e categoria, remoção de registros por ID existente e inexistente e carregamento assíncrono do resumo financeiro.
