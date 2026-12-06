import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const AutoGestaoApp());
}

class AutoGestaoApp extends StatelessWidget {
  const AutoGestaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AutoGestão',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: const TelaPrincipal(),
    );
  }
}

class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  int _indiceAtual = 0;

  final List<String> _titulos = [
    'AutoGestão',
    'Meus veículos',
    'Abastecimentos',
    'Manutenções',
    'Relatórios',
  ];

  final List<Widget> _telas = const [
    TelaInicio(),
    Center(child: Text('Cadastro e consulta de veículos')),
    Center(child: Text('Cadastro de abastecimentos')),
    Center(child: Text('Cadastro de manutenções')),
    Center(child: Text('Relatórios e gráficos')),
  ];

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
      body: _telas[_indiceAtual],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceAtual,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        onDestinationSelected: (int indice) {
          setState(() {
            _indiceAtual = indice;
          });
        },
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

class TelaInicio extends StatelessWidget {
  const TelaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Bem-vindo ao AutoGestão!',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Gerencie seus veículos, despesas e manutenções '
          'em um só lugar.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const SizedBox(height: 25),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.directions_car,
              size: 40,
              color: Colors.blue,
            ),
            title: const Text('Veículos cadastrados'),
            trailing: const Text('0', style: TextStyle(fontSize: 25)),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.local_gas_station,
              size: 40,
              color: Colors.green,
            ),
            title: const Text('Gastos com combustível'),
            trailing: const Text('R\$ 0,00'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.build, size: 40, color: Colors.orange),
            title: const Text('Gastos com manutenção'),
            trailing: const Text('R\$ 0,00'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.account_balance_wallet,
              size: 40,
              color: Colors.red,
            ),
            title: const Text('Total de despesas'),
            trailing: const Text('R\$ 0,00'),
          ),
        ),
      ],
    );
  }
}
