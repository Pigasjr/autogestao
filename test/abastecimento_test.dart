import 'package:autogestao/models/abastecimento.dart';
import 'package:autogestao/services/consumo_service.dart';
import 'package:flutter_test/flutter_test.dart';

Abastecimento registro(
  String id,
  int dia,
  int km,
  double litros,
  bool completo, {
  String veiculo = '1',
}) => Abastecimento(
  id: id,
  veiculoId: veiculo,
  data: DateTime(2026, 1, dia),
  quilometragem: km,
  combustivel: 'Gasolina',
  posto: '',
  litros: litros,
  precoLitro: 6,
  tanqueCompleto: completo,
  observacoes: '',
);

void main() {
  test('Serializa o abastecimento e calcula o valor total', () {
    final a = registro('1', 1, 1000, 40, true);
    expect(Abastecimento.fromJson(a.toJson()).toJson(), a.toJson());
    expect(a.valorTotal, 240);
  });

  test('Inclui os parciais e exclui o primeiro tanque cheio do consumo', () {
    final a = registro('1', 1, 1000, 40, true);
    final b = registro('2', 2, 1200, 10, false);
    final c = registro('3', 3, 1400, 30, true);
    final d = registro('4', 4, 1450, 5, false);
    final resumo = ConsumoService.calcular([d, c, a, b]);
    expect(resumo.kmPorLitro, 10);
    expect(resumo.custoPorKm, closeTo(0.6, 0.0001));
  });

  test(
    'Não mistura intervalos de veículos diferentes nem estima sem referência',
    () {
      final a = registro('1', 1, 1000, 40, true);
      final b = registro('2', 2, 1400, 40, true, veiculo: '2');
      expect(ConsumoService.calcular([a, b]).kmPorLitro, isNull);
    },
  );

  test('Filtro por período considera o fechamento do intervalo', () {
    final a = registro('1', 1, 1000, 40, true);
    final b = registro('2', 2, 1400, 40, true);
    expect(
      ConsumoService.calcular([
        a,
        b,
      ], incluirFechamento: (a) => a.data.day == 2).kmPorLitro,
      10,
    );
    expect(
      ConsumoService.calcular([
        a,
        b,
      ], incluirFechamento: (a) => a.data.day == 1).kmPorLitro,
      isNull,
    );
  });
}
