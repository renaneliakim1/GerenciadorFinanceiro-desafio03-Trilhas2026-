import '../models/movimentacao.dart';
import '../models/registro_auditoria.dart';

/// Formata um valor numérico em reais (R$) com duas casas decimais.
String formatarMoeda(double valor) {
  final negativo = valor < 0;
  final texto = valor.abs().toStringAsFixed(2);
  final partes = texto.split('.');
  final inteiro = partes[0];
  final decimal = partes[1];

  final buffer = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    final posRestante = inteiro.length - i;
    if (i > 0 && posRestante % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(inteiro[i]);
  }

  final sinal = negativo ? '-' : '';
  return '${sinal}R\$ ${buffer.toString()},$decimal';
}

/// Formata um [DateTime] no padrão brasileiro `dd/MM/yyyy HH:mm:ss`.
String formatarDataHora(DateTime dataHora) {
  final dia = dataHora.day.toString().padLeft(2, '0');
  final mes = dataHora.month.toString().padLeft(2, '0');
  final ano = dataHora.year.toString().padLeft(4, '0');
  final hora = dataHora.hour.toString().padLeft(2, '0');
  final minuto = dataHora.minute.toString().padLeft(2, '0');
  final segundo = dataHora.second.toString().padLeft(2, '0');

  return '$dia/$mes/$ano $hora:$minuto:$segundo';
}

/// Formata uma movimentação em uma linha legível para exibição no terminal.
String formatarLinhaMovimentacao(Movimentacao m) {
  final idTexto = '#${m.id.toString().padLeft(3, '0')}';
  final tipoTexto = m.tipo.label.padRight(7);
  final categoriaTexto = m.categoria.padRight(14);
  final valorTexto = '${m.sinal} ${formatarMoeda(m.valor)}';

  return '$idTexto | $tipoTexto | $categoriaTexto | ${m.descricao} ($valorTexto)';
}

/// Formata uma movimentação para exibição dentro do bloco da sua categoria.
String formatarItemNaCategoria(Movimentacao m) {
  final idTexto = '#${m.id.toString().padLeft(3, '0')}';
  final tipoTexto = m.tipo.label.padRight(7);
  final valorTexto = '${m.sinal} ${formatarMoeda(m.valor)}';

  return '  $idTexto | $tipoTexto | ${m.descricao} ($valorTexto)';
}

/// Agrupa uma lista de movimentações por categoria (sem diferenciar maiúsculas).
Map<String, List<Movimentacao>> agruparMovimentacoesPorCategoria(
  List<Movimentacao> movimentacoes,
) {
  final agrupado = <String, List<Movimentacao>>{};
  final chaveParaNome = <String, String>{};

  for (final m in movimentacoes) {
    final chave = m.categoria.toLowerCase();
    final nomeExibicao = chaveParaNome.putIfAbsent(chave, () => m.categoria);
    agrupado.putIfAbsent(nomeExibicao, () => []).add(m);
  }

  return {
    for (final entrada in agrupado.entries)
      entrada.key: List.unmodifiable(entrada.value),
  };
}

/// Formata um registro de auditoria para exibição no terminal.
String formatarLinhaAuditoria(RegistroAuditoria registro) {
  final data = formatarDataHora(registro.dataHora);
  final acao = registro.acao.label.padRight(10);
  final movId = registro.movimentacaoId != null
      ? '#${registro.movimentacaoId.toString().padLeft(3, '0')}'
      : '----';

  return '[$data] $acao | $movId | ${registro.detalhes}';
}
