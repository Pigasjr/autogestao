import '../models/abastecimento.dart';
import '../models/manutencao.dart';
import 'consumo_service.dart';

class ResumoMensal {
  final DateTime mes;
  final double combustivel;
  final double manutencao;
  final int quantidadeAbastecimentos;
  final int quantidadeManutencoes;
  final double litros;

  const ResumoMensal({
    required this.mes,
    required this.combustivel,
    required this.manutencao,
    required this.quantidadeAbastecimentos,
    required this.quantidadeManutencoes,
    required this.litros,
  });

  double get total => combustivel + manutencao;
}

class ResumoRelatorio {
  final List<ResumoMensal> meses;
  final ConsumoResumo consumo;

  ResumoRelatorio(List<ResumoMensal> meses, this.consumo)
    : meses = List.unmodifiable(meses);

  double get combustivel => meses.fold<double>(0, (s, m) => s + m.combustivel);
  double get manutencao => meses.fold<double>(0, (s, m) => s + m.manutencao);
  double get total => combustivel + manutencao;
  double get litros => meses.fold<double>(0, (s, m) => s + m.litros);
  int get quantidadeAbastecimentos =>
      meses.fold<int>(0, (s, m) => s + m.quantidadeAbastecimentos);
  int get quantidadeManutencoes =>
      meses.fold<int>(0, (s, m) => s + m.quantidadeManutencoes);
}

class RelatorioService {
  static const int todosPeriodos = 0;

  // Nos filtros de meses, inclui o mês atual e os anteriores.
  // Em todos os períodos, inclui cada mês com registros e o mês atual,
  // evitando listas enormes de meses vazios em históricos antigos.
  // Os limites são exclusivos no fim para abranger todas as horas do último dia.
  static ResumoRelatorio calcular({
    required List<Abastecimento> abastecimentos,
    required List<Manutencao> manutencoes,
    required DateTime referencia,
    required int quantidadeMeses,
    String? veiculoId,
  }) {
    if (quantidadeMeses < 0) {
      throw ArgumentError.value(quantidadeMeses, 'quantidadeMeses');
    }
    final historico = abastecimentos
        .where((a) => veiculoId == null || a.veiculoId == veiculoId)
        .toList();
    final servicos = manutencoes
        .where((m) => veiculoId == null || m.veiculoId == veiculoId)
        .toList();
    final todos = quantidadeMeses == todosPeriodos;
    final atual = DateTime(referencia.year, referencia.month);
    final List<DateTime> mesesDoPeriodo;
    if (todos) {
      // Usa a data do serviço, não a data da próxima revisão.
      mesesDoPeriodo = <DateTime>{
        atual,
        for (final a in historico) DateTime(a.data.year, a.data.month),
        for (final m in servicos) DateTime(m.data.year, m.data.month),
      }.toList()..sort();
    } else {
      mesesDoPeriodo = List.generate(
        quantidadeMeses,
        (i) => DateTime(atual.year, atual.month - quantidadeMeses + 1 + i),
      );
    }
    final inicio = mesesDoPeriodo.first;
    final ultimo = mesesDoPeriodo.last;
    final fim = DateTime(ultimo.year, ultimo.month + 1);
    final meses = <ResumoMensal>[];
    for (final mes in mesesDoPeriodo) {
      final proximo = DateTime(mes.year, mes.month + 1);
      final a = historico
          .where((r) => !r.data.isBefore(mes) && r.data.isBefore(proximo))
          .toList();
      final m = servicos
          .where((r) => !r.data.isBefore(mes) && r.data.isBefore(proximo))
          .toList();
      meses.add(
        ResumoMensal(
          mes: mes,
          combustivel: a.fold<double>(0, (s, r) => s + r.valorTotal),
          manutencao: m.fold<double>(0, (s, r) => s + r.valor),
          quantidadeAbastecimentos: a.length,
          quantidadeManutencoes: m.length,
          litros: a.fold<double>(0, (s, r) => s + r.litros),
        ),
      );
    }
    // Preserva o histórico anterior ao filtro para medir o consumo de
    // intervalos de tanque cheio encerrados dentro do período selecionado.
    final consumo = ConsumoService.calcular(
      historico,
      incluirFechamento: (a) =>
          todos || (!a.data.isBefore(inicio) && a.data.isBefore(fim)),
    );
    return ResumoRelatorio(meses, consumo);
  }
}
