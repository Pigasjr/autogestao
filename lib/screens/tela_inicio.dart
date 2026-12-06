import 'package:material_ui/material_ui.dart';

import '../widgets/card_resumo.dart';

class TelaInicio extends StatelessWidget {
  final int quantidadeVeiculos;

  const TelaInicio({super.key, required this.quantidadeVeiculos});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Bem-vindo ao AutoGestão!',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Gerencie seus veículos, despesas e manutenções em um só lugar.',
        ),
        const SizedBox(height: 24),
        CardResumo(
          icone: Icons.directions_car,
          cor: Colors.blue,
          titulo: 'Veículos cadastrados',
          valor: '$quantidadeVeiculos',
        ),
        const CardResumo(
          icone: Icons.local_gas_station,
          cor: Colors.green,
          titulo: 'Gastos com combustível',
          valor: 'R\$ 0,00',
        ),
        const CardResumo(
          icone: Icons.build,
          cor: Colors.orange,
          titulo: 'Gastos com manutenção',
          valor: 'R\$ 0,00',
        ),
        const CardResumo(
          icone: Icons.account_balance_wallet,
          cor: Colors.red,
          titulo: 'Total de despesas',
          valor: 'R\$ 0,00',
        ),
      ],
    );
  }
}
