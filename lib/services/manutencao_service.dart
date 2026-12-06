import '../models/manutencao.dart';

enum SituacaoRevisao { semPrazo, emDia, proxima, vencida, substituida }

class ManutencaoService {
  // Somente o último serviço de cada tipo por veículo gera um alerta.
  static SituacaoRevisao situacao(
    Manutencao registro,
    List<Manutencao> historico,
    int kmAtual,
    DateTime hoje,
  ) {
    if (historico.any(
      (m) =>
          m.veiculoId == registro.veiculoId &&
          m.tipo == registro.tipo &&
          Manutencao.comparar(m, registro) > 0,
    )) {
      return SituacaoRevisao.substituida;
    }
    final data = registro.proximaData;
    final km = registro.proximoKm;
    if (data == null && km == null) return SituacaoRevisao.semPrazo;
    final dia = DateTime(hoje.year, hoje.month, hoje.day);
    final limite = DateTime(dia.year, dia.month, dia.day + 30);
    if ((data != null && !data.isAfter(dia)) || (km != null && kmAtual >= km)) {
      return SituacaoRevisao.vencida;
    }
    if ((data != null && !data.isAfter(limite)) ||
        (km != null && km - kmAtual <= 500)) {
      return SituacaoRevisao.proxima;
    }
    return SituacaoRevisao.emDia;
  }
}
