import 'package:material_ui/material_ui.dart';

import '../widgets/card_resumo.dart';
import '../widgets/formatacao.dart';

class TelaInicio extends StatelessWidget {
  final int quantidadeVeiculos;
  final double gastoCombustivel;
  final double gastoManutencao;

  const TelaInicio({
    super.key,
    required this.quantidadeVeiculos,
    this.gastoCombustivel = 0,
    this.gastoManutencao = 0,
  });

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
        CardResumo(
          icone: Icons.local_gas_station,
          cor: Colors.green,
          titulo: 'Gastos com combustível',
          valor: moedaBr(gastoCombustivel),
        ),
        CardResumo(
          icone: Icons.build,
          cor: Colors.orange,
          titulo: 'Gastos com manutenção',
          valor: moedaBr(gastoManutencao),
        ),
        CardResumo(
          icone: Icons.account_balance_wallet,
          cor: Colors.red,
          titulo: 'Total de despesas',
          valor: moedaBr(gastoCombustivel + gastoManutencao),
        ),
      ],
    );
  }
}
