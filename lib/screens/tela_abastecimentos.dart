import 'package:material_ui/material_ui.dart';

import '../models/abastecimento.dart';
import '../models/veiculo.dart';
import '../services/consumo_service.dart';
import '../widgets/card_abastecimento.dart';
import '../widgets/card_resumo.dart';
import '../widgets/formatacao.dart';
import 'tela_cadastro_abastecimento.dart';

class TelaAbastecimentos extends StatefulWidget {
  final List<Veiculo> veiculos;
  final List<Abastecimento> registros;
  final Future<bool> Function(Abastecimento) aoSalvar;
  final Future<bool> Function(String) aoExcluir;
  final bool ocupado;
  const TelaAbastecimentos({
    super.key,
    required this.veiculos,
    required this.registros,
    required this.aoSalvar,
    required this.aoExcluir,
    required this.ocupado,
  });

  @override
  State<TelaAbastecimentos> createState() => _TelaAbastecimentosState();
}

class _TelaAbastecimentosState extends State<TelaAbastecimentos> {
  String? _veiculo;
  DateTimeRange? _periodo;

  String _nome(String id) {
    for (final v in widget.veiculos) {
      if (v.id == id) return '${v.nome} - ${v.placa}';
    }
    return 'Veículo não encontrado';
  }

  bool _noPeriodo(Abastecimento a) =>
      _periodo == null ||
      (!a.data.isBefore(_periodo!.start) && !a.data.isAfter(_periodo!.end));

  Future<void> _filtrarPeriodo() async {
    final hoje = DateUtils.dateOnly(DateTime.now());
    final periodo = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: hoje,
      initialDateRange:
          _periodo ??
          DateTimeRange(start: DateTime(hoje.year, hoje.month), end: hoje),
    );
    if (!mounted || periodo == null) return;
    setState(() => _periodo = periodo);
  }

  Future<void> _abrir([Abastecimento? registro]) async {
    final salvo = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TelaCadastroAbastecimento(
          veiculos: widget.veiculos,
          registros: widget.registros,
          registro: registro,
          veiculoInicial: _veiculo,
          aoSalvar: widget.aoSalvar,
        ),
      ),
    );
    if (!mounted || salvo != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Abastecimento salvo com sucesso!')),
    );
  }

  Future<void> _excluir(Abastecimento a) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir abastecimento?'),
        content: Text(
          'Excluir o registro de ${dataBr(a.data)}? Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar exclusão'),
          ),
        ],
      ),
    );
    if (!mounted || confirmar != true) return;
    final sucesso = await widget.aoExcluir(a.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sucesso
              ? 'Abastecimento excluído com sucesso!'
              : 'Não foi possível excluir. Tente novamente.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final historico = widget.registros
        .where((a) => _veiculo == null || a.veiculoId == _veiculo)
        .toList();
    final lista = historico.where(_noPeriodo).toList()
      ..sort((a, b) => Abastecimento.comparar(b, a));
    final total = lista.fold<double>(0, (s, a) => s + a.valorTotal);
    final consumo = ConsumoService.calcular(
      historico,
      incluirFechamento: _noPeriodo,
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          onPressed: widget.ocupado || widget.veiculos.isEmpty
              ? null
              : () => _abrir(),
          icon: const Icon(Icons.add),
          label: const Text('Novo abastecimento'),
        ),
        if (widget.veiculos.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Cadastre um veículo antes de registrar abastecimentos.',
            ),
          ),
        if (widget.ocupado) const LinearProgressIndicator(),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _veiculo ?? '',
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Filtrar por veículo',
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
          onChanged: (id) => setState(() => _veiculo = id == '' ? null : id),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _filtrarPeriodo,
          icon: const Icon(Icons.date_range),
          label: Text(
            _periodo == null
                ? 'Todos os períodos'
                : '${dataBr(_periodo!.start)} a ${dataBr(_periodo!.end)}',
          ),
        ),
        if (_periodo != null)
          TextButton(
            onPressed: () => setState(() => _periodo = null),
            child: const Text('Limpar período'),
          ),
        CardResumo(
          icone: Icons.payments,
          cor: Colors.green,
          titulo: 'Total gasto no período',
          valor: moedaBr(total),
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
            'Consumo e custo/km usam intervalos entre tanques completos, incluindo abastecimentos parciais. O período considera a data de fechamento do intervalo.',
          ),
        ),
        Text(
          '${lista.length} abastecimento(s)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (lista.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Nenhum abastecimento encontrado.'),
          ),
        ...lista.map(
          (a) => CardAbastecimento(
            key: ValueKey(a.id),
            registro: a,
            veiculo: _nome(a.veiculoId),
            aoEditar: widget.ocupado ? null : () => _abrir(a),
            aoExcluir: widget.ocupado ? null : () => _excluir(a),
          ),
        ),
      ],
    );
  }
}
