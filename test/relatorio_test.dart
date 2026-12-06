import 'package:flutter_test/flutter_test.dart';
import 'package:autogestao/models/abastecimento.dart';
import 'package:autogestao/models/manutencao.dart';
import 'package:autogestao/services/relatorio_service.dart';
import 'package:autogestao/widgets/grafico_despesas.dart';
import 'package:material_ui/material_ui.dart';

Abastecimento abastecimento(String id, String veiculo, DateTime data, int km) =>
    Abastecimento(
      id: id,
      veiculoId: veiculo,
      data: data,
      quilometragem: km,
      combustivel: 'Gasolina',
      posto: '',
      litros: 40,
      precoLitro: 6,
      tanqueCompleto: true,
      observacoes: '',
    );

void main() {
  final registros = [
    abastecimento('1', 'a', DateTime(2026, 11, 30), 1000),
    abastecimento('2', 'a', DateTime(2026, 12, 6), 1400),
    abastecimento('3', 'b', DateTime(2026, 12, 6), 3000),
  ];
  final manutencoes = [
    Manutencao(
      id: 'm',
      veiculoId: 'a',
      tipo: 'Troca de óleo',
      oficina: '',
      observacoes: '',
      data: DateTime(2026, 12, 6),
      quilometragem: 1400,
      valor: 250,
    ),
  ];

  test('Agrupa despesas por mês, inclusive meses vazios e virada de ano', () {
    final r = RelatorioService.calcular(
      abastecimentos: registros,
      manutencoes: manutencoes,
      referencia: DateTime(2027, 1, 1),
      quantidadeMeses: 3,
    );
    expect(r.meses.map((m) => m.mes.month), [11, 12, 1]);
    expect(r.meses.map((m) => m.total), [240, 730, 0]);
    expect(r.total, 970);
    expect(r.litros, 120);
  });

  test('Filtra veículo e preserva tanque cheio anterior ao período', () {
    final r = RelatorioService.calcular(
      abastecimentos: registros,
      manutencoes: manutencoes,
      referencia: DateTime(2026, 12, 6),
      quantidadeMeses: 1,
      veiculoId: 'a',
    );
    expect(r.total, 490);
    expect(r.quantidadeAbastecimentos, 1);
    expect(r.quantidadeManutencoes, 1);
    expect(r.consumo.kmPorLitro, 10);
    expect(r.consumo.custoPorKm, closeTo(0.6, 0.0001));
  });

  test('Período vazio não gera consumo inválido', () {
    final r = RelatorioService.calcular(
      abastecimentos: [],
      manutencoes: [],
      referencia: DateTime(2026, 12, 6),
      quantidadeMeses: 6,
    );
    expect(r.meses.length, 6);
    expect(r.total, 0);
    expect(r.consumo.kmPorLitro, isNull);
  });

  testWidgets('Gráfico revela e oculta detalhes ao tocar no mês', (
    tester,
  ) async {
    final r = RelatorioService.calcular(
      abastecimentos: registros,
      manutencoes: manutencoes,
      referencia: DateTime(2026, 12, 6),
      quantidadeMeses: 1,
      veiculoId: 'a',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: GraficoDespesas(meses: r.meses)),
      ),
    );
    final detalhe = find.text('Combustível: R\$ 240,00');
    expect(detalhe, findsNothing);
    await tester.tap(find.byKey(const ValueKey('grafico-2026-12')));
    await tester.pumpAndSettle();
    expect(detalhe, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('grafico-2026-12')));
    await tester.pumpAndSettle();
    expect(detalhe, findsNothing);
  });
}
