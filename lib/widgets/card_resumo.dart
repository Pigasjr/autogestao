flutter pub add material_uiimport 'package:material_ui/material_ui.dart';

class CardResumo extends StatelessWidget {
  final IconData icone;
  final Color cor;
  final String titulo;
  final String valor;

  const CardResumo({
    super.key,
    required this.icone,
    required this.cor,
    required this.titulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icone, size: 32, color: cor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo),
                  const SizedBox(height: 4),
                  Text(valor, style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
