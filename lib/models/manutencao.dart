class Manutencao {
  final String id, veiculoId, tipo, oficina, observacoes;
  final DateTime data;
  final int quilometragem;
  final double valor;
  final DateTime? proximaData;
  final int? proximoKm;

  const Manutencao({
    required this.id,
    required this.veiculoId,
    required this.tipo,
    required this.oficina,
    required this.observacoes,
    required this.data,
    required this.quilometragem,
    required this.valor,
    this.proximaData,
    this.proximoKm,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'veiculoId': veiculoId,
    'tipo': tipo,
    'oficina': oficina,
    'observacoes': observacoes,
    'data': data.toIso8601String(),
    'quilometragem': quilometragem,
    'valor': valor,
    'proximaData': proximaData?.toIso8601String(),
    'proximoKm': proximoKm,
  };

  factory Manutencao.fromJson(Map<String, dynamic> json) => Manutencao(
    id: json['id'] as String,
    veiculoId: json['veiculoId'] as String,
    tipo: json['tipo'] as String,
    oficina: json['oficina'] as String,
    observacoes: json['observacoes'] as String,
    data: DateTime.parse(json['data'] as String),
    quilometragem: json['quilometragem'] as int,
    valor: (json['valor'] as num).toDouble(),
    proximaData: json['proximaData'] == null
        ? null
        : DateTime.parse(json['proximaData'] as String),
    proximoKm: json['proximoKm'] as int?,
  );

  static int comparar(Manutencao a, Manutencao b) {
    final dia = a.data.compareTo(b.data);
    if (dia != 0) return dia;
    final km = a.quilometragem.compareTo(b.quilometragem);
    return km != 0 ? km : a.id.compareTo(b.id);
  }
}
