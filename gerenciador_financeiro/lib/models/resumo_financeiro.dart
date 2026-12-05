/// Consolida os totais financeiros e gastos agrupados por categoria.
class ResumoFinanceiro {
  /// Soma de todas as movimentações do tipo receita.
  final double totalReceitas;

  /// Soma de todas as movimentações do tipo despesa.
  final double totalDespesas;

  /// Diferença entre receitas e despesas (pode ser negativa).
  final double saldo;

  /// Mapa com o total de despesas agrupado pelo nome da categoria.
  final Map<String, double> gastosPorCategoria;

  /// Quantidade total de movimentações consideradas no cálculo.
  final int quantidadeMovimentacoes;

  const ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.saldo,
    required this.gastosPorCategoria,
    required this.quantidadeMovimentacoes,
  });
}
