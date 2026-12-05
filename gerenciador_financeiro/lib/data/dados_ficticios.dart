import '../models/movimentacao.dart';

/// Categorias sugeridas para cadastro de receitas.
const List<String> categoriasReceita = [
  'Salário',
  'Freelance',
  'Investimentos',
  'Presente',
  'Outros',
];

/// Categorias sugeridas para cadastro de despesas.
const List<String> categoriasDespesa = [
  'Alimentação',
  'Moradia',
  'Transporte',
  'Lazer',
  'Saúde',
  'Educação',
  'Outros',
];

/// Gera movimentações fictícias para testar a exibição inicial do sistema.
List<Movimentacao> gerarMovimentacoesFicticias() {
  return const [
    Movimentacao(
      id: 1,
      descricao: 'Salário mensal',
      valor: 3800.00,
      tipo: TipoMovimentacao.receita,
      categoria: 'Salário',
    ),
    Movimentacao(
      id: 2,
      descricao: 'Projeto freelancer web',
      valor: 950.00,
      tipo: TipoMovimentacao.receita,
      categoria: 'Freelance',
    ),
    Movimentacao(
      id: 3,
      descricao: 'Supermercado da semana',
      valor: 420.75,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Alimentação',
    ),
    Movimentacao(
      id: 4,
      descricao: 'Aluguel do apartamento',
      valor: 1450.00,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Moradia',
    ),
    Movimentacao(
      id: 5,
      descricao: 'Passagem e transporte app',
      valor: 185.50,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Transporte',
    ),
    Movimentacao(
      id: 6,
      descricao: 'Cinema e lanche',
      valor: 92.00,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Lazer',
    ),
  ];
}
