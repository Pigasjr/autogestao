import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../services/pdf_service.dart';
import '../models/veiculo.dart';
import '../models/abastecimento.dart';
import '../models/manutencao.dart';
import '../services/relatorio_service.dart';
import '../widgets/card_resumo.dart';
import '../widgets/formatacao.dart';
import '../widgets/grafico_despesas.dart';

class TelaRelatorios extends StatefulWidget {
  final List<Veiculo> veiculos;
  final List<Abastecimento> abastecimentos;
  final List<Manutencao> manutencoes;

  const TelaRelatorios({
    super.key,
    required this.veiculos,
    required this.abastecimentos,
    required this.manutencoes,
  });

  @override
  State<TelaRelatorios> createState() => _TelaRelatoriosState();
}

class _TelaRelatoriosState extends State<TelaRelatorios> {
  String? _veiculoId;
  int _quantidadeMeses = RelatorioService.todosPeriodos;
  bool _exportando = false;

  Future<void> _exportar(String? id, DateTime referencia) async {
    if (_exportando) {
      return;
    }
    setState(() => _exportando = true);
    try {
      final bytes = await PdfService.gerar(
        veiculos: widget.veiculos,
        abastecimentos: widget.abastecimentos,
        manutencoes: widget.manutencoes,
        referencia: referencia,
        quantidadeMeses: _quantidadeMeses,
        veiculoId: id,
      );
      if (!mounted) {
        return;
      }
      final sucesso = await Printing.sharePdf(
        bytes: bytes,
        filename: 'autogestao-relatorio.pdf',
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            sucesso
                ? 'Relatório PDF enviado para download ou compartilhamento.'
                : 'Exportação não concluída.',
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível exportar o PDF. Tente novamente.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _exportando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.veiculos.any((v) => v.id == _veiculoId)
        ? _veiculoId
        : null;
    final referencia = DateTime.now();
    final relatorio = RelatorioService.calcular(
      abastecimentos: widget.abastecimentos,
      manutencoes: widget.manutencoes,
      referencia: referencia,
      quantidadeMeses: _quantidadeMeses,
      veiculoId: id,
    );
    final consumo = relatorio.consumo;
    final todos = _quantidadeMeses == RelatorioService.todosPeriodos;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Resumo financeiro',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        const Text('Acompanhe seus gastos e o consumo dos veículos.'),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: ValueKey('relatorio-veiculo-${id ?? "todos"}'),
          initialValue: id ?? '',
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Veículo',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(value: '', child: Text('Todos os veículos')),
            ...widget.veiculos.map(
              (v) => DropdownMenuItem(
                value: v.id,
                child: Text(
                  '${v.nome} - ${v.placa}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: _exportando
              ? null
              : (valor) =>
                    setState(() => _veiculoId = valor == '' ? null : valor),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: _quantidadeMeses,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Período',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
              value: RelatorioService.todosPeriodos,
              child: Text('Todos os períodos'),
            ),
            DropdownMenuItem(value: 3, child: Text('Últimos 3 meses')),
            DropdownMenuItem(value: 6, child: Text('Últimos 6 meses')),
            DropdownMenuItem(value: 12, child: Text('Últimos 12 meses')),
          ],
          onChanged: _exportando
              ? null
              : (valor) {
                  if (valor != null) {
                    setState(() => _quantidadeMeses = valor);
                  }
                },
        ),
        const SizedBox(height: 8),
        Text(
          todos
              ? 'Todo o histórico: ${rotuloMes(relatorio.meses.first.mes)} a ${rotuloMes(relatorio.meses.last.mes)}. O gráfico mostra os meses com registros e o mês atual.'
              : '${rotuloMes(relatorio.meses.first.mes)} a ${rotuloMes(relatorio.meses.last.mes)} (inclui o mês atual)',
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _exportando ? null : () => _exportar(id, referencia),
          icon: _exportando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.picture_as_pdf),
          label: Text(
            _exportando ? 'Gerando relatório...' : 'Exportar relatório em PDF',
          ),
        ),
        const SizedBox(height: 12),
        CardResumo(
          icone: Icons.account_balance_wallet,
          cor: Colors.green,
          titulo: 'Total de despesas',
          valor: moedaBr(relatorio.total),
        ),
        CardResumo(
          icone: Icons.local_gas_station,
          cor: Colors.blue,
          titulo: 'Gastos com combustível',
          valor: moedaBr(relatorio.combustivel),
        ),
        CardResumo(
          icone: Icons.build,
          cor: Colors.orange,
          titulo: 'Gastos com manutenção',
          valor: moedaBr(relatorio.manutencao),
        ),
        const SizedBox(height: 12),
        GraficoDespesas(
          key: ValueKey('grafico-${id ?? "todos"}-$_quantidadeMeses'),
          meses: relatorio.meses,
        ),
        const SizedBox(height: 16),
        Text(
          'Indicadores de combustível',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        CardResumo(
          icone: Icons.water_drop,
          cor: Colors.blue,
          titulo: 'Volume abastecido',
          valor: '${decimalBr(relatorio.litros)} L',
        ),
        CardResumo(
          icone: Icons.speed,
          cor: Colors.blue,
          titulo: 'Consumo médio estimado',
          valor: consumo.kmPorLitro == null
              ? 'Sem dados suficientes'
              : '${decimalBr(consumo.kmPorLitro!)} km/L',
        ),
        CardResumo(
          icone: Icons.route,
          cor: Colors.orange,
          titulo: 'Custo médio de combustível por km',
          valor: consumo.custoPorKm == null
              ? 'Sem dados suficientes'
              : '${moedaBr(consumo.custoPorKm!)}/km',
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            'Consumo e custo/km consideram intervalos encerrados por tanque cheio no período. Para vários veículos, o consumo é a razão entre a soma das distâncias e a soma dos litros.',
          ),
        ),
        Text(
          '${relatorio.quantidadeAbastecimentos} abastecimento(s) • ${relatorio.quantidadeManutencoes} manutenção(ões)',
        ),
      ],
    );
  }
}
