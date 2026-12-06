import 'package:material_ui/material_ui.dart';

import '../models/veiculo.dart';

class CardVeiculo extends StatelessWidget {
  final Veiculo veiculo;
  final VoidCallback? aoEditar;
  final VoidCallback? aoExcluir;

  const CardVeiculo({
    super.key,
    required this.veiculo,
    required this.aoEditar,
    required this.aoExcluir,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.directions_car, size: 32),
              title: Text(veiculo.nome),
              subtitle: Text(
                '${veiculo.placa} • ${veiculo.ano}\n'
                '${veiculo.combustivel} • ${veiculo.quilometragem} km',
              ),
              isThreeLine: true,
              onTap: aoEditar,
            ),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: aoEditar,
                  icon: const Icon(Icons.edit_outlined),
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
