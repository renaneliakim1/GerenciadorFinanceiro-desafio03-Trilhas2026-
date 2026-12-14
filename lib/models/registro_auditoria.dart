/// Tipo de ação registrada na auditoria do sistema.
enum AcaoAuditoria {
  criou('CRIOU'),
  editou('EDITOU'),
  deletou('DELETOU'),
  visualizou('VISUALIZOU'),
  filtrou('FILTROU'),
  configurou('CONFIGUROU'),
  alerta('ALERTA'),
  sistema('SISTEMA');

  /// Rótulo exibido nos relatórios de auditoria.
  final String label;

  const AcaoAuditoria(this.label);
}

/// Representa um evento de auditoria com data/hora e detalhes da atividade.
class RegistroAuditoria {
  /// Identificador sequencial do registro de auditoria.
  final int id;

  /// Momento exato em que a atividade foi realizada pelo usuário.
  final DateTime dataHora;

  /// Categoria da ação executada.
  final AcaoAuditoria acao;

  /// Identificador da movimentação afetada, quando aplicável.
  final int? movimentacaoId;

  /// Descrição completa do que o usuário fez ou visualizou.
  final String detalhes;

  const RegistroAuditoria({
    required this.id,
    required this.dataHora,
    required this.acao,
    this.movimentacaoId,
    required this.detalhes,
  });
}
