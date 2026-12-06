import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/veiculo.dart';
import '../models/abastecimento.dart';
import '../models/manutencao.dart';

class ArmazenamentoService {
  static const _chaveTema = 'autogestao_tema_escuro';

  Future<bool> carregarTemaEscuro() async =>
      await SharedPreferencesAsync().getBool(_chaveTema) ?? false;

  Future<void> salvarTemaEscuro(bool escuro) async {
    await SharedPreferencesAsync().setBool(_chaveTema, escuro);
  }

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

  static const _chaveAbastecimentos = 'autogestao_abastecimentos';

  Future<List<Abastecimento>> carregarAbastecimentos() async {
    final dados = await SharedPreferencesAsync().getString(
      _chaveAbastecimentos,
    );
    if (dados == null) return [];
    return (jsonDecode(dados) as List<dynamic>)
        .map((item) => Abastecimento.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> salvarAbastecimentos(List<Abastecimento> registros) async {
    await SharedPreferencesAsync().setString(
      _chaveAbastecimentos,
      jsonEncode(registros.map((a) => a.toJson()).toList()),
    );
  }

  static const _chaveManutencoes = 'autogestao_manutencoes';

  Future<List<Manutencao>> carregarManutencoes() async {
    final dados = await SharedPreferencesAsync().getString(_chaveManutencoes);
    if (dados == null) return [];
    return (jsonDecode(dados) as List<dynamic>)
        .map((item) => Manutencao.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> salvarManutencoes(List<Manutencao> registros) async {
    await SharedPreferencesAsync().setString(
      _chaveManutencoes,
      jsonEncode(registros.map((m) => m.toJson()).toList()),
    );
  }
}
