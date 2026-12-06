import 'package:material_ui/material_ui.dart';

import '../models/abastecimento.dart';
import 'formatacao.dart';

class CardAbastecimento extends StatelessWidget {
  final Abastecimento registro;
  final String veiculo;
  final VoidCallback? aoEditar, aoExcluir;
  const CardAbastecimento({
    super.key,
    required this.registro,
    required this.veiculo,
    this.aoEditar,
    this.aoExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final a = registro;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(veiculo, style: Theme.of(context).textTheme.titleMedium),
            Text('${dataBr(a.data)} • ${a.quilometragem} km'),
            const SizedBox(height: 6),
            Text(
              '${a.combustivel} • ${decimalBr(a.litros, 3)} L • R\$ ${decimalBr(a.precoLitro, 3)}/L',
            ),
            Text(
              moedaBr(a.valorTotal),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              a.tanqueCompleto ? 'Tanque completo' : 'Abastecimento parcial',
            ),
            if (a.posto.isNotEmpty) Text('Posto: ${a.posto}'),
            if (a.observacoes.isNotEmpty) Text('Obs.: ${a.observacoes}'),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: aoEditar,
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar'),
                ),
                TextButton.icon(
                  onPressed: aoExcluir,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Excluir'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
