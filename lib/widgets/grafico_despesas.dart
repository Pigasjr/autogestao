import 'package:material_ui/material_ui.dart';

import '../services/relatorio_service.dart';
import 'formatacao.dart';

String rotuloMes(DateTime mes) {
  const nomes = [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];
  return '${nomes[mes.month - 1]}/${mes.year}';
}

class GraficoDespesas extends StatefulWidget {
  final List<ResumoMensal> meses;

  const GraficoDespesas({super.key, required this.meses});

  @override
  State<GraficoDespesas> createState() => _GraficoDespesasState();
}

class _GraficoDespesasState extends State<GraficoDespesas> {
  DateTime? _selecionado;
  static const _corCombustivel = Color(0xFF1565C0);
  static const _corManutencao = Color(0xFFEF6C00);

  Widget _barra(double valor, double maximo, Color cor) {
    final proporcao = maximo > 0
        ? (valor / maximo).clamp(0.0, 1.0).toDouble()
        : 0.0;
    return Container(
      height: 13,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: proporcao,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  Widget _legenda(String texto, Color cor) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: cor,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(texto),
    ],
  );

  @override
  Widget build(BuildContext context) {
    var maximo = 0.0;
    for (final mes in widget.meses) {
      if (mes.combustivel > maximo) {
        maximo = mes.combustivel;
      }
      if (mes.manutencao > maximo) {
        maximo = mes.manutencao;
      }
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Despesas por mês',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            const Text(
              'Toque em um mês para consultar seus valores detalhados.',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _legenda('Combustível', _corCombustivel),
                _legenda('Manutenção', _corManutencao),
              ],
            ),
            const SizedBox(height: 12),
            if (maximo == 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Nenhuma despesa no período.'),
              ),
            if (maximo > 0)
              Text(
                'Escala das barras: de R\$ 0,00 a ${moedaBr(maximo)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            for (final mes in widget.meses) ...[
              InkWell(
                key: ValueKey('grafico-${mes.mes.year}-${mes.mes.month}'),
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(
                  () => _selecionado = _selecionado == mes.mes ? null : mes.mes,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              rotuloMes(mes.mes),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Flexible(
                            child: Text(
                              moedaBr(mes.total),
                              textAlign: TextAlign.end,
                            ),
                          ),
                          Icon(
                            _selecionado == mes.mes
                                ? Icons.expand_less
                                : Icons.expand_more,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _barra(mes.combustivel, maximo, _corCombustivel),
                      const SizedBox(height: 4),
                      _barra(mes.manutencao, maximo, _corManutencao),
                      if (_selecionado == mes.mes) ...[
                        const SizedBox(height: 8),
                        Text('Combustível: ${moedaBr(mes.combustivel)}'),
                        Text('Manutenção: ${moedaBr(mes.manutencao)}'),
                        Text(
                          '${mes.quantidadeAbastecimentos} abastecimento(s) • ${decimalBr(mes.litros)} L',
                        ),
                        Text('${mes.quantidadeManutencoes} manutenção(ões)'),
                      ],
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
            ],
          ],
        ),
      ),
    );
  }
}
