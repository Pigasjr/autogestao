class OpcaoFipe {
  final String codigo;
  final String nome;

  const OpcaoFipe({required this.codigo, required this.nome});

  factory OpcaoFipe.fromJson(Map<String, dynamic> json) {
    return OpcaoFipe(
      codigo: json['code'] as String,
      nome: json['name'] as String,
    );
  }
}
