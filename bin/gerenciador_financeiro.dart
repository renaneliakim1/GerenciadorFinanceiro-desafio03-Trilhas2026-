import 'dart:io';

import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';

Future<void> main() async {
  final service = FinanceiroService();

  await exibirBoasVindas();
  service.registrarAtividade(
    acao: AcaoAuditoria.sistema,
    detalhes: 'Iniciou a sessao no FinanDart',
  );

  var executando = true;
  while (executando) {
    exibirMenu();
    final opcao = lerLinha('Escolha uma opcao: ');
    if (opcao == null) {
      service.registrarAtividade(
        acao: AcaoAuditoria.sistema,
        detalhes: 'Sessao encerrada por fim de entrada',
      );
      stdout.writeln('\nEntrada encerrada. Saindo do FinanDart...');
      break;
    }

    switch (opcao) {
      case '1':
        _fluxoCadastrar(service);
        pausar();
      case '2':
        final todas = service.listarTodas();
        service.registrarAtividade(
          acao: AcaoAuditoria.visualizou,
          detalhes:
              'Consultou todas as movimentacoes (${todas.length} registro(s))',
        );
        exibirListaMovimentacoes(todas);
        pausar();
      case '3':
        _fluxoFiltrar(service);
        pausar();
      case '4':
        _fluxoRemover(service);
        pausar();
      case '5':
        await _fluxoResumo(service);
        pausar();
      case '6':
        service.registrarAtividade(
          acao: AcaoAuditoria.visualizou,
          detalhes: 'Consultou o historico de auditoria',
        );
        exibirAuditoria(service.listarAuditoria());
        pausar();
      case '7':
        _fluxoEditar(service);
        pausar();
      case '8':
        _fluxoLimitesEMetas(service);
        pausar();
      case '9':
        _fluxoExportarPdf(service);
        pausar();
      case '0':
        service.registrarAtividade(
          acao: AcaoAuditoria.sistema,
          detalhes: 'Encerrou a sessao no FinanDart',
        );
        stdout.writeln('\nObrigado por usar o FinanDart. Ate a proxima!');
        executando = false;
      default:
        service.registrarAtividade(
          acao: AcaoAuditoria.alerta,
          detalhes: 'Digitou opcao invalida no menu: "$opcao"',
        );
        stdout.writeln('\nOpcao invalida! Digite um numero de 0 a 9.');
    }
  }
}

TipoMovimentacao? _lerTipoMovimentacao() {
  while (true) {
    stdout.writeln('\nTipo de movimentacao:');
    stdout.writeln(' [1] Receita');
    stdout.writeln(' [2] Despesa');
    stdout.writeln(' [0] Voltar ao menu');

    final escolha = lerLinha('Escolha o tipo: ');
    if (escolha == null || escolha == '0') {
      return null;
    }
    if (escolha == '1') {
      return TipoMovimentacao.receita;
    }
    if (escolha == '2') {
      return TipoMovimentacao.despesa;
    }
    stdout.writeln('Opcao invalida. Digite 1, 2 ou 0.');
  }
}

String? _lerTextoObrigatorio(String prompt, String nomeCampo) {
  while (true) {
    final entrada = lerLinha(prompt);
    if (entrada == null) {
      return null;
    }
    if (entrada.isNotEmpty) {
      return entrada;
    }
    stdout.writeln('Erro: $nomeCampo nao pode ficar em branco.');
  }
}

double? _lerValorPositivo({String prompt = 'Valor em reais (ex: 150.50): '}) {
  while (true) {
    final entrada = lerLinha(prompt);
    if (entrada == null) {
      return null;
    }
    if (entrada.isEmpty) {
      stdout.writeln('Erro: informe um valor numerico positivo.');
      continue;
    }

    try {
      final normalizado = entrada.replaceAll(',', '.');
      final valor = double.parse(normalizado);
      if (!valor.isFinite || valor <= 0) {
        stdout.writeln(
          'Erro: o valor deve ser positivo e finito (maior que zero).',
        );
        continue;
      }
      return valor;
    } on FormatException {
      stdout.writeln('Erro: "$entrada" nao e um numero valido.');
    }
  }
}

