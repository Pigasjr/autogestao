import 'package:material_ui/material_ui.dart';

import 'models/veiculo.dart';
import 'models/abastecimento.dart';
import 'models/manutencao.dart';
import 'screens/tela_manutencoes.dart';
import 'screens/tela_abastecimentos.dart';
import 'screens/tela_inicio.dart';
import 'screens/tela_veiculos.dart';
import 'screens/tela_relatorios.dart';
import 'services/armazenamento_service.dart';

void main() {
  runApp(const AutoGestaoApp());
}

class AutoGestaoApp extends StatefulWidget {
  final ArmazenamentoService? armazenamento;

  const AutoGestaoApp({super.key, this.armazenamento});

  @override
  State<AutoGestaoApp> createState() => _AutoGestaoAppState();
}

class _AutoGestaoAppState extends State<AutoGestaoApp> {
  late final ArmazenamentoService _armazenamento;
  bool _escuro = false;
  bool _temaOcupado = true;

  @override
  void initState() {
    super.initState();
    _armazenamento = widget.armazenamento ?? ArmazenamentoService();
    _carregarTema();
  }

  Future<void> _carregarTema() async {
    try {
      final escuro = await _armazenamento.carregarTemaEscuro();
      if (mounted) {
        setState(() => _escuro = escuro);
      }
    } catch (_) {
      // Se a preferência não puder ser lida, mantém o tema claro.
    } finally {
      if (mounted) {
        setState(() => _temaOcupado = false);
      }
    }
  }

  Future<bool> _alternarTema() async {
    if (_temaOcupado) return false;
    final novo = !_escuro;
    setState(() => _temaOcupado = true);
    try {
      await _armazenamento.salvarTemaEscuro(novo);
      if (!mounted) return false;
      setState(() => _escuro = novo);
      return true;
    } catch (_) {
      return false;
    } finally {
      if (mounted) {
        setState(() => _temaOcupado = false);
      }
    }
  }

  ThemeData _tema(Brightness brilho) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF1565C0),
      brightness: brilho,
    ),
    useMaterial3: true,
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AutoGestão',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _tema(Brightness.light),
      darkTheme: _tema(Brightness.dark),
      themeMode: _escuro ? ThemeMode.dark : ThemeMode.light,
      home: TelaPrincipal(
        armazenamento: _armazenamento,
        temaEscuro: _escuro,
        temaOcupado: _temaOcupado,
        aoAlternarTema: _alternarTema,
      ),
    );
  }
}

