/// Alerta emitido quando um limite de gastos é alcançado ou ultrapassado.
class AlertaLimite {
  /// Descrição do limite (geral ou nome da categoria).
  final String titulo;

  /// Valor total de despesas já acumulado.
  final double gastoAtual;

  /// Teto definido pelo usuário.
  final double limite;

  const AlertaLimite({
    required this.titulo,
    required this.gastoAtual,
    required this.limite,
  });

  /// Indica se o gasto superou estritamente o limite definido.
  bool get ultrapassado => gastoAtual > limite;

  /// Valor excedente acima do limite (zero quando apenas igualou o limite).
  double get excesso => ultrapassado ? gastoAtual - limite : 0.0;
}

/// Consolida a situação atual dos limites de gastos e da meta de saldo.
class StatusPlanejamento {
  /// Limite geral de despesas definido pelo usuário (`null` se não definido).
  final double? limiteGeralDespesas;

  /// Total acumulado de despesas.
  final double totalDespesas;

  /// Limites por categoria definidos pelo usuário.
  final Map<String, double> limitesPorCategoria;

  /// Gastos atuais agrupados por categoria.
  final Map<String, double> gastosPorCategoria;

  /// Meta de saldo positivo definida pelo usuário (`null` se não definida).
  final double? metaSaldoPositivo;

  /// Saldo líquido atual (receitas menos despesas).
  final double saldoAtual;

  const StatusPlanejamento({
    required this.limiteGeralDespesas,
    required this.totalDespesas,
    required this.limitesPorCategoria,
    required this.gastosPorCategoria,
    required this.metaSaldoPositivo,
    required this.saldoAtual,
  });

  /// Indica se a meta de saldo positivo foi atingida.
  bool get metaAtingida =>
      metaSaldoPositivo != null && saldoAtual >= metaSaldoPositivo!;

  /// Quanto falta para atingir a meta de saldo positivo (0 se já atingida).
  double get quantoFaltaMeta {
    if (metaSaldoPositivo == null) {
      return 0.0;
    }
    final diferenca = metaSaldoPositivo! - saldoAtual;
    return diferenca > 0 ? diferenca : 0.0;
  }

  /// Percentual concluído da meta (entre 0 e 100+).
  double get percentualMeta {
    if (metaSaldoPositivo == null || metaSaldoPositivo! <= 0 || saldoAtual <= 0) {
      return 0.0;
    }
    return (saldoAtual / metaSaldoPositivo!) * 100;
  }
}