String? _lerCategoria(TipoMovimentacao tipo) {
  final sugestoes = obterCategoriasPorTipo(tipo);
  stdout.writeln('\nCategorias sugeridas para ${tipo.label}:');
  for (var i = 0; i < sugestoes.length; i++) {
    stdout.writeln(' [${i + 1}] ${sugestoes[i]}');
  }

  while (true) {
    final entrada = lerLinha(
      'Escolha o numero da categoria ou digite uma personalizada: ',
    );
    if (entrada == null) {
      return null;
    }
    if (entrada.isEmpty) {
      stdout.writeln('Erro: a categoria nao pode ficar em branco.');
      continue;
    }

    final indice = int.tryParse(entrada);
    if (indice != null) {
      if (indice >= 1 && indice <= sugestoes.length) {
        return sugestoes[indice - 1];
      }
      stdout.writeln(
        'Numero fora da lista. Escolha entre 1 e ${sugestoes.length} '
        'ou digite o nome da categoria.',
      );
      continue;
    }

    return entrada;
  }
}

void _exibirERegistrarAlertas(
  FinanceiroService service,
  List<AlertaLimite> alertas,
) {
  if (alertas.isEmpty) {
    return;
  }
  exibirAlertasLimites(alertas);
  for (final alerta in alertas) {
    final situacao = alerta.ultrapassado ? 'ultrapassado' : 'alcancado';
    service.registrarAtividade(
      acao: AcaoAuditoria.alerta,
      detalhes:
          '${alerta.titulo} $situacao '
          '(${formatarMoeda(alerta.gastoAtual)} / ${formatarMoeda(alerta.limite)})',
    );
  }
}

void _fluxoCadastrar(FinanceiroService service) {
  stdout.writeln('\n------------------ NOVA MOVIMENTACAO ---------------------');
  final tipo = _lerTipoMovimentacao();
  if (tipo == null) {
    service.registrarAtividade(
      acao: AcaoAuditoria.sistema,
      detalhes: 'Cancelou o cadastro de movimentacao',
    );
    stdout.writeln('Cadastro cancelado.');
    return;
  }

  final descricao = _lerTextoObrigatorio('Descricao: ', 'a descricao');
  if (descricao == null) {
    return;
  }

  final valor = _lerValorPositivo();
  if (valor == null) {
    return;
  }

  final categoria = _lerCategoria(tipo);
  if (categoria == null) {
    return;
  }

  try {
    final criada = service.cadastrar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );
    stdout.writeln('\nMovimentacao cadastrada com sucesso!');
    stdout.writeln(formatarLinhaMovimentacao(criada));

    if (criada.tipo == TipoMovimentacao.despesa) {
      _exibirERegistrarAlertas(
        service,
        service.verificarAlertasLimites(categoriaFiltrada: criada.categoria),
      );
    }
  } on ArgumentError catch (e) {
    stdout.writeln('\nNao foi possivel cadastrar: ${e.message}');
  }
}

void _fluxoFiltrar(FinanceiroService service) {
  while (true) {
    stdout.writeln('\n------------------ FILTRAR MOVIMENTACOES -----------------');
    stdout.writeln(' [1] Filtrar por tipo (Receita ou Despesa)');
    stdout.writeln(' [2] Filtrar por categoria');
    stdout.writeln(' [0] Voltar ao menu');

    final opcao = lerLinha('Escolha o filtro: ');
    if (opcao == null || opcao == '0') {
      service.registrarAtividade(
        acao: AcaoAuditoria.sistema,
        detalhes: 'Saiu do menu de filtros sem consultar',
      );
      return;
    }

    if (opcao == '1') {
      final tipo = _lerTipoMovimentacao();
      if (tipo == null) {
        service.registrarAtividade(
          acao: AcaoAuditoria.sistema,
          detalhes: 'Cancelou o filtro por tipo',
        );
        return;
      }
      final filtradas = service.filtrarPorTipo(tipo);
      service.registrarAtividade(
        acao: AcaoAuditoria.filtrou,
        detalhes:
            'Filtrou movimentacoes por tipo: ${tipo.label} '
            '(${filtradas.length} resultado(s))',
      );
      exibirListaMovimentacoes(
        filtradas,
        titulo: 'FILTRO: ${tipo.label.toUpperCase()}S',
      );
      return;
    }

    if (opcao == '2') {
      final emUso = service.listarCategoriasEmUso();
      if (emUso.isNotEmpty) {
        stdout.writeln('\nCategorias registradas: ${emUso.join(', ')}');
      }
      final categoria = _lerTextoObrigatorio(
        'Digite a categoria para filtrar: ',
        'a categoria',
      );
      if (categoria == null) {
        return;
      }

      try {
        final filtradas = service.filtrarPorCategoria(categoria);
        service.registrarAtividade(
          acao: AcaoAuditoria.filtrou,
          detalhes:
              'Filtrou movimentacoes por categoria "$categoria" '
              '(${filtradas.length} resultado(s))',
        );
        exibirListaMovimentacoes(
          filtradas,
          titulo: 'FILTRO: CATEGORIA "$categoria"',
        );
      } on ArgumentError catch (e) {
        stdout.writeln('\nErro ao filtrar: ${e.message}');
      }
      return;
    }

    service.registrarAtividade(
      acao: AcaoAuditoria.alerta,
      detalhes: 'Digitou opcao invalida no submenu de filtro: "$opcao"',
    );
    stdout.writeln('Opcao invalida. Digite 1, 2 ou 0.');
  }
}

