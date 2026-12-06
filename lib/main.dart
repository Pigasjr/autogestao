import 'package:material_ui/material_ui.dart';

import 'models/veiculo.dart';
import 'screens/tela_inicio.dart';
import 'screens/tela_veiculos.dart';
import 'services/armazenamento_service.dart';

void main() {
  runApp(const AutoGestaoApp());
}

class AutoGestaoApp extends StatelessWidget {
  final ArmazenamentoService? armazenamento;

  const AutoGestaoApp({super.key, this.armazenamento});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AutoGestão',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: TelaPrincipal(
        armazenamento: armazenamento ?? ArmazenamentoService(),
      ),
    );
  }
}

class TelaPrincipal extends StatefulWidget {
  final ArmazenamentoService armazenamento;
  const TelaPrincipal({super.key, required this.armazenamento});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  int _indiceAtual = 0;
  List<Veiculo> _veiculos = [];
  bool _carregando = true;
  bool _erro = false;
  bool _ocupado = false;

  final _titulos = [
    'AutoGestão',
    'Meus veículos',
    'Abastecimentos',
    'Manutenções',
    'Relatórios',
  ];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = false;
    });
    try {
      final lista = await widget.armazenamento.carregarVeiculos();
      if (!mounted) return;
      setState(() => _veiculos = lista);
    } catch (_) {
      if (mounted) setState(() => _erro = true);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  // A interface so recebe a nova lista depois que o armazenamento termina.
  Future<bool> _persistir(List<Veiculo> lista) async {
    if (_ocupado || _carregando || _erro) return false;
    setState(() => _ocupado = true);
    try {
      await widget.armazenamento.salvarVeiculos(lista);
      if (!mounted) return false;
      setState(() => _veiculos = lista);
      return true;
    } catch (_) {
      return false;
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<bool> _salvarVeiculo(Veiculo veiculo) {
    final lista = [..._veiculos];
    final indice = lista.indexWhere((v) => v.id == veiculo.id);
    if (indice == -1) {
      lista.add(veiculo);
    } else {
      lista[indice] = veiculo;
    }
    return _persistir(lista);
  }

  Future<bool> _excluirVeiculo(String id) {
    return _persistir(_veiculos.where((v) => v.id != id).toList());
  }

  Widget _conteudo() {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_erro) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Não foi possível carregar os veículos.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _carregar,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }
    final telas = <Widget>[
      TelaInicio(quantidadeVeiculos: _veiculos.length),
      TelaVeiculos(
        veiculos: _veiculos,
        aoSalvar: _salvarVeiculo,
        aoExcluir: _excluirVeiculo,
        ocupado: _ocupado,
      ),
      const Center(child: Text('Cadastro de abastecimentos')),
      const Center(child: Text('Cadastro de manutenções')),
      const Center(child: Text('Relatórios e gráficos')),
    ];
    return telas[_indiceAtual];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titulos[_indiceAtual],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: _conteudo(),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceAtual,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        onDestinationSelected: (indice) =>
            setState(() => _indiceAtual = indice),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_car),
            label: 'Veículos',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_gas_station),
            label: 'Abastecer',
          ),
          NavigationDestination(icon: Icon(Icons.build), label: 'Manutenção'),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Relatórios',
          ),
        ],
      ),
    );
  }
}
