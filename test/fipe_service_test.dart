import 'package:autogestao/services/fipe_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('Consulta marcas e modelos e converte o JSON', () async {
    final cliente = MockClient((req) async {
      if (req.url.path.endsWith('/brands')) {
        return http.Response('[{"code":"21","name":"Fiat"}]', 200);
      }
      expect(req.url.path, '/api/v2/cars/brands/21/models');
      return http.Response('[{"code":"1","name":"Strada"}]', 200);
    });
    final servico = FipeService(cliente: cliente);
    final marcas = await servico.buscarMarcas();
    expect(marcas.single.nome, 'Fiat');
    final modelos = await servico.buscarModelos(marcas.single.codigo);
    expect(modelos.single.nome, 'Strada');
    cliente.close();
  });

  test('Trata falha de consulta', () async {
    final cliente = MockClient((_) async => http.Response('', 429));
    await expectLater(
      FipeService(cliente: cliente).buscarMarcas(),
      throwsException,
    );
    cliente.close();
  });
}
