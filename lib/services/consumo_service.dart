import '../models/abastecimento.dart';

class ConsumoResumo {
  final int distancia;
  final double litros;
  final double custo;
  const ConsumoResumo(this.distancia, this.litros, this.custo);
  double? get kmPorLitro =>
      distancia > 0 && litros > 0 ? distancia / litros : null;
  double? get custoPorKm => distancia > 0 ? custo / distancia : null;
}

class ConsumoService {
  // Só intervalos encerrados por tanque cheio são mensuráveis. O primeiro
  // tanque cheio é a referência e seu volume não entra no consumo do intervalo.
  static ConsumoResumo calcular(
    List<Abastecimento> registros, {
    bool Function(Abastecimento)? incluirFechamento,
  }) {
    final grupos = <String, List<Abastecimento>>{};
    for (final a in registros) {
      grupos.putIfAbsent(a.veiculoId, () => []).add(a);
    }
    var distancia = 0;
    var litros = 0.0;
    var custo = 0.0;
    for (final grupo in grupos.values) {
      grupo.sort(Abastecimento.comparar);
      Abastecimento? referencia;
      var litrosIntervalo = 0.0;
      var custoIntervalo = 0.0;
      for (final a in grupo) {
        final anterior = referencia;
        if (anterior != null) {
          litrosIntervalo += a.litros;
          custoIntervalo += a.valorTotal;
        }
        if (a.tanqueCompleto) {
          if (anterior != null &&
              a.quilometragem > anterior.quilometragem &&
              litrosIntervalo > 0 &&
              (incluirFechamento?.call(a) ?? true)) {
            distancia += a.quilometragem - anterior.quilometragem;
            litros += litrosIntervalo;
            custo += custoIntervalo;
          }
          referencia = a;
          litrosIntervalo = 0;
          custoIntervalo = 0;
        }
      }
    }
    return ConsumoResumo(distancia, litros, custo);
  }
}