void _fluxoRemover(FinanceiroService service) {
  final atuais = service.listarTodas();
  if (atuais.isEmpty) {
    service.registrarAtividade(
      acao: AcaoAuditoria.visualizou,
      detalhes: 'Abriu remocao sem movimentacoes cadastradas',
    );
    stdout.writeln('\nNao ha movimentacoes cadastradas para remover.');
    return;
  }

  exibirListaMovimentacoes(atuais, titulo: 'REMOVER MOVIMENTACAO');
  final entrada = lerLinha(
    'Digite o ID da movimentacao para remover (ou 0 para cancelar): ',
  );
  if (entrada == null || entrada == '0') {
    service.registrarAtividade(
      acao: AcaoAuditoria.sistema,
      detalhes: 'Cancelou a remocao de movimentacao',
    );
    stdout.writeln('Remocao cancelada.');
    return;
  }

  try {
    final id = int.parse(entrada);
    if (id <= 0) {
      service.registrarAtividade(
        acao: AcaoAuditoria.alerta,
        detalhes: 'Informou ID nao positivo na remocao: "$entrada"',
      );
      stdout.writeln('\nErro: informe um ID numerico positivo.');
      return;
    }

    final removida = service.removerPorId(id);
    if (removida == null) {
      service.registrarAtividade(
        acao: AcaoAuditoria.alerta,
        detalhes: 'Tentou remover movimentacao inexistente (#$id)',
      );
      stdout.writeln('\nNenhuma movimentacao encontrada com o ID #$id.');
      return;
    }

    final resumoAtualizado = service.calcularResumo();
    stdout.writeln('\nMovimentacao removida com sucesso:');
    stdout.writeln(formatarLinhaMovimentacao(removida));
    stdout.writeln(
      'Saldo atualizado: ${formatarMoeda(resumoAtualizado.saldo)}',
    );
  } on FormatException {
    service.registrarAtividade(
      acao: AcaoAuditoria.alerta,
      detalhes: 'Informou ID invalido na remocao: "$entrada"',
    );
    stdout.writeln('\nErro: "$entrada" nao e um identificador numerico valido.');
  }
}

Future<void> _fluxoResumo(FinanceiroService service) async {
  stdout.writeln('\nCalculando resumo financeiro, aguarde...');
  final resumo = await service.gerarResumoAssincrono();
  service.registrarAtividade(
    acao: AcaoAuditoria.visualizou,
    detalhes:
        'Consultou resumo financeiro '
        '(Receitas: ${formatarMoeda(resumo.totalReceitas)} | '
        'Despesas: ${formatarMoeda(resumo.totalDespesas)} | '
        'Saldo: ${formatarMoeda(resumo.saldo)})',
  );
  exibirResumoFinanceiro(
    resumo,
    planejamento: service.consultarPlanejamento(),
  );
}

