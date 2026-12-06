import 'package:autogestao/main.dart';
import 'package:autogestao/models/veiculo.dart';
import 'package:autogestao/models/abastecimento.dart';
import 'package:autogestao/models/manutencao.dart';
import 'package:autogestao/services/armazenamento_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// O armazenamento simulado permite testar a interface sem depender do navegador.
class ArmazenamentoTeste extends ArmazenamentoService {
  bool temaEscuro = false;

  @override
  Future<bool> carregarTemaEscuro() async => temaEscuro;

  @override
  Future<void> salvarTemaEscuro(bool escuro) async {
    temaEscuro = escuro;
  }

  List<Veiculo> dados = [];
  List<Abastecimento> abastecimentos = [];
  List<Manutencao> manutencoes = [];

  @override
  Future<List<Manutencao>> carregarManutencoes() async => [...manutencoes];

  @override
  Future<void> salvarManutencoes(List<Manutencao> registros) async {
    manutencoes = [...registros];
  }

  @override
  Future<List<Abastecimento>> carregarAbastecimentos() async => [
    ...abastecimentos,
  ];

  @override
  Future<void> salvarAbastecimentos(List<Abastecimento> registros) async {
    abastecimentos = [...registros];
  }

  @override
  Future<List<Veiculo>> carregarVeiculos() async => [...dados];

  @override
  Future<void> salvarVeiculos(List<Veiculo> veiculos) async {
    dados = [...veiculos];
  }
}

const exemplo = Veiculo(
  id: '1',
  marca: 'Fiat',
  modelo: 'Strada',
  ano: 2010,
  placa: 'ABC1234',
  combustivel: 'Flex',
  quilometragem: 120000,
);

void main() {
  test('Converte veículo para JSON e recupera os campos', () {
    final recuperado = Veiculo.fromJson(exemplo.toJson());
    expect(recuperado.toJson(), exemplo.toJson());
  });

  testWidgets('Alterna tema e restaura preferência ao reabrir', (tester) async {
    final armazenamento = ArmazenamentoTeste();
    await tester.pumpWidget(AutoGestaoApp(armazenamento: armazenamento));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ativar tema escuro'));
    await tester.pumpAndSettle();
    expect(armazenamento.temaEscuro, isTrue);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.pumpWidget(AutoGestaoApp(armazenamento: armazenamento));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Ativar tema claro'), findsOneWidget);
    await tester.tap(find.byTooltip('Ativar tema claro'));
    await tester.pumpAndSettle();
    expect(armazenamento.temaEscuro, isFalse);
  });

  testWidgets('Navega, pesquisa e exclui veículo', (tester) async {
    final armazenamento = ArmazenamentoTeste()..dados = [exemplo];
    await tester.pumpWidget(AutoGestaoApp(armazenamento: armazenamento));
    await tester.pumpAndSettle();
    expect(find.text('Bem-vindo ao AutoGestão!'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Veículos'));
    await tester.pumpAndSettle();
    expect(find.text('Fiat Strada'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'inexistente');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum veículo encontrado.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ABC-1234');
    await tester.pumpAndSettle();
    expect(find.text('Fiat Strada'), findsOneWidget);
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar exclusão'));
    await tester.pumpAndSettle();
    expect(armazenamento.dados, isEmpty);
    expect(find.text('Nenhum veículo cadastrado.'), findsOneWidget);
  });
}
