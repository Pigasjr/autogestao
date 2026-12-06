class Abastecimento {
  final String id;
  final String veiculoId;
  final DateTime data;
  final int quilometragem;
  final String combustivel;
  final String posto;
  final double litros;
  final double precoLitro;
  final bool tanqueCompleto;
  final String observacoes;

  const Abastecimento({
    required this.id,
    required this.veiculoId,
    required this.data,
    required this.quilometragem,
    required this.combustivel,
    required this.posto,
    required this.litros,
    required this.precoLitro,
    required this.tanqueCompleto,
    required this.observacoes,
  });

  // Arredonda o valor monetário para centavos.
  double get valorTotal => (litros * precoLitro * 100).round() / 100;

  static int comparar(Abastecimento a, Abastecimento b) {
    final dia = a.data.compareTo(b.data);
    if (dia != 0) return dia;
    final km = a.quilometragem.compareTo(b.quilometragem);
    return km != 0 ? km : a.id.compareTo(b.id);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'veiculoId': veiculoId,
    'data': data.toIso8601String(),
    'quilometragem': quilometragem,
    'combustivel': combustivel,
    'posto': posto,
    'litros': litros,
    'precoLitro': precoLitro,
    'tanqueCompleto': tanqueCompleto,
    'observacoes': observacoes,
  };

  factory Abastecimento.fromJson(Map<String, dynamic> json) => Abastecimento(
    id: json['id'] as String,
    veiculoId: json['veiculoId'] as String,
    data: DateTime.parse(json['data'] as String),
    quilometragem: json['quilometragem'] as int,
    combustivel: json['combustivel'] as String,
    posto: json['posto'] as String,
    litros: (json['litros'] as num).toDouble(),
    precoLitro: (json['precoLitro'] as num).toDouble(),
    tanqueCompleto: json['tanqueCompleto'] as bool,
    observacoes: json['observacoes'] as String,
  );
}
