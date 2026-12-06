import 'package:material_ui/material_ui.dart';

import '../models/manutencao.dart';
import '../models/veiculo.dart';
import '../services/manutencao_service.dart';
import '../widgets/card_resumo.dart';
import '../widgets/formatacao.dart';
import 'tela_cadastro_manutencao.dart';

class TelaManutencoes extends StatefulWidget {
  final List<Veiculo> veiculos;
  final List<Manutencao> registros;
  final int Function(String) kmAtual;
  final Future<bool> Function(Manutencao) aoSalvar;
  final Future<bool> Function(String) aoExcluir;
  final bool ocupado;
  const TelaManutencoes({
    super.key,
    required this.veiculos,
    required this.registros,
    required this.kmAtual,
    required this.aoSalvar,
    required this.aoExcluir,
    required this.ocupado,
  });

  @override
  State<TelaManutencoes> createState() => _TelaManutencoesState();
}

class _TelaManutencoesState extends State<TelaManutencoes> {
  String? _veiculo;
  DateTimeRange? _periodo;
  bool _somenteAlertas = false;

  String _nome(String id) {
    for (final v in widget.veiculos) {
      if (v.id == id) return '${v.nome} - ${v.placa}';
    }
    return 'Veículo não encontrado';
  }

  SituacaoRevisao _situacao(Manutencao m) => ManutencaoService.situacao(
    m,
    widget.registros,
    widget.kmAtual(m.veiculoId),
    DateTime.now(),
  );

  bool _alerta(Manutencao m) {
    final s = _situacao(m);
    return s == SituacaoRevisao.proxima || s == SituacaoRevisao.vencida;
  }

  String _rotulo(SituacaoRevisao s) => switch (s) {
    SituacaoRevisao.semPrazo => 'Sem prazo definido',
    SituacaoRevisao.emDia => 'Em dia',
    SituacaoRevisao.proxima => 'Revisão próxima',
    SituacaoRevisao.vencida => 'Revisão vencida',
    SituacaoRevisao.substituida =>
      'Serviço substituído por registro mais recente',
  };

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

  Future<void> _abrir([Manutencao? registro]) async {
    final salvo = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TelaCadastroManutencao(
          veiculos: widget.veiculos,
          registro: registro,
          veiculoInicial: _veiculo,
          aoSalvar: widget.aoSalvar,
        ),
      ),
    );
    if (!mounted || salvo != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Manutenção salva com sucesso!')),
    );
  }

  Future<void> _excluir(Manutencao m) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir manutenção?'),
        content: Text('Excluir ${m.tipo} de ${dataBr(m.data)}?'),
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
    final sucesso = await widget.aoExcluir(m.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sucesso
              ? 'Manutenção excluída com sucesso!'
              : 'Não foi possível excluir. Tente novamente.',
        ),
      ),
    );
  }

  Widget _card(Manutencao m) {
    final s = _situacao(m);
    final cor = s == SituacaoRevisao.vencida
        ? Colors.red
        : s == SituacaoRevisao.proxima
        ? Colors.orange
        : null;
    return Card(
      key: ValueKey(m.id),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(m.tipo, style: Theme.of(context).textTheme.titleMedium),
            Text(_nome(m.veiculoId)),
            Text('${dataBr(m.data)} • ${m.quilometragem} km'),
            Text(
              moedaBr(m.valor),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (m.oficina.isNotEmpty) Text('Oficina: ${m.oficina}'),
            if (m.observacoes.isNotEmpty) Text(m.observacoes),
            if (m.proximaData != null)
              Text('Próxima data: ${dataBr(m.proximaData!)}'),
            if (m.proximoKm != null)
              Text('Próxima quilometragem: ${m.proximoKm} km'),
            Text(
              _rotulo(s),
              style: TextStyle(color: cor, fontWeight: FontWeight.bold),
            ),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: widget.ocupado ? null : () => _abrir(m),
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar'),
                ),
                TextButton.icon(
                  onPressed: widget.ocupado ? null : () => _excluir(m),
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

  @override
  Widget build(BuildContext context) {
    final historico = widget.registros
        .where((m) => _veiculo == null || m.veiculoId == _veiculo)
        .toList();
    final periodo = historico
        .where(
          (m) =>
              _periodo == null ||
              (!m.data.isBefore(_periodo!.start) &&
                  !m.data.isAfter(_periodo!.end)),
        )
        .toList();
    final lista = periodo.where((m) => !_somenteAlertas || _alerta(m)).toList()
      ..sort((a, b) => Manutencao.comparar(b, a));
    final total = periodo.fold<double>(0, (s, m) => s + m.valor);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          onPressed: widget.ocupado || widget.veiculos.isEmpty
              ? null
              : () => _abrir(),
          icon: const Icon(Icons.add),
          label: const Text('Nova manutenção'),
        ),
        if (widget.veiculos.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Cadastre um veículo antes de registrar manutenções.'),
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
          titulo: 'Gastos no período',
          valor: moedaBr(total),
        ),
        CardResumo(
          icone: Icons.event,
          cor: Colors.orange,
          titulo: 'Revisões próximas ou vencidas (todo o histórico)',
          valor: '${historico.where(_alerta).length}',
        ),
        SwitchListTile(
          title: const Text('Mostrar apenas alertas no período'),
          value: _somenteAlertas,
          onChanged: (v) => setState(() => _somenteAlertas = v),
        ),
        const Text(
          'Alertas: até 30 dias ou 500 km antes do prazo. Apenas o último serviço de cada tipo gera alertas.',
        ),
        const SizedBox(height: 12),
        Text(
          '${lista.length} manutenção(ões)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (lista.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Nenhuma manutenção encontrada.'),
          ),
        ...lista.map(_card),
      ],
    );
  }
}
