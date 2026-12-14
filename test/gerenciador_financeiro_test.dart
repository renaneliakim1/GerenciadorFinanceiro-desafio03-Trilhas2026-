import 'dart:convert';

import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';
import 'package:test/test.dart';

List<Movimentacao> _criarMovimentacoesTeste() {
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

void main() {
  group('Parte 1 - Estrutura e formatacao', () {
    test('Movimentacao deve expor atributos e sinal correto', () {
      const receita = Movimentacao(
        id: 1,
        descricao: 'Salario',
        valor: 2500.0,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salario',
      );
      const despesa = Movimentacao(
        id: 2,
        descricao: 'Aluguel',
        valor: 1200.5,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Moradia',
      );

      expect(receita.sinal, '+');
      expect(despesa.sinal, '-');
      expect(receita.tipo.label, 'Receita');
      expect(despesa.tipo.label, 'Despesa');
    });

    test('formatarMoeda deve exibir valores em reais com duas casas decimais', () {
      expect(formatarMoeda(0), r'R$ 0,00');
      expect(formatarMoeda(1234.5), r'R$ 1.234,50');
      expect(formatarMoeda(-92.0), r'-R$ 92,00');
    });

    test('categorias sugeridas devem conter opcoes de receita e despesa', () {
      expect(categoriasReceita, isNotEmpty);
      expect(categoriasDespesa, isNotEmpty);
    });
  });

  group('Parte 2 - FinanceiroService', () {
    test('deve cadastrar receitas e despesas com ID sequencial', () {
      final service = FinanceiroService();
      final r = service.cadastrar(
        descricao: 'Salario',
        valor: 3000,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salario',
      );
      final d = service.cadastrar(
        descricao: 'Mercado',
        valor: 250.75,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentacao',
      );

      expect(r.id, 1);
      expect(d.id, 2);
      expect(service.listarTodas().length, 2);
    });

    test('deve rejeitar descricoes/categorias vazias e valores invalidos', () {
      final service = FinanceiroService();

      expect(
        () => service.cadastrar(
          descricao: '   ',
          valor: 100,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Lazer',
        ),
        throwsArgumentError,
      );

      expect(
        () => service.cadastrar(
          descricao: 'Lanche',
          valor: 50,
          tipo: TipoMovimentacao.despesa,
          categoria: '',
        ),
        throwsArgumentError,
      );

      for (final invalido in [0.0, -10.0, double.infinity, double.nan]) {
        expect(
          () => service.cadastrar(
            descricao: 'Teste',
            valor: invalido,
            tipo: TipoMovimentacao.despesa,
            categoria: 'Outros',
          ),
          throwsArgumentError,
        );
      }
    });

    test('deve filtrar por tipo e categoria sem diferenciar maiusculas', () {
      final service = FinanceiroService(iniciais: _criarMovimentacoesTeste());

      final receitas = service.filtrarPorTipo(TipoMovimentacao.receita);
      final despesas = service.filtrarPorTipo(TipoMovimentacao.despesa);
      final alimentacao = service.filtrarPorCategoria('alimentação');

      expect(receitas.length, 2);
      expect(despesas.length, 4);
      expect(alimentacao.length, 1);
      expect(alimentacao.first.descricao, 'Supermercado da semana');
    });

    test('deve remover por ID e atualizar resumo e saldo negativo', () async {
      final service = FinanceiroService();
      final r = service.cadastrar(
        descricao: 'Bico',
        valor: 200,
        tipo: TipoMovimentacao.receita,
        categoria: 'Freelance',
      );
      service.cadastrar(
        descricao: 'Aluguel',
        valor: 500,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Moradia',
      );
      service.cadastrar(
        descricao: 'Condominio',
        valor: 150,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Moradia',
      );

      var resumo = await service.gerarResumoAssincrono(
        atraso: const Duration(milliseconds: 10),
      );
      expect(resumo.totalReceitas, 200);
      expect(resumo.totalDespesas, 650);
      expect(resumo.saldo, -450);
      expect(resumo.gastosPorCategoria['Moradia'], 650);

      expect(service.removerPorId(999), isNull);
      expect(service.removerPorId(r.id), isNotNull);

      resumo = service.calcularResumo();
      expect(resumo.totalReceitas, 0);
      expect(resumo.saldo, -650);
    });

    test('deve registrar criacao, edicao e exclusao na auditoria', () {
      final service = FinanceiroService();
      final criada = service.cadastrar(
        descricao: 'Cafe',
        valor: 15,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentacao',
      );
      final editada = service.editar(
        id: criada.id,
        descricao: 'Cafe especial',
        valor: 22.5,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Lazer',
      );
      final removida = service.removerPorId(criada.id);

      expect(editada, isNotNull);
      expect(removida, isNotNull);

      final auditoria = service.listarAuditoria();
      expect(auditoria.length, 3);
      expect(auditoria[0].acao, AcaoAuditoria.criou);
      expect(auditoria[1].acao, AcaoAuditoria.editou);
      expect(auditoria[2].acao, AcaoAuditoria.deletou);
      expect(auditoria[1].detalhes, contains('Cafe'));
      expect(auditoria[1].detalhes, contains('Cafe especial'));
    });

    test('deve agrupar movimentacoes por categoria sem diferenciar maiusculas', () {
      final service = FinanceiroService();
      service.cadastrar(
        descricao: 'Almoco',
        valor: 35,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentacao',
      );
      service.cadastrar(
        descricao: 'Jantar',
        valor: 65,
        tipo: TipoMovimentacao.despesa,
        categoria: 'alimentacao',
      );
      service.cadastrar(
        descricao: 'Freela',
        valor: 500,
        tipo: TipoMovimentacao.receita,
        categoria: 'Freelance',
      );

      final agrupado = service.agruparPorCategoria();
      expect(agrupado.length, 2);
      expect(agrupado['Alimentacao']?.length, 2);
      expect(agrupado['Freelance']?.length, 1);
    });

    test('deve notificar limites alcancados sem bloquear cadastro e calcular meta', () {
      final service = FinanceiroService();
      service.definirLimiteGeral(300);
      service.definirLimiteCategoria('Alimentacao', 150);
      service.definirMetaSaldo(200);

      service.cadastrar(
        descricao: 'Freela',
        valor: 270,
        tipo: TipoMovimentacao.receita,
        categoria: 'Freelance',
      );
      service.cadastrar(
        descricao: 'Mercado',
        valor: 150,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentacao',
      );

      // Limite da categoria atingido (150/150), mas cadastro continua liberado.
      var alertas = service.verificarAlertasLimites(
        categoriaFiltrada: 'alimentacao',
      );
      expect(alertas.length, 1);
      expect(alertas.first.ultrapassado, isFalse);

      // Novo gasto de R$ 200 ultrapassa limite geral (350 > 300) e categoria (350 > 150).
      service.cadastrar(
        descricao: 'Jantar',
        valor: 200,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentacao',
      );
      alertas = service.verificarAlertasLimites(
        categoriaFiltrada: 'Alimentacao',
      );
      expect(alertas.length, 2);
      expect(alertas.every((a) => a.ultrapassado), isTrue);

      // Exemplo de meta: saldo = 120, meta = 200 -> falta 80 (60%).
      final serviceMeta = FinanceiroService();
      serviceMeta.definirMetaSaldo(200);
      serviceMeta.cadastrar(
        descricao: 'Receita',
        valor: 200,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salario',
      );
      serviceMeta.cadastrar(
        descricao: 'Despesa',
        valor: 80,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Outros',
      );

      final status = serviceMeta.consultarPlanejamento();
      expect(status.saldoAtual, 120);
      expect(status.metaAtingida, isFalse);
      expect(status.quantoFaltaMeta, 80);
      expect(status.percentualMeta, 60);
    });

    test('deve rastrear configuracoes, visualizacoes e filtros na auditoria', () {
      final service = FinanceiroService();
      service.definirLimiteGeral(500);
      service.definirMetaSaldo(200);
      service.registrarAtividade(
        acao: AcaoAuditoria.visualizou,
        detalhes: 'Consultou todas as movimentacoes (0 registro(s))',
      );
      service.registrarAtividade(
        acao: AcaoAuditoria.filtrou,
        detalhes: 'Filtrou movimentacoes por tipo: Despesa',
      );
      service.removerLimiteGeral();
      service.removerMetaSaldo();

      final auditoria = service.listarAuditoria();
      expect(auditoria.length, 6);
      expect(auditoria[0].acao, AcaoAuditoria.configurou);
      expect(auditoria[1].acao, AcaoAuditoria.configurou);
      expect(auditoria[2].acao, AcaoAuditoria.visualizou);
      expect(auditoria[3].acao, AcaoAuditoria.filtrou);
      expect(auditoria[4].acao, AcaoAuditoria.deletou);
      expect(auditoria[5].acao, AcaoAuditoria.deletou);
    });

    test('deve gerar arquivo PDF valido em Dart puro com multiplas paginas', () {
      final service = FinanceiroService(iniciais: _criarMovimentacoesTeste());
      for (var i = 0; i < 65; i++) {
        service.cadastrar(
          descricao: 'Lancamento (teste $i) \\ especial',
          valor: 10.0 + i,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Alimentação',
        );
      }

      final bytes = gerarRelatorioPdfBytes(
        movimentacoes: service.listarTodas(),
        resumo: service.calcularResumo(),
        planejamento: service.consultarPlanejamento(),
        auditoria: service.listarAuditoria(),
      );

      final conteudo = latin1.decode(bytes);
      expect(conteudo.startsWith('%PDF-1.4'), isTrue);
      expect(conteudo, contains('xref'));
      expect(conteudo, contains('startxref'));
      expect(conteudo.trim().endsWith('%%EOF'), isTrue);
      expect(conteudo, contains('Pagina 1 de '));
      expect(conteudo, contains('Pagina 2 de '));
    });
  });
}
