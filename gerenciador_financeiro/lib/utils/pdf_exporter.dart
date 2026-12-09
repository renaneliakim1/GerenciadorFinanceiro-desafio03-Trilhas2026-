import 'dart:convert';
import 'dart:typed_data';

import '../models/movimentacao.dart';
import '../models/planejamento_financeiro.dart';
import '../models/registro_auditoria.dart';
import '../models/resumo_financeiro.dart';
import 'formatadores.dart';

class _LinhaPdf {
  final String texto;
  final bool negrito;

  const _LinhaPdf(this.texto, {this.negrito = false});
}

/// Gera os bytes de um documento PDF 1.4 válido em Dart puro (sem pacotes externos).
Uint8List gerarRelatorioPdfBytes({
  required List<Movimentacao> movimentacoes,
  required ResumoFinanceiro resumo,
  required StatusPlanejamento planejamento,
  required List<RegistroAuditoria> auditoria,
  DateTime? geradoEm,
}) {
  final agora = geradoEm ?? DateTime.now();
  final linhas = _montarLinhasRelatorio(
    movimentacoes: movimentacoes,
    resumo: resumo,
    planejamento: planejamento,
    auditoria: auditoria,
    geradoEm: agora,
  );

  return _renderizarPdf(linhas);
}

List<_LinhaPdf> _montarLinhasRelatorio({
  required List<Movimentacao> movimentacoes,
  required ResumoFinanceiro resumo,
  required StatusPlanejamento planejamento,
  required List<RegistroAuditoria> auditoria,
  required DateTime geradoEm,
}) {
  final linhas = <_LinhaPdf>[
    const _LinhaPdf('FinanDart - Relatorio Financeiro Completo', negrito: true),
    _LinhaPdf('Gerado em: ${formatarDataHora(geradoEm)}'),
    const _LinhaPdf(
      '================================================================================',
    ),
    const _LinhaPdf(''),
    const _LinhaPdf('1. RESUMO FINANCEIRO', negrito: true),
    const _LinhaPdf(
      '--------------------------------------------------------------------------------',
    ),
    _LinhaPdf('Movimentacoes registradas : ${resumo.quantidadeMovimentacoes}'),
    _LinhaPdf('Total de receitas         : ${formatarMoeda(resumo.totalReceitas)}'),
    _LinhaPdf('Total de despesas         : ${formatarMoeda(resumo.totalDespesas)}'),
    _LinhaPdf(
      'Saldo disponivel          : ${formatarMoeda(resumo.saldo)}'
      '${resumo.saldo < 0 ? ' (negativo)' : ''}',
    ),
    const _LinhaPdf(''),
    const _LinhaPdf('Gastos por categoria:', negrito: true),
  ];

  if (resumo.gastosPorCategoria.isEmpty) {
    linhas.add(const _LinhaPdf('  Nenhuma despesa registrada ate o momento.'));
  } else {
    final entradas = resumo.gastosPorCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    for (final entrada in entradas) {
      final percentual = resumo.totalDespesas > 0
          ? (entrada.value / resumo.totalDespesas) * 100
          : 0.0;
      linhas.add(
        _LinhaPdf(
          '  - ${entrada.key.padRight(18)}: '
          '${formatarMoeda(entrada.value)} (${percentual.toStringAsFixed(1)}%)',
        ),
      );
    }
  }

  linhas.addAll([
    const _LinhaPdf(''),
    const _LinhaPdf('2. LIMITES E METAS', negrito: true),
    const _LinhaPdf(
      '--------------------------------------------------------------------------------',
    ),
  ]);

  if (planejamento.limiteGeralDespesas == null &&
      planejamento.limitesPorCategoria.isEmpty) {
    linhas.add(const _LinhaPdf('Limites de gastos: nenhum definido.'));
  } else {
    if (planejamento.limiteGeralDespesas != null) {
      final limite = planejamento.limiteGeralDespesas!;
      linhas.add(
        _LinhaPdf(
          'Limite geral: ${formatarMoeda(planejamento.totalDespesas)} / '
          '${formatarMoeda(limite)} '
          '(${_descreverStatusLimite(planejamento.totalDespesas, limite)})',
        ),
      );
    }

    final gastosPorChave = <String, double>{
      for (final e in planejamento.gastosPorCategoria.entries)
        e.key.toLowerCase(): e.value,
    };

    for (final entrada in planejamento.limitesPorCategoria.entries) {
      final gastoCat = gastosPorChave[entrada.key.toLowerCase()] ?? 0.0;
      linhas.add(
        _LinhaPdf(
          'Limite ${entrada.key}: ${formatarMoeda(gastoCat)} / '
          '${formatarMoeda(entrada.value)} '
          '(${_descreverStatusLimite(gastoCat, entrada.value)})',
        ),
      );
    }
  }

  if (planejamento.metaSaldoPositivo == null) {
    linhas.add(const _LinhaPdf('Meta de saldo positivo: nenhuma definida.'));
  } else {
    final meta = planejamento.metaSaldoPositivo!;
    final situacao = planejamento.metaAtingida
        ? 'Meta atingida!'
        : 'Faltam ${formatarMoeda(planejamento.quantoFaltaMeta)}';
    linhas.add(
      _LinhaPdf(
        'Meta de saldo positivo: ${formatarMoeda(planejamento.saldoAtual)} -> '
        'Meta ${formatarMoeda(meta)} '
        '(${planejamento.percentualMeta.toStringAsFixed(1)}% - $situacao)',
      ),
    );
  }

  linhas.addAll([
    const _LinhaPdf(''),
    const _LinhaPdf('3. MOVIMENTACOES POR CATEGORIA', negrito: true),
    const _LinhaPdf(
      '--------------------------------------------------------------------------------',
    ),
  ]);

  if (movimentacoes.isEmpty) {
    linhas.add(const _LinhaPdf('Nenhuma movimentacao registrada.'));
  } else {
    final porCategoria = agruparMovimentacoesPorCategoria(movimentacoes);
    for (final entrada in porCategoria.entries) {
      var subtotal = 0.0;
      for (final item in entrada.value) {
        subtotal += item.tipo == TipoMovimentacao.receita
            ? item.valor
            : -item.valor;
      }
      final sinal = subtotal >= 0 ? '+' : '-';
      linhas.add(
        _LinhaPdf(
          '[ ${entrada.key} ] (${entrada.value.length} registro(s) | '
          'Subtotal: $sinal ${formatarMoeda(subtotal.abs())})',
          negrito: true,
        ),
      );
      for (final item in entrada.value) {
        linhas.add(_LinhaPdf(formatarItemNaCategoria(item)));
      }
      linhas.add(const _LinhaPdf(''));
    }
  }

  linhas.addAll([
    const _LinhaPdf('4. AUDITORIA DO USUARIO', negrito: true),
    const _LinhaPdf(
      '--------------------------------------------------------------------------------',
    ),
  ]);

  if (auditoria.isEmpty) {
    linhas.add(const _LinhaPdf('Nenhuma atividade registrada.'));
  } else {
    for (final registro in auditoria) {
      linhas.add(_LinhaPdf(formatarLinhaAuditoria(registro)));
    }
  }

  return _quebrarLinhasLongas(linhas, maxColunas: 84);
}