class TelaPrincipal extends StatefulWidget {
  final ArmazenamentoService armazenamento;
  final bool temaEscuro;
  final bool temaOcupado;
  final Future<bool> Function() aoAlternarTema;
  const TelaPrincipal({
    super.key,
    required this.armazenamento,
    required this.temaEscuro,
    required this.temaOcupado,
    required this.aoAlternarTema,
  });

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  int _indiceAtual = 0;
  List<Veiculo> _veiculos = [];
  List<Abastecimento> _abastecimentos = [];
  List<Manutencao> _manutencoes = [];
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
      final abastecimentos = await widget.armazenamento
          .carregarAbastecimentos();
      final manutencoes = await widget.armazenamento.carregarManutencoes();
      if (!mounted) return;
      setState(() {
        _veiculos = lista;
        _abastecimentos = abastecimentos;
        _manutencoes = manutencoes;
      });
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
    if (_abastecimentos.any((a) => a.veiculoId == id) ||
        _manutencoes.any((m) => m.veiculoId == id)) {
      return Future.value(false);
    }
    return _persistir(_veiculos.where((v) => v.id != id).toList());
  }

  Future<bool> _persistirAbastecimentos(List<Abastecimento> lista) async {
    if (_ocupado || _carregando || _erro) return false;
    setState(() => _ocupado = true);
    try {
      await widget.armazenamento.salvarAbastecimentos(lista);
      if (!mounted) return false;
      setState(() => _abastecimentos = lista);
      return true;
    } catch (_) {
      return false;
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<bool> _salvarAbastecimento(Abastecimento a) {
    if (!_veiculos.any((v) => v.id == a.veiculoId)) {
      return Future.value(false);
    }
    final lista = [..._abastecimentos];
    final indice = lista.indexWhere((item) => item.id == a.id);
    if (indice == -1) {
      lista.add(a);
    } else {
      lista[indice] = a;
    }
    return _persistirAbastecimentos(lista);
  }

  Future<bool> _excluirAbastecimento(String id) => _persistirAbastecimentos(
    _abastecimentos.where((a) => a.id != id).toList(),
  );

  int _kmAtual(String id) {
    var km = 0;
    for (final v in _veiculos) {
      if (v.id == id && v.quilometragem > km) {
        km = v.quilometragem;
      }
    }
    for (final a in _abastecimentos) {
      if (a.veiculoId == id && a.quilometragem > km) {
        km = a.quilometragem;
      }
    }
    for (final m in _manutencoes) {
      if (m.veiculoId == id && m.quilometragem > km) {
        km = m.quilometragem;
      }
    }
    return km;
  }

  Future<bool> _persistirManutencoes(List<Manutencao> lista) async {
    if (_ocupado || _carregando || _erro) return false;
    setState(() => _ocupado = true);
    try {
      await widget.armazenamento.salvarManutencoes(lista);
      if (!mounted) return false;
      setState(() => _manutencoes = lista);
      return true;
    } catch (_) {
      return false;
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<bool> _salvarManutencao(Manutencao m) {
    if (!_veiculos.any((v) => v.id == m.veiculoId)) return Future.value(false);
    final lista = [..._manutencoes];
    final indice = lista.indexWhere((item) => item.id == m.id);
    if (indice == -1) {
      lista.add(m);
    } else {
      lista[indice] = m;
    }
    return _persistirManutencoes(lista);
  }

  Future<bool> _excluirManutencao(String id) =>
      _persistirManutencoes(_manutencoes.where((m) => m.id != id).toList());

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
                'Não foi possível carregar os dados.',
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
      TelaInicio(
        quantidadeVeiculos: _veiculos.length,
        gastoCombustivel: _abastecimentos.fold<double>(
          0,
          (s, a) => s + a.valorTotal,
        ),
        gastoManutencao: _manutencoes.fold<double>(0, (s, m) => s + m.valor),
      ),
      TelaVeiculos(
        veiculos: _veiculos,
        aoSalvar: _salvarVeiculo,
        aoExcluir: _excluirVeiculo,
        ocupado: _ocupado,
        temAbastecimentos: (id) =>
            _abastecimentos.any((a) => a.veiculoId == id),
        temManutencoes: (id) => _manutencoes.any((m) => m.veiculoId == id),
      ),
      TelaAbastecimentos(
        veiculos: _veiculos,
        registros: _abastecimentos,
        aoSalvar: _salvarAbastecimento,
        aoExcluir: _excluirAbastecimento,
        ocupado: _ocupado,
      ),
      TelaManutencoes(
        veiculos: _veiculos,
        registros: _manutencoes,
        kmAtual: _kmAtual,
        aoSalvar: _salvarManutencao,
        aoExcluir: _excluirManutencao,
        ocupado: _ocupado,
      ),
      TelaRelatorios(
        veiculos: _veiculos,
        abastecimentos: _abastecimentos,
        manutencoes: _manutencoes,
      ),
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
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: widget.temaEscuro
                ? 'Ativar tema claro'
                : 'Ativar tema escuro',
            icon: Icon(widget.temaEscuro ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.temaOcupado
                ? null
                : () async {
                    final ok = await widget.aoAlternarTema();
                    if (!context.mounted) return;
                    if (!ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Não foi possível salvar o tema.'),
                        ),
                      );
                    }
                  },
          ),
        ],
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
