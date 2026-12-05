import '../models/movimentacao.dart';
import '../models/planejamento_financeiro.dart';
import '../models/registro_auditoria.dart';
import '../models/resumo_financeiro.dart';
import '../utils/formatadores.dart';

/// Serviço responsável pelas regras de negócio e armazenamento em memória.
class FinanceiroService {
  final List<Movimentacao> _movimentacoes = [];
  final List<RegistroAuditoria> _auditoria = [];
  final Map<String, double> _limitesPorCategoria = {};
  final Map<String, String> _nomesLimitesCategoria = {};
  double? _limiteGeralDespesas;
  double? _metaSaldoPositivo;
  int _proximoId = 1;
  int _proximoIdAuditoria = 1;

  /// Cria o serviço opcionalmente carregando registros iniciais (ex.: fictícios).
  FinanceiroService({List<Movimentacao>? iniciais}) {
    if (iniciais != null) {
      for (final item in iniciais) {
        _movimentacoes.add(item);
        if (item.id >= _proximoId) {
          _proximoId = item.id + 1;
        }
      }
    }
  }

  /// Retorna uma visão somente leitura de todas as movimentações registradas.
  List<Movimentacao> listarTodas() => List.unmodifiable(_movimentacoes);

  /// Retorna as movimentações agrupadas por categoria em um [Map].
  Map<String, List<Movimentacao>> agruparPorCategoria([
    List<Movimentacao>? lista,
  ]) {
    return agruparMovimentacoesPorCategoria(lista ?? _movimentacoes);
  }

  /// Retorna o histórico cronológico das ações do usuário na sessão.
  List<RegistroAuditoria> listarAuditoria() => List.unmodifiable(_auditoria);

  /// Busca uma movimentação pelo seu [id], ou retorna `null` se não existir.
  Movimentacao? buscarPorId(int id) {
    for (final m in _movimentacoes) {
      if (m.id == id) {
        return m;
      }
    }
    return null;
  }

  void _validarDados({
    required String descricao,
    required double valor,
    required String categoria,
  }) {
    if (descricao.trim().isEmpty) {
      throw ArgumentError('A descricao nao pode ser vazia.');
    }
    if (categoria.trim().isEmpty) {
      throw ArgumentError('A categoria nao pode ser vazia.');
    }
    if (!valor.isFinite || valor <= 0) {
      throw ArgumentError('O valor deve ser numerico, positivo e finito.');
    }
  }

  /// Registra manualmente uma atividade do usuário (visualizações, filtros, etc.).
  void registrarAtividade({
    required AcaoAuditoria acao,
    required String detalhes,
    int? movimentacaoId,
  }) {
    _registrarAuditoria(
      acao: acao,
      movimentacaoId: movimentacaoId,
      detalhes: detalhes,
    );
  }

  void _registrarAuditoria({
    required AcaoAuditoria acao,
    int? movimentacaoId,
    required String detalhes,
  }) {
    _auditoria.add(
      RegistroAuditoria(
        id: _proximoIdAuditoria++,
        dataHora: DateTime.now(),
        acao: acao,
        movimentacaoId: movimentacaoId,
        detalhes: detalhes,
      ),
    );
  }

  String _descreverMovimentacao(Movimentacao m) {
    return '${m.tipo.label} | ${m.categoria} | '
        '${m.descricao} (${m.sinal} ${formatarMoeda(m.valor)})';
  }

  /// Cadastra uma nova movimentação após validar todos os campos obrigatórios.
  Movimentacao cadastrar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    _validarDados(descricao: descricao, valor: valor, categoria: categoria);

    final movimentacao = Movimentacao(
      id: _proximoId++,
      descricao: descricao.trim(),
      valor: valor,
      tipo: tipo,
      categoria: categoria.trim(),
    );
    _movimentacoes.add(movimentacao);