String _descreverStatusLimite(double gasto, double limite) {
  final percentual = (gasto / limite) * 100;
  if (gasto > limite) {
    return '${percentual.toStringAsFixed(1)}% - ULTRAPASSADO';
  }
  if (gasto == limite) {
    return '100.0% - ATINGIDO';
  }
  return '${percentual.toStringAsFixed(1)}% - Dentro do limite';
}

List<_LinhaPdf> _quebrarLinhasLongas(
  List<_LinhaPdf> originais, {
  required int maxColunas,
}) {
  final resultado = <_LinhaPdf>[];
  for (final linha in originais) {
    if (linha.texto.length <= maxColunas) {
      resultado.add(linha);
      continue;
    }

    var restante = linha.texto;
    while (restante.length > maxColunas) {
      var corte = restante.lastIndexOf(' ', maxColunas);
      if (corte <= 0) {
        corte = maxColunas;
      }
      resultado.add(
        _LinhaPdf(restante.substring(0, corte), negrito: linha.negrito),
      );
      restante = '  ${restante.substring(corte).trimLeft()}';
    }
    if (restante.trim().isNotEmpty) {
      resultado.add(_LinhaPdf(restante, negrito: linha.negrito));
    }
  }
  return resultado;
}

Uint8List _renderizarPdf(List<_LinhaPdf> linhas) {
  const linhasPorPagina = 54;
  final paginas = <List<_LinhaPdf>>[];

  for (var i = 0; i < linhas.length; i += linhasPorPagina) {
    final fim = (i + linhasPorPagina < linhas.length)
        ? i + linhasPorPagina
        : linhas.length;
    paginas.add(linhas.sublist(i, fim));
  }
  if (paginas.isEmpty) {
    paginas.add(const [_LinhaPdf('')]);
  }

  final objetos = <int, String>{};
  final idsPaginas = <int>[];
  var proximoObjId = 5;

  for (var idx = 0; idx < paginas.length; idx++) {
    final pageId = proximoObjId++;
    final contentId = proximoObjId++;
    idsPaginas.add(pageId);

    final streamTexto = _gerarStreamPagina(
      paginas[idx],
      numeroPagina: idx + 1,
      totalPaginas: paginas.length,
    );
    final tamanhoStream = _codificarWinAnsi(streamTexto).length;

    objetos[pageId] =
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
        '/Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> '
        '/Contents $contentId 0 R >>';
    objetos[contentId] =
        '<< /Length $tamanhoStream >>\nstream\n$streamTexto\nendstream';
  }

  final kids = idsPaginas.map((id) => '$id 0 R').join(' ');
  objetos[1] = '<< /Type /Catalog /Pages 2 0 R >>';
  objetos[2] = '<< /Type /Pages /Kids [$kids] /Count ${idsPaginas.length} >>';
  objetos[3] =
      '<< /Type /Font /Subtype /Type1 /BaseFont /Courier /Encoding /WinAnsiEncoding >>';
  objetos[4] =
      '<< /Type /Font /Subtype /Type1 /BaseFont /Courier-Bold /Encoding /WinAnsiEncoding >>';

  final saida = BytesBuilder();
  saida.add(_codificarWinAnsi('%PDF-1.4\n%\xE2\xE3\xCF\xD3\n'));

  final totalObjetos = proximoObjId - 1;
  final offsets = List<int>.filled(totalObjetos + 1, 0);

  for (var id = 1; id <= totalObjetos; id++) {
    offsets[id] = saida.length;
    saida.add(_codificarWinAnsi('$id 0 obj\n${objetos[id]}\nendobj\n'));
  }

  final inicioXref = saida.length;
  final xref = StringBuffer()
    ..writeln('xref')
    ..writeln('0 ${totalObjetos + 1}')
    ..write('0000000000 65535 f \n');

  for (var id = 1; id <= totalObjetos; id++) {
    final offsetFormatado = offsets[id].toString().padLeft(10, '0');
    xref.write('$offsetFormatado 00000 n \n');
  }

  xref
    ..writeln('trailer')
    ..writeln('<< /Size ${totalObjetos + 1} /Root 1 0 R >>')
    ..writeln('startxref')
    ..writeln('$inicioXref')
    ..writeln('%%EOF');

  saida.add(_codificarWinAnsi(xref.toString()));
  return saida.toBytes();
}

