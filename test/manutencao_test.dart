import 'package:autogestao/models/manutencao.dart';
import 'package:autogestao/services/manutencao_service.dart';
import 'package:flutter_test/flutter_test.dart';

Manutencao exemplo({
  String id = '1',
  DateTime? data,
  DateTime? proximaData,
  int? proximoKm,
}) => Manutencao(
  id: id,
  veiculoId: 'v1',
  tipo: 'Troca de óleo',
  oficina: 'Teste',
  observacoes: '',
  data: data ?? DateTime(2026, 12, 1),
  quilometragem: 150000,
  valor: 250,
  proximaData: proximaData,
  proximoKm: proximoKm,
);

void main() {
  final hoje = DateTime(2026, 12, 6);
  test('Serializa manutenção e seus prazos opcionais', () {
    final m = exemplo(proximaData: DateTime(2027, 6, 1), proximoKm: 160000);
    expect(Manutencao.fromJson(m.toJson()).toJson(), m.toJson());
    expect(Manutencao.fromJson(exemplo().toJson()).proximaData, isNull);
  });
  test('Identifica revisão próxima e vencida por quilometragem', () {
    final m = exemplo(proximoKm: 160000);
    expect(
      ManutencaoService.situacao(m, [m], 159499, hoje),
      SituacaoRevisao.emDia,
    );
    expect(
      ManutencaoService.situacao(m, [m], 159500, hoje),
      SituacaoRevisao.proxima,
    );
    expect(
      ManutencaoService.situacao(m, [m], 160000, hoje),
      SituacaoRevisao.vencida,
    );
  });
  test('Identifica prazo por data e usa o primeiro limite atingido', () {
    final m = exemplo(proximaData: DateTime(2026, 12, 20), proximoKm: 160000);
    expect(
      ManutencaoService.situacao(m, [m], 150000, hoje),
      SituacaoRevisao.proxima,
    );
    expect(
      ManutencaoService.situacao(m, [m], 160000, hoje),
      SituacaoRevisao.vencida,
    );
    expect(
      ManutencaoService.situacao(m, [m], 150000, DateTime(2026, 12, 20)),
      SituacaoRevisao.vencida,
    );
  });
  test('Serviço mais recente substitui alerta do mesmo tipo', () {
    final m = exemplo(proximoKm: 150500);
    final novo = exemplo(id: '2', data: DateTime(2026, 12, 5));
    expect(
      ManutencaoService.situacao(m, [m, novo], 151000, hoje),
      SituacaoRevisao.substituida,
    );
    expect(
      ManutencaoService.situacao(novo, [m, novo], 151000, hoje),
      SituacaoRevisao.semPrazo,
    );
  });
}
