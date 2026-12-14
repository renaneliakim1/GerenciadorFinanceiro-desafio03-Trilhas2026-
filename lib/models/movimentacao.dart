/// Tipo de movimentação financeira registrada no sistema.
enum TipoMovimentacao {
  receita('Receita'),
  despesa('Despesa');

  /// Nome legível exibido no terminal.
  final String label;

  const TipoMovimentacao(this.label);
}

/// Representa uma movimentação financeira (receita ou despesa).
class Movimentacao {
  /// Identificador único da movimentação.
  final int id;

  /// Descrição curta do lançamento.
  final String descricao;

  /// Valor monetário positivo em reais.
  final double valor;

  /// Classificação entre receita ou despesa.
  final TipoMovimentacao tipo;

  /// Categoria associada à movimentação.
  final String categoria;

  const Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
  });

  /// Prefixo visual para indicar entrada (+) ou saída (-).
  String get sinal => tipo == TipoMovimentacao.receita ? '+' : '-';

  @override
  String toString() {
    return '[$id] ${tipo.label} | $descricao | $categoria | '
        '${sinal}R\$ ${valor.toStringAsFixed(2)}';
  }
}
