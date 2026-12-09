import 'dart:io';

import '../data/dados_ficticios.dart';
import '../models/movimentacao.dart';
import '../models/planejamento_financeiro.dart';
import '../models/registro_auditoria.dart';
import '../models/resumo_financeiro.dart';
import '../utils/formatadores.dart';

/// Exibe o nome do sistema e a mensagem inicial de boas-vindas com animação.
Future<void> exibirBoasVindas() async {
  const largura = 60;
  const titulo = 'FinanDart - Controle no Terminal';
  const borda = '============================================================';
  const spinner = ['|', '/', '-', r'\'];

  stdout.writeln('');

  if (stdout.hasTerminal) {
    // Animação de carregamento com spinner e barra de progresso na mesma linha.
    const totalPassos = 20;
    for (var passo = 1; passo <= totalPassos; passo++) {
      final simbolo = spinner[passo % spinner.length];
      final preenchido = '=' * passo;
      final restante = ' ' * (totalPassos - passo);
      final percentual = (passo * 100 ~/ totalPassos).toString().padLeft(3);
      stdout.write(
        '\r [$simbolo] Iniciando FinanDart [$preenchido$restante] $percentual%',
      );
      await Future.delayed(const Duration(milliseconds: 40));
    }
    stdout.writeln('\r [\$] FinanDart pronto!                                     ');

    // Borda superior crescendo caractere a caractere.
    for (var i = 4; i <= largura; i += 4) {
      stdout.write('\r${'=' * i}');
      await Future.delayed(const Duration(milliseconds: 20));
    }
    stdout.writeln('');

    // Efeito máquina de escrever para o título centralizado.
    final margem = ' ' * ((largura - titulo.length) ~/ 2);
    stdout.write(margem);
    for (var i = 0; i < titulo.length; i++) {
      stdout.write(titulo[i]);
      await Future.delayed(const Duration(milliseconds: 22));
    }
    stdout.writeln('');

    // Borda inferior crescendo.
    for (var i = 4; i <= largura; i += 4) {
      stdout.write('\r${'=' * i}');
      await Future.delayed(const Duration(milliseconds: 20));
    }
    stdout.writeln('');
  } else {
    stdout.writeln(borda);
    stdout.writeln('                  $titulo          ');
    stdout.writeln(borda);
  }

  final mensagens = [
    'Bem-vindo(a) ao seu gerenciador financeiro pessoal!',
    'Organize receitas, controle despesas por categoria e',
    'acompanhe seu saldo de forma simples pelo terminal.',
    borda,
  ];

  for (final linha in mensagens) {
    await Future.delayed(const Duration(milliseconds: 80));
    stdout.writeln(linha);
  }
}

/// Exibe as opções principais do menu interativo.
void exibirMenu() {
  stdout.writeln('');
  stdout.writeln('----------------------- MENU PRINCIPAL ---------------------');
  stdout.writeln(' [1] Cadastrar movimentacao (receita ou despesa)');
  stdout.writeln(' [2] Consultar todas as movimentacoes');
  stdout.writeln(' [3] Filtrar movimentacoes (por tipo ou categoria)');
  stdout.writeln(' [4] Remover movimentacao por ID');
  stdout.writeln(' [5] Consultar resumo financeiro');
  stdout.writeln(' [6] Auditoria (historico de acoes)');
  stdout.writeln(' [7] Editar movimentacao por ID');
  stdout.writeln(' [8] Limites e metas');
  stdout.writeln(' [9] Exportar relatorio em PDF');
  stdout.writeln(' [0] Sair');
  stdout.writeln('------------------------------------------------------------');
}

/// Lê uma linha digitada pelo usuário no terminal usando [stdin.readLineSync].
/// Retorna `null` caso a entrada padrão seja encerrada (EOF).
String? lerLinha(String prompt) {
  stdout.write(prompt);
  return stdin.readLineSync()?.trim();
}

/// Exibe as movimentações financeiras divididas por categoria.
void exibirListaMovimentacoes(
  List<Movimentacao> movimentacoes, {
  String titulo = 'MOVIMENTACOES POR CATEGORIA',
}) {
  stdout.writeln('');
  stdout.writeln('---------------- $titulo -----------------');

  if (movimentacoes.isEmpty) {
    stdout.writeln('Nenhuma movimentacao encontrada.');
    stdout.writeln('------------------------------------------------------------');
    return;
  }

  final porCategoria = agruparMovimentacoesPorCategoria(movimentacoes);

  for (final entrada in porCategoria.entries) {
    final itens = entrada.value;
    var subtotal = 0.0;
    for (final item in itens) {
      subtotal += item.tipo == TipoMovimentacao.receita
          ? item.valor
          : -item.valor;
    }

    final sinalSubtotal = subtotal >= 0 ? '+' : '-';
    final subtotalFormatado = '$sinalSubtotal ${formatarMoeda(subtotal.abs())}';

    stdout.writeln('');
    stdout.writeln(
      '[ ${entrada.key} ] (${itens.length} registro(s) | Subtotal: $subtotalFormatado)',
    );
    for (final movimentacao in itens) {
      stdout.writeln(formatarItemNaCategoria(movimentacao));
    }
  }

  stdout.writeln('------------------------------------------------------------');
  stdout.writeln(
    'Total exibido: ${movimentacoes.length} registro(s) '
    'em ${porCategoria.length} categoria(s).',
  );
}

/// Exibe as categorias sugeridas numeradas para o [tipo] escolhido.
List<String> obterCategoriasPorTipo(TipoMovimentacao tipo) {
  return tipo == TipoMovimentacao.receita
      ? categoriasReceita
      : categoriasDespesa;
}

/// Exibe o resumo financeiro completo com totais, saldo e gastos por categoria.
void exibirResumoFinanceiro(
  ResumoFinanceiro resumo, {
  StatusPlanejamento? planejamento,
}) {
  stdout.writeln('');
  stdout.writeln('==================== RESUMO FINANCEIRO =====================');
  stdout.writeln(
    ' Movimentacoes registradas : ${resumo.quantidadeMovimentacoes}',
  );
  stdout.writeln(
    ' Total de receitas         : ${formatarMoeda(resumo.totalReceitas)}',
  );
  stdout.writeln(
    ' Total de despesas         : ${formatarMoeda(resumo.totalDespesas)}',
  );

  final situacaoSaldo = resumo.saldo < 0 ? ' (negativo)' : '';
  stdout.writeln(
    ' Saldo disponivel          : ${formatarMoeda(resumo.saldo)}$situacaoSaldo',
  );
  stdout.writeln('------------------------------------------------------------');
  stdout.writeln(' Gastos por categoria:');

  if (resumo.gastosPorCategoria.isEmpty) {
    stdout.writeln('   Nenhuma despesa registrada ate o momento.');
  } else {
    final entradas = resumo.gastosPorCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (final entrada in entradas) {
      final percentual = resumo.totalDespesas > 0
          ? (entrada.value / resumo.totalDespesas) * 100
          : 0.0;
      stdout.writeln(
        '   - ${entrada.key.padRight(16)}: '
        '${formatarMoeda(entrada.value)} '
        '(${percentual.toStringAsFixed(1)}%)',
      );
    }
  }

  if (planejamento != null && planejamento.metaSaldoPositivo != null) {
    stdout.writeln('------------------------------------------------------------');
    _imprimirBlocoMeta(planejamento);
  }

  stdout.writeln('============================================================');
}

/// Exibe notificações quando algum limite de gastos é alcançado ou ultrapassado.
void exibirAlertasLimites(List<AlertaLimite> alertas) {
  if (alertas.isEmpty) {
    return;
  }

  stdout.writeln('');
  stdout.writeln('!------------------- NOTIFICACAO DE LIMITE ----------------!');
  for (final alerta in alertas) {
    if (alerta.ultrapassado) {
      stdout.writeln(' [ALERTA] ${alerta.titulo} ultrapassado!');
      stdout.writeln(
        '   Gasto: ${formatarMoeda(alerta.gastoAtual)} | '
        'Limite: ${formatarMoeda(alerta.limite)} '
        '(excesso: ${formatarMoeda(alerta.excesso)})',
      );
    } else {
      stdout.writeln(' [AVISO] ${alerta.titulo} alcancado (100%)!');
      stdout.writeln(
        '   Gasto: ${formatarMoeda(alerta.gastoAtual)} | '
        'Limite: ${formatarMoeda(alerta.limite)}',
      );
    }
  }
  stdout.writeln(' (Cadastro permitido normalmente, sem bloqueio.)');
  stdout.writeln('!----------------------------------------------------------!');
}

String _statusLimiteTexto(double gasto, double limite) {
  final percentual = (gasto / limite) * 100;
  if (gasto > limite) {
    return '${percentual.toStringAsFixed(1)}% - ULTRAPASSADO '
        '(+${formatarMoeda(gasto - limite)})';
  }
  if (gasto == limite) {
    return '100.0% - LIMITE ALCANCADO';
  }
  return '${percentual.toStringAsFixed(1)}% - Dentro do limite';
}

void _imprimirBlocoMeta(StatusPlanejamento status) {
  final meta = status.metaSaldoPositivo!;
  final percentual = status.percentualMeta;
  final barraPreenchida = ((percentual.clamp(0, 100)) / 5).round();
  final barra =
      '${'#' * barraPreenchida}${'-' * (20 - barraPreenchida)}';

  stdout.writeln(
    ' Meta de saldo positivo    : ${formatarMoeda(status.saldoAtual)} -> '
    'Meta ${formatarMoeda(meta)}',
  );
  stdout.writeln(
    ' Progresso                 : [$barra] ${percentual.toStringAsFixed(1)}%',
  );
  if (status.metaAtingida) {
    final excedente = status.saldoAtual - meta;
    stdout.writeln(
      ' Situacao                  : Meta atingida!'
      '${excedente > 0 ? ' (excedente: ${formatarMoeda(excedente)})' : ''}',
    );
  } else {
    stdout.writeln(
      ' Situacao                  : Faltam '
      '${formatarMoeda(status.quantoFaltaMeta)} para atingir a meta.',
    );
  }
}

/// Exibe o painel completo de limites de gastos e meta de saldo positivo.
void exibirPlanejamento(StatusPlanejamento status) {
  stdout.writeln('');
  stdout.writeln('==================== LIMITES E METAS =======================');

  stdout.writeln(' Limites de gastos:');
  if (status.limiteGeralDespesas == null && status.limitesPorCategoria.isEmpty) {
    stdout.writeln('   Nenhum limite definido ate o momento.');
  } else {
    if (status.limiteGeralDespesas != null) {
      final limite = status.limiteGeralDespesas!;
      stdout.writeln(
        '   - Limite geral    : ${formatarMoeda(status.totalDespesas)} / '
        '${formatarMoeda(limite)} '
        '(${_statusLimiteTexto(status.totalDespesas, limite)})',
      );
    }

    final gastosPorChave = <String, double>{
      for (final e in status.gastosPorCategoria.entries)
        e.key.toLowerCase(): e.value,
    };

    for (final entrada in status.limitesPorCategoria.entries) {
      final gastoCat = gastosPorChave[entrada.key.toLowerCase()] ?? 0.0;
      stdout.writeln(
        '   - ${entrada.key.padRight(16)}: ${formatarMoeda(gastoCat)} / '
        '${formatarMoeda(entrada.value)} '
        '(${_statusLimiteTexto(gastoCat, entrada.value)})',
      );
    }
  }

  stdout.writeln('------------------------------------------------------------');
  if (status.metaSaldoPositivo == null) {
    stdout.writeln(' Meta de saldo positivo    : Nenhuma meta definida.');
  } else {
    _imprimirBlocoMeta(status);
  }
  stdout.writeln('============================================================');
}

/// Exibe o histórico de auditoria das ações realizadas pelo usuário.
void exibirAuditoria(List<RegistroAuditoria> registros) {
  stdout.writeln('');
  stdout.writeln('==================== AUDITORIA DO USUARIO ==================');

  if (registros.isEmpty) {
    stdout.writeln('Nenhuma acao registrada pelo usuario ate o momento.');
    stdout.writeln('============================================================');
    return;
  }

  final contagens = <AcaoAuditoria, int>{};
  for (final registro in registros) {
    stdout.writeln(formatarLinhaAuditoria(registro));
    contagens[registro.acao] = (contagens[registro.acao] ?? 0) + 1;
  }

  final resumoContagens = AcaoAuditoria.values
      .where((acao) => (contagens[acao] ?? 0) > 0)
      .map((acao) => '${acao.label}: ${contagens[acao]}')
      .join(' | ');

  stdout.writeln('------------------------------------------------------------');
  stdout.writeln('Total: ${registros.length} atividade(s)');
  if (resumoContagens.isNotEmpty) {
    stdout.writeln(resumoContagens);
  }
  stdout.writeln('============================================================');
}

/// Aguarda o usuário pressionar Enter antes de retornar ao menu.
void pausar() {
  stdout.write('\nPressione ENTER para continuar...');
  stdin.readLineSync();
}
