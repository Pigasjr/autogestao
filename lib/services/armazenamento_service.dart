import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/veiculo.dart';

class ArmazenamentoService {
  static const _chaveVeiculos = 'autogestao_veiculos';

  Future<List<Veiculo>> carregarVeiculos() async {
    final preferencias = SharedPreferencesAsync();
    final dados = await preferencias.getString(_chaveVeiculos);
    if (dados == null) return [];
    final lista = jsonDecode(dados) as List<dynamic>;
    return lista.map((item) {
      return Veiculo.fromJson(item as Map<String, dynamic>);
    }).toList();
  }

  Future<void> salvarVeiculos(List<Veiculo> veiculos) async {
    final preferencias = SharedPreferencesAsync();
    // A lista de objetos e convertida em JSON para armazenamento local.
    final dados = jsonEncode(veiculos.map((v) => v.toJson()).toList());
    await preferencias.setString(_chaveVeiculos, dados);
  }
}