void _fluxoEditar(FinanceiroService service) {
  final atuais = service.listarTodas();
  if (atuais.isEmpty) {
    service.registrarAtividade(
      acao: AcaoAuditoria.visualizou,
      detalhes: 'Abriu edicao sem movimentacoes cadastradas',
    );
    stdout.writeln('\nNao ha movimentacoes cadastradas para editar.');
    return;
  }

  exibirListaMovimentacoes(atuais, titulo: 'EDITAR MOVIMENTACAO');
  final entradaId = lerLinha(
    'Digite o ID da movimentacao para editar (ou 0 para cancelar): ',
  );
  if (entradaId == null || entradaId == '0') {
    service.registrarAtividade(
      acao: AcaoAuditoria.sistema,
      detalhes: 'Cancelou a edicao de movimentacao',
    );
    stdout.writeln('Edicao cancelada.');
    return;
  }

  final int id;
  try {
    id = int.parse(entradaId);
    if (id <= 0) {
      service.registrarAtividade(
        acao: AcaoAuditoria.alerta,
        detalhes: 'Informou ID nao positivo na edicao: "$entradaId"',
      );
      stdout.writeln('\nErro: informe um ID numerico positivo.');
      return;
    }
  } on FormatException {
    service.registrarAtividade(
      acao: AcaoAuditoria.alerta,
      detalhes: 'Informou ID invalido na edicao: "$entradaId"',
    );
    stdout.writeln(
      '\nErro: "$entradaId" nao e um identificador numerico valido.',
    );
    return;
  }

  final atual = service.buscarPorId(id);
  if (atual == null) {
    service.registrarAtividade(
      acao: AcaoAuditoria.alerta,
      detalhes: 'Tentou editar movimentacao inexistente (#$id)',
    );
    stdout.writeln('\nNenhuma movimentacao encontrada com o ID #$id.');
    return;
  }

  stdout.writeln('\nEditando: ${formatarLinhaMovimentacao(atual)}');
  stdout.writeln('Pressione ENTER em um campo para manter o valor atual.');

  final novoTipo = _lerTipoOpcional(atual.tipo);
  if (novoTipo == null) {
    return;
  }

  final novaDescricao = lerLinha('Nova descricao [${atual.descricao}]: ');
  if (novaDescricao == null) {
    return;
  }
  final descricaoFinal =
      novaDescricao.isEmpty ? atual.descricao : novaDescricao;

  final novoValor = _lerValorOpcional(atual.valor);
  if (novoValor == null) {
    return;
  }

  final novaCategoria = _lerCategoriaOpcional(novoTipo, atual.categoria);
  if (novaCategoria == null) {
    return;
  }

  try {
    final atualizada = service.editar(
      id: id,
      descricao: descricaoFinal,
      valor: novoValor,
      tipo: novoTipo,
      categoria: novaCategoria,
    );
    if (atualizada != null) {
      stdout.writeln('\nMovimentacao atualizada com sucesso!');
      stdout.writeln(formatarLinhaMovimentacao(atualizada));

      if (atualizada.tipo == TipoMovimentacao.despesa) {
        _exibirERegistrarAlertas(
          service,
          service.verificarAlertasLimites(
            categoriaFiltrada: atualizada.categoria,
          ),
        );
      }
    }
  } on ArgumentError catch (e) {
    stdout.writeln('\nNao foi possivel editar: ${e.message}');
  }
}

TipoMovimentacao? _lerTipoOpcional(TipoMovimentacao atual) {
  while (true) {
    final entrada = lerLinha(
      'Novo tipo ([1] Receita, [2] Despesa, ENTER para ${atual.label}): ',
    );
    if (entrada == null) {
      return null;
    }
    if (entrada.isEmpty) {
      return atual;
    }
    if (entrada == '1') {
      return TipoMovimentacao.receita;
    }
    if (entrada == '2') {
      return TipoMovimentacao.despesa;
    }
    stdout.writeln('Opcao invalida. Digite 1, 2 ou pressione ENTER.');
  }
}

double? _lerValorOpcional(double atual) {
  while (true) {
    final entrada = lerLinha(
      'Novo valor em reais (ENTER para ${formatarMoeda(atual)}): ',
    );
    if (entrada == null) {
      return null;
    }
    if (entrada.isEmpty) {
      return atual;
    }
    try {
      final valor = double.parse(entrada.replaceAll(',', '.'));
      if (!valor.isFinite || valor <= 0) {
        stdout.writeln(
          'Erro: o valor deve ser positivo e finito (maior que zero).',
        );
        continue;
      }
      return valor;
    } on FormatException {
      stdout.writeln('Erro: "$entrada" nao e um numero valido.');
    }
  }
}

