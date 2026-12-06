class Veiculo {
  final String id;
  final String marca;
  final String modelo;
  final int ano;
  final String placa;
  final String combustivel;
  final int quilometragem;

  const Veiculo({
    required this.id,
    required this.marca,
    required this.modelo,
    required this.ano,
    required this.placa,
    required this.combustivel,
    required this.quilometragem,
  });

  String get nome => '$marca $modelo';

  Map<String, dynamic> toJson() => {
    'id': id,
    'marca': marca,
    'modelo': modelo,
    'ano': ano,
    'placa': placa,
    'combustivel': combustivel,
    'quilometragem': quilometragem,
  };

  factory Veiculo.fromJson(Map<String, dynamic> json) => Veiculo(
    id: json['id'] as String,
    marca: json['marca'] as String,
    modelo: json['modelo'] as String,
    ano: json['ano'] as int,
    placa: json['placa'] as String,
    combustivel: json['combustivel'] as String,
    quilometragem: json['quilometragem'] as int,
  );
}