    _registrarAuditoria(
      acao: AcaoAuditoria.criou,
      movimentacaoId: movimentacao.id,
      detalhes: _descreverMovimentacao(movimentacao),
    );
    return movimentacao;
  }

  /// Edita uma movimentação existente pelo [id], registrando antes e depois na auditoria.
  Movimentacao? editar({
    required int id,
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    _validarDados(descricao: descricao, valor: valor, categoria: categoria);

    final indice = _movimentacoes.indexWhere((m) => m.id == id);
    if (indice == -1) {
      return null;
    }

    final anterior = _movimentacoes[indice];
    final atualizada = Movimentacao(
      id: id,
      descricao: descricao.trim(),
      valor: valor,
      tipo: tipo,
      categoria: categoria.trim(),
    );
    _movimentacoes[indice] = atualizada;

    _registrarAuditoria(
      acao: AcaoAuditoria.editou,
      movimentacaoId: id,
      detalhes:
          'Antes: ${_descreverMovimentacao(anterior)} -> '
          'Depois: ${_descreverMovimentacao(atualizada)}',
    );
    return atualizada;
  }

  /// Filtra movimentações pelo [tipo] (receita ou despesa).
  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) {
    return _movimentacoes.where((m) => m.tipo == tipo).toList();
  }

  /// Filtra movimentações pela [categoria] (comparação sem diferenciar maiúsculas).
  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final alvo = categoria.trim().toLowerCase();
    if (alvo.isEmpty) {
      throw ArgumentError('A categoria para filtro nao pode ser vazia.');
    }
    return _movimentacoes
        .where((m) => m.categoria.toLowerCase() == alvo)
        .toList();
  }

  /// Lista os nomes únicos das categorias já registradas no sistema.
  List<String> listarCategoriasEmUso() {
    final vistas = <String>{};
    final resultado = <String>[];
    for (final m in _movimentacoes) {
      final chave = m.categoria.toLowerCase();
      if (vistas.add(chave)) {
        resultado.add(m.categoria);
      }
    }
    return resultado;
  }

  /// Remove a movimentação com o [id] informado, retornando-a ou `null` se não existir.
  Movimentacao? removerPorId(int id) {
    final indice = _movimentacoes.indexWhere((m) => m.id == id);
    if (indice == -1) {
      return null;
    }
    final removida = _movimentacoes.removeAt(indice);

    _registrarAuditoria(
      acao: AcaoAuditoria.deletou,
      movimentacaoId: removida.id,
      detalhes: _descreverMovimentacao(removida),
    );
    return removida;
  }

  /// Calcula totais de receitas, despesas, saldo e gastos agrupados por categoria.
  ResumoFinanceiro calcularResumo() {
    var totalReceitas = 0.0;
    var totalDespesas = 0.0;
    final Map<String, double> gastosPorCategoria = {};

    for (final m in _movimentacoes) {
      if (m.tipo == TipoMovimentacao.receita) {
        totalReceitas += m.valor;
      } else {
        totalDespesas += m.valor;
        gastosPorCategoria[m.categoria] =
            (gastosPorCategoria[m.categoria] ?? 0) + m.valor;
      }
    }

    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      saldo: totalReceitas - totalDespesas,
      gastosPorCategoria: Map.unmodifiable(gastosPorCategoria),
      quantidadeMovimentacoes: _movimentacoes.length,
    );
  }

  /// Simula uma consulta assíncrona do resumo financeiro usando [Future.delayed].
  Future<ResumoFinanceiro> gerarResumoAssincrono({
    Duration atraso = const Duration(seconds: 2),
  }) async {
    await Future.delayed(atraso);
    return calcularResumo();
  }

  void _validarValorPlanejamento(double valor, String nomeCampo) {
    if (!valor.isFinite || valor <= 0) {
      throw ArgumentError(
        '$nomeCampo deve ser numerico, positivo e finito.',
      );
    }
  }

  /// Define ou atualiza o limite geral de gastos.
  void definirLimiteGeral(double valor) {
    _validarValorPlanejamento(valor, 'O limite de gastos');
    _limiteGeralDespesas = valor;
    _registrarAuditoria(
      acao: AcaoAuditoria.configurou,
      detalhes: 'Definiu limite geral de gastos: ${formatarMoeda(valor)}',
    );
  }

  /// Remove o limite geral de gastos, retornando `true` se havia um definido.
  bool removerLimiteGeral() {
    final anterior = _limiteGeralDespesas;
    _limiteGeralDespesas = null;
    if (anterior != null) {
      _registrarAuditoria(
        acao: AcaoAuditoria.deletou,
        detalhes:
            'Removeu limite geral de gastos (era ${formatarMoeda(anterior)})',
      );
      return true;
    }
    return false;
  }

  /// Define ou atualiza o limite de gastos para uma [categoria].
  void definirLimiteCategoria(String categoria, double valor) {
    final nomeLimpo = categoria.trim();
    if (nomeLimpo.isEmpty) {
      throw ArgumentError('A categoria do limite nao pode ser vazia.');
    }
    _validarValorPlanejamento(valor, 'O limite da categoria');
    final chave = nomeLimpo.toLowerCase();
    _nomesLimitesCategoria[chave] = nomeLimpo;
    _limitesPorCategoria[chave] = valor;
    _registrarAuditoria(
      acao: AcaoAuditoria.configurou,
      detalhes:
          'Definiu limite da categoria "$nomeLimpo": ${formatarMoeda(valor)}',
    );
  }

  /// Remove o limite de uma [categoria], retornando `true` se existia.
  bool removerLimiteCategoria(String categoria) {
    final chave = categoria.trim().toLowerCase();
    final nomeExibicao = _nomesLimitesCategoria.remove(chave) ?? categoria.trim();
    final valorRemovido = _limitesPorCategoria.remove(chave);
    if (valorRemovido != null) {
      _registrarAuditoria(
        acao: AcaoAuditoria.deletou,
        detalhes:
            'Removeu limite da categoria "$nomeExibicao" '
            '(era ${formatarMoeda(valorRemovido)})',
      );
      return true;
    }
    return false;
  }

  /// Define ou atualiza a meta de saldo positivo.
  void definirMetaSaldo(double valor) {
    _validarValorPlanejamento(valor, 'A meta de saldo');
    _metaSaldoPositivo = valor;
    _registrarAuditoria(
      acao: AcaoAuditoria.configurou,
      detalhes: 'Definiu meta de saldo positivo: ${formatarMoeda(valor)}',
    );
  }

  /// Remove a meta de saldo positivo, retornando `true` se havia uma definida.
  bool removerMetaSaldo() {
    final anterior = _metaSaldoPositivo;
    _metaSaldoPositivo = null;
    if (anterior != null) {
      _registrarAuditoria(
        acao: AcaoAuditoria.deletou,
        detalhes:
            'Removeu meta de saldo positivo (era ${formatarMoeda(anterior)})',
      );
      return true;
    }
    return false;
  }

  /// Consolida a situação atual dos limites e da meta de saldo.
  StatusPlanejamento consultarPlanejamento() {
    final resumo = calcularResumo();

    final limitesExibicao = <String, double>{};
    for (final entrada in _limitesPorCategoria.entries) {
      final nome = _nomesLimitesCategoria[entrada.key] ?? entrada.key;
      limitesExibicao[nome] = entrada.value;
    }

    return StatusPlanejamento(
      limiteGeralDespesas: _limiteGeralDespesas,
      totalDespesas: resumo.totalDespesas,
      limitesPorCategoria: Map.unmodifiable(limitesExibicao),
      gastosPorCategoria: resumo.gastosPorCategoria,
      metaSaldoPositivo: _metaSaldoPositivo,
      saldoAtual: resumo.saldo,
    );
  }

  /// Verifica limites alcançados/ultrapassados sem bloquear novos cadastros.
  List<AlertaLimite> verificarAlertasLimites({String? categoriaFiltrada}) {
    final resumo = calcularResumo();
    final alertas = <AlertaLimite>[];

    if (_limiteGeralDespesas != null &&
        resumo.totalDespesas >= _limiteGeralDespesas!) {
      alertas.add(
        AlertaLimite(
          titulo: 'Limite geral de gastos',
          gastoAtual: resumo.totalDespesas,
          limite: _limiteGeralDespesas!,
        ),
      );
    }

    final gastosPorChave = <String, double>{};
    for (final entrada in resumo.gastosPorCategoria.entries) {
      gastosPorChave[entrada.key.toLowerCase()] = entrada.value;
    }

    if (categoriaFiltrada != null) {
      final chave = categoriaFiltrada.trim().toLowerCase();
      final limiteCat = _limitesPorCategoria[chave];
      final gastoCat = gastosPorChave[chave] ?? 0.0;
      if (limiteCat != null && gastoCat >= limiteCat) {
        final nomeCat = _nomesLimitesCategoria[chave] ?? categoriaFiltrada.trim();
        alertas.add(
          AlertaLimite(
            titulo: 'Limite da categoria "$nomeCat"',
            gastoAtual: gastoCat,
            limite: limiteCat,
          ),
        );
      }
    } else {
      for (final entrada in _limitesPorCategoria.entries) {
        final gastoCat = gastosPorChave[entrada.key] ?? 0.0;
        if (gastoCat >= entrada.value) {
          final nomeCat = _nomesLimitesCategoria[entrada.key] ?? entrada.key;
          alertas.add(
            AlertaLimite(
              titulo: 'Limite da categoria "$nomeCat"',
              gastoAtual: gastoCat,
              limite: entrada.value,
            ),
          );
        }
      }
    }

    return alertas;
  }
}