String? _lerCategoriaOpcional(TipoMovimentacao tipo, String atual) {
  final sugestoes = obterCategoriasPorTipo(tipo);
  stdout.writeln('\nCategorias sugeridas para ${tipo.label}:');
  for (var i = 0; i < sugestoes.length; i++) {
    stdout.writeln(' [${i + 1}] ${sugestoes[i]}');
  }

  while (true) {
    final entrada = lerLinha(
      'Numero ou nome da categoria (ENTER para "$atual"): ',
    );
    if (entrada == null) {
      return null;
    }
    if (entrada.isEmpty) {
      return atual;
    }
    final indice = int.tryParse(entrada);
    if (indice != null) {
      if (indice >= 1 && indice <= sugestoes.length) {
        return sugestoes[indice - 1];
      }
      stdout.writeln(
        'Numero fora da lista. Escolha entre 1 e ${sugestoes.length}, '
        'digite o nome ou pressione ENTER.',
      );
      continue;
    }
    return entrada;
  }
}

void _fluxoLimitesEMetas(FinanceiroService service) {
  while (true) {
    stdout.writeln('\n-------------------- LIMITES E METAS -----------------------');
    stdout.writeln(' [1] Definir limite geral de gastos');
    stdout.writeln(' [2] Definir limite de gastos por categoria');
    stdout.writeln(' [3] Definir meta de saldo positivo');
    stdout.writeln(' [4] Consultar progresso de limites e metas');
    stdout.writeln(' [5] Remover limite ou meta');
    stdout.writeln(' [0] Voltar ao menu');

    final opcao = lerLinha('Escolha uma opcao: ');
    if (opcao == null || opcao == '0') {
      service.registrarAtividade(
        acao: AcaoAuditoria.sistema,
        detalhes: 'Saiu do menu de limites e metas',
      );
      return;
    }

    switch (opcao) {
      case '1':
        final valor = _lerValorPositivo(
          prompt: 'Limite geral de gastos em reais (ex: 1000.00): ',
        );
        if (valor == null) {
          return;
        }
        try {
          service.definirLimiteGeral(valor);
          stdout.writeln(
            '\nLimite geral de gastos definido para ${formatarMoeda(valor)}.',
          );
          _exibirERegistrarAlertas(service, service.verificarAlertasLimites());
        } on ArgumentError catch (e) {
          stdout.writeln('\nErro: ${e.message}');
        }
        return;

      case '2':
        final categoria = _lerCategoria(TipoMovimentacao.despesa);
        if (categoria == null) {
          return;
        }
        final valor = _lerValorPositivo(
          prompt: 'Limite para "$categoria" em reais (ex: 300.00): ',
        );
        if (valor == null) {
          return;
        }
        try {
          service.definirLimiteCategoria(categoria, valor);
          stdout.writeln(
            '\nLimite para "$categoria" definido em ${formatarMoeda(valor)}.',
          );
          _exibirERegistrarAlertas(
            service,
            service.verificarAlertasLimites(categoriaFiltrada: categoria),
          );
        } on ArgumentError catch (e) {
          stdout.writeln('\nErro: ${e.message}');
        }
        return;

      case '3':
        final meta = _lerValorPositivo(
          prompt: 'Meta de saldo positivo em reais (ex: 200.00): ',
        );
        if (meta == null) {
          return;
        }
        try {
          service.definirMetaSaldo(meta);
          stdout.writeln(
            '\nMeta de saldo positivo definida para ${formatarMoeda(meta)}.',
          );
          exibirPlanejamento(service.consultarPlanejamento());
        } on ArgumentError catch (e) {
          stdout.writeln('\nErro: ${e.message}');
        }
        return;

      case '4':
        service.registrarAtividade(
          acao: AcaoAuditoria.visualizou,
          detalhes: 'Consultou progresso de limites e metas',
        );
        exibirPlanejamento(service.consultarPlanejamento());
        return;

      case '5':
        _fluxoRemoverPlanejamento(service);
        return;

      default:
        service.registrarAtividade(
          acao: AcaoAuditoria.alerta,
          detalhes: 'Digitou opcao invalida em limites e metas: "$opcao"',
        );
        stdout.writeln('Opcao invalida. Digite de 0 a 5.');
    }
  }
}