String _gerarStreamPagina(
  List<_LinhaPdf> linhas, {
  required int numeroPagina,
  required int totalPaginas,
}) {
  final buffer = StringBuffer()..writeln('BT');
  var y = 800.0;
  const x = 40.0;
  const espacamento = 13.5;

  for (final linha in linhas) {
    final fonte = linha.negrito ? '/F2' : '/F1';
    final textoEscapado = _escaparTextoPdf(linha.texto);
    buffer
      ..writeln('$fonte 9.5 Tf')
      ..writeln('1 0 0 1 $x ${y.toStringAsFixed(1)} Tm')
      ..writeln('($textoEscapado) Tj');
    y -= espacamento;
  }

  final rodape = _escaparTextoPdf(
    'FinanDart - Pagina $numeroPagina de $totalPaginas',
  );
  buffer
    ..writeln('/F1 8.5 Tf')
    ..writeln('1 0 0 1 $x 28.0 Tm')
    ..writeln('($rodape) Tj')
    ..write('ET');

  return buffer.toString();
}

String _escaparTextoPdf(String texto) {
  return texto
      .replaceAll(r'\', r'\\')
      .replaceAll('(', r'\(')
      .replaceAll(')', r'\)');
}

List<int> _codificarWinAnsi(String texto) {
  final higienizado = StringBuffer();
  for (final codeUnit in texto.codeUnits) {
    if (codeUnit <= 0xFF) {
      higienizado.writeCharCode(codeUnit);
    } else {
      higienizado.write('?');
    }
  }
  return latin1.encode(higienizado.toString());
}
