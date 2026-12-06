import 'package:autogestao/services/pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:autogestao/models/veiculo.dart';
import 'package:autogestao/models/manutencao.dart';
import 'package:autogestao/models/abastecimento.dart';

void main() {
  test('Gera PDF válido mesmo sem registros', () async {
    final bytes = await PdfService.gerar(
      veiculos: [],
      abastecimentos: [],
      manutencoes: [],
      referencia: DateTime(2026, 12, 6),
      quantidadeMeses: 6,
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });

  test('Gera PDF com abastecimento e manutenção filtrados', () async {
    final data = DateTime(2026, 12, 6);
    final bytes = await PdfService.gerar(
      veiculos: const [
        Veiculo(
          id: '1',
          marca: 'Fiat',
          modelo: 'Strada',
          ano: 2010,
          placa: 'ABC1234',
          combustivel: 'Flex',
          quilometragem: 1000,
        ),
      ],
      abastecimentos: [
        Abastecimento(
          id: 'a',
          veiculoId: '1',
          data: data,
          quilometragem: 1000,
          combustivel: 'Gasolina',
          posto: '',
          litros: 40,
          precoLitro: 6,
          tanqueCompleto: true,
          observacoes: '',
        ),
      ],
      manutencoes: [
        Manutencao(
          id: 'm',
          veiculoId: '1',
          tipo: 'Troca de óleo',
          oficina: '',
          observacoes: '',
          data: data,
          quilometragem: 1000,
          valor: 250,
        ),
      ],
      referencia: data,
      quantidadeMeses: 3,
      veiculoId: '1',
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });
}