void _fluxoRemoverPlanejamento(FinanceiroService service) {
  stdout.writeln('\nRemover:');
  stdout.writeln(' [1] Remover limite geral de gastos');
  stdout.writeln(' [2] Remover limite de uma categoria');
  stdout.writeln(' [3] Remover meta de saldo positivo');
  stdout.writeln(' [0] Cancelar');

  final opcao = lerLinha('Escolha uma opcao: ');
  if (opcao == null || opcao == '0') {
    service.registrarAtividade(
      acao: AcaoAuditoria.sistema,
      detalhes: 'Cancelou remocao de limite/meta',
    );
    return;
  }

  switch (opcao) {
    case '1':
      final removido = service.removerLimiteGeral();
      stdout.writeln(
        removido
            ? '\nLimite geral de gastos removido.'
            : '\nNenhum limite geral estava definido.',
      );
    case '2':
      final status = service.consultarPlanejamento();
      if (status.limitesPorCategoria.isEmpty) {
        stdout.writeln('\nNenhum limite por categoria esta definido.');
        return;
      }
      stdout.writeln(
        'Categorias com limite: ${status.limitesPorCategoria.keys.join(', ')}',
      );
      final categoria = _lerTextoObrigatorio(
        'Digite a categoria para remover o limite: ',
        'a categoria',
      );
      if (categoria == null) {
        return;
      }
      final removido = service.removerLimiteCategoria(categoria);
      if (!removido) {
        service.registrarAtividade(
          acao: AcaoAuditoria.alerta,
          detalhes:
              'Tentou remover limite inexistente da categoria "$categoria"',
        );
      }
      stdout.writeln(
        removido
            ? '\nLimite da categoria "$categoria" removido.'
            : '\nNao havia limite definido para "$categoria".',
      );
    case '3':
      final removida = service.removerMetaSaldo();
      stdout.writeln(
        removida
            ? '\nMeta de saldo positivo removida.'
            : '\nNenhuma meta de saldo estava definida.',
      );
    default:
      service.registrarAtividade(
        acao: AcaoAuditoria.alerta,
        detalhes: 'Digitou opcao invalida ao remover limite/meta: "$opcao"',
      );
      stdout.writeln('\nOpcao invalida.');
  }
}

void _fluxoExportarPdf(FinanceiroService service) {
  stdout.writeln('\n------------------ EXPORTAR RELATORIO PDF ------------------');
  final agora = DateTime.now();
  final carimbo =
      '${agora.year}'
      '${agora.month.toString().padLeft(2, '0')}'
      '${agora.day.toString().padLeft(2, '0')}_'
      '${agora.hour.toString().padLeft(2, '0')}'
      '${agora.minute.toString().padLeft(2, '0')}'
      '${agora.second.toString().padLeft(2, '0')}';
  final nomePadrao = 'relatorio_finandart_$carimbo.pdf';

  final entrada = lerLinha(
    'Nome do arquivo PDF (ENTER para "$nomePadrao", ou 0 para cancelar): ',
  );
  if (entrada == null || entrada == '0') {
    service.registrarAtividade(
      acao: AcaoAuditoria.sistema,
      detalhes: 'Cancelou a exportacao do relatorio em PDF',
    );
    stdout.writeln('Exportacao cancelada.');
    return;
  }

  var nomeArquivo = entrada.isEmpty ? nomePadrao : entrada;
  if (!nomeArquivo.toLowerCase().endsWith('.pdf')) {
    nomeArquivo = '$nomeArquivo.pdf';
  }

  try {
    service.registrarAtividade(
      acao: AcaoAuditoria.sistema,
      detalhes: 'Exportou relatorio em PDF: $nomeArquivo',
    );

    final bytes = gerarRelatorioPdfBytes(
      movimentacoes: service.listarTodas(),
      resumo: service.calcularResumo(),
      planejamento: service.consultarPlanejamento(),
      auditoria: service.listarAuditoria(),
      geradoEm: agora,
    );

    final arquivo = File(nomeArquivo);
    if (!arquivo.parent.existsSync()) {
      arquivo.parent.createSync(recursive: true);
    }
    arquivo.writeAsBytesSync(bytes);

    stdout.writeln('\nRelatorio PDF gerado com sucesso!');
    stdout.writeln('Arquivo : ${arquivo.absolute.path}');
    stdout.writeln('Tamanho : ${bytes.length} bytes');
  } on FileSystemException catch (e) {
    service.registrarAtividade(
      acao: AcaoAuditoria.alerta,
      detalhes: 'Falha ao salvar PDF "$nomeArquivo": ${e.message}',
    );
    stdout.writeln('\nErro ao salvar arquivo PDF: ${e.message}');
  }
}
