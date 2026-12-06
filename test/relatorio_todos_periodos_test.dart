import 'package:flutter_test/flutter_test.dart';
import 'package:autogestao/models/abastecimento.dart';
import 'package:autogestao/models/manutencao.dart';
import 'package:autogestao/services/pdf_service.dart';
import 'package:autogestao/services/relatorio_service.dart';
import 'package:autogestao/widgets/formatacao.dart';

void main() {
  final referencia = DateTime(2026, 12, 6);
  final abastecimentos = [
    Abastecimento(
      id: 'a1',
      veiculoId: 'v1',
      data: referencia,
      quilometragem: 171000,
      combustivel: 'Gasolina',
      posto: '',
      litros: 45,
      precoLitro: 6.49,
      tanqueCompleto: true,
      observacoes: '',
    ),
    Abastecimento(
      id: 'a2',
      veiculoId: 'v1',
      data: referencia,
      quilometragem: 171400,
      combustivel: 'Gasolina',
      posto: '',
      litros: 45,
      precoLitro: 6.29,
      tanqueCompleto: true,
      observacoes: '',
    ),
  ];
  final manutencoes = [
    Manutencao(
      id: 'm1',
      veiculoId: 'v1',
      tipo: 'Revisão geral',
      oficina: '',
      observacoes: '',
      data: DateTime(2025, 1, 10),
      quilometragem: 160000,
      valor: 15000,
      proximaData: DateTime(2027, 1, 10),
    ),
  ];

  test('Todos os períodos inclui manutenção antiga e soma os gastos', () {
    final r = RelatorioService.calcular(
      abastecimentos: abastecimentos,
      manutencoes: manutencoes,
      referencia: referencia,
      quantidadeMeses: RelatorioService.todosPeriodos,
    );
    expect(r.manutencao, 15000);
    expect(r.combustivel, closeTo(575.10, 0.0001));
    expect(r.total, closeTo(15575.10, 0.0001));
    expect(r.quantidadeManutencoes, 1);
    expect(r.meses.map((m) => m.mes), [DateTime(2025, 1), DateTime(2026, 12)]);
    expect(r.meses.first.manutencao, 15000);
    expect(r.consumo.kmPorLitro, closeTo(400 / 45, 0.0001));
  });

  test('Filtro de 12 meses ainda exclui serviço fora do período', () {
    final r = RelatorioService.calcular(
      abastecimentos: abastecimentos,
      manutencoes: manutencoes,
      referencia: referencia,
      quantidadeMeses: 12,
    );
    expect(r.meses.length, 12);
    expect(r.manutencao, 0);
    expect(r.total, closeTo(575.10, 0.0001));
  });

  test('Todos os períodos respeita o filtro de veículo', () {
    final r = RelatorioService.calcular(
      abastecimentos: abastecimentos,
      manutencoes: manutencoes,
      referencia: referencia,
      quantidadeMeses: RelatorioService.todosPeriodos,
      veiculoId: 'v2',
    );
    expect(r.total, 0);
    expect(r.quantidadeManutencoes, 0);
    expect(r.meses.single.mes, DateTime(2026, 12));
  });

  test('Histórico vazio mantém mês atual e não gera consumo inválido', () {
    final r = RelatorioService.calcular(
      abastecimentos: [],
      manutencoes: [],
      referencia: referencia,
      quantidadeMeses: RelatorioService.todosPeriodos,
    );
    expect(r.meses.single.mes, DateTime(2026, 12));
    expect(r.total, 0);
    expect(r.consumo.kmPorLitro, isNull);
  });

  test('Moeda possui separador de milhares sem alterar campos decimais', () {
    expect(moedaBr(15575.10), 'R\$ 15.575,10');
    expect(moedaBr(15000), 'R\$ 15.000,00');
    expect(moedaBr(575.10), 'R\$ 575,10');
    expect(moedaBr(1000000), 'R\$ 1.000.000,00');
    expect(decimalBr(15000), '15000,00');
  });

  test('Exporta PDF com o histórico completo', () async {
    final bytes = await PdfService.gerar(
      veiculos: [],
      abastecimentos: abastecimentos,
      manutencoes: manutencoes,
      referencia: referencia,
      quantidadeMeses: RelatorioService.todosPeriodos,
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });
}
