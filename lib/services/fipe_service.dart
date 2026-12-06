import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/opcao_fipe.dart';

class FipeService {
  final http.Client? cliente;

  const FipeService({this.cliente});

  static const _base = 'https://fipe.parallelum.com.br/api/v2/cars';

  Future<List<OpcaoFipe>> buscarMarcas() => _consultar('$_base/brands');

  Future<List<OpcaoFipe>> buscarModelos(String marca) =>
      _consultar('$_base/brands/${Uri.encodeComponent(marca)}/models');

  Future<List<OpcaoFipe>> _consultar(String url) async {
    final uri = Uri.parse(url);
    final resposta = await (cliente?.get(uri) ?? http.get(uri)).timeout(
      const Duration(seconds: 15),
    );
    if (resposta.statusCode == 429) {
      throw Exception('Limite de consultas atingido. Use o cadastro manual.');
    }
    if (resposta.statusCode != 200) {
      throw Exception('Não foi possível consultar a FIPE.');
    }
    final dados = jsonDecode(utf8.decode(resposta.bodyBytes)) as List<dynamic>;
    return dados
        .map((item) => OpcaoFipe.fromJson(item as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
  }
}
