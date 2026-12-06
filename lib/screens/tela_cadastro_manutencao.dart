import 'package:material_ui/material_ui.dart';

import '../models/manutencao.dart';
import '../models/veiculo.dart';
import '../widgets/formatacao.dart';

class TelaCadastroManutencao extends StatefulWidget {
  final List<Veiculo> veiculos;
  final Manutencao? registro;
  final String? veiculoInicial;
  final Future<bool> Function(Manutencao) aoSalvar;
  const TelaCadastroManutencao({
    super.key,
    required this.veiculos,
    this.registro,
    this.veiculoInicial,
    required this.aoSalvar,
  });

  @override
  State<TelaCadastroManutencao> createState() => _TelaCadastroManutencaoState();
}

class _TelaCadastroManutencaoState extends State<TelaCadastroManutencao> {
  static const _tipos = [
    'Troca de óleo',
    'Filtros',
    'Pneus',
    'Freios',
    'Revisão geral',
    'Bateria',
    'Suspensão',
    'Outros',
  ];
  final _form = GlobalKey<FormState>();
  late String _veiculoId, _tipo;
  late DateTime _data;
  DateTime? _proximaData;
  late final TextEditingController _km, _valor, _oficina, _obs, _proximoKm;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    final m = widget.registro;
    _veiculoId =
        m?.veiculoId ?? widget.veiculoInicial ?? widget.veiculos.first.id;
    final v = widget.veiculos.firstWhere((v) => v.id == _veiculoId);
    _tipo = m?.tipo ?? _tipos.first;
    _data = m?.data ?? DateUtils.dateOnly(DateTime.now());
    _proximaData = m?.proximaData;
    _km = TextEditingController(
      text: (m?.quilometragem ?? v.quilometragem).toString(),
    );
    _valor = TextEditingController(text: m == null ? '' : decimalBr(m.valor));
    _oficina = TextEditingController(text: m?.oficina ?? '');
    _obs = TextEditingController(text: m?.observacoes ?? '');
    _proximoKm = TextEditingController(text: m?.proximoKm?.toString() ?? '');
  }

  @override
  void dispose() {
    for (final c in [_km, _valor, _oficina, _obs, _proximoKm]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validarKm(String? texto) {
    final n = int.tryParse((texto ?? '').trim());
    return n == null || n < 0 || n > 99999999
        ? 'Informe uma quilometragem válida.'
        : null;
  }

  String? _validarProximoKm(String? texto) {
    if ((texto ?? '').trim().isEmpty) return null;
    final erro = _validarKm(texto);
    if (erro != null) return erro;
    final atual = int.tryParse(_km.text.trim());
    if (atual == null || int.parse(texto!.trim()) <= atual) {
      return 'Deve ser maior que a quilometragem do serviço.';
    }
    return null;
  }

  double? _numero(String? texto) =>
      double.tryParse((texto ?? '').trim().replaceAll(',', '.'));
  String? _validarValor(String? texto) {
    final n = _numero(texto);
    if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch((texto ?? '').trim()) ||
        n == null ||
        !n.isFinite ||
        n < 0 ||
        n > 10000000) {
      return 'Informe um valor de 0 a 10000000, com até 2 decimais.';
    }
    return null;
  }

  Future<void> _selecionarData({bool proxima = false}) async {
    final hoje = DateUtils.dateOnly(DateTime.now());
    final primeira = proxima
        ? DateTime(_data.year, _data.month, _data.day + 1)
        : DateTime(1900);
    final ultima = proxima ? DateTime(hoje.year + 20, 12, 31) : hoje;
    final inicial = proxima
        ? (_proximaData ?? DateTime(hoje.year, hoje.month + 6, hoje.day))
        : _data;
    final selecionada = await showDatePicker(
      context: context,
      initialDate: inicial.isBefore(primeira) ? primeira : inicial,
      firstDate: primeira,
      lastDate: ultima,
    );
    if (!mounted || selecionada == null) return;
    setState(() {
      if (proxima) {
        _proximaData = selecionada;
      } else {
        _data = selecionada;
        if (_proximaData != null && !_proximaData!.isAfter(_data)) {
          _proximaData = null;
        }
      }
    });
  }

  Future<void> _salvar() async {
    if (_salvando || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final m = Manutencao(
      id:
          widget.registro?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      veiculoId: _veiculoId,
      tipo: _tipo,
      data: _data,
      quilometragem: int.parse(_km.text.trim()),
      valor: _numero(_valor.text)!,
      oficina: _oficina.text.trim(),
      observacoes: _obs.text.trim(),
      proximaData: _proximaData,
      proximoKm: int.tryParse(_proximoKm.text.trim()),
    );
    setState(() => _salvando = true);
    var sucesso = false;
    try {
      sucesso = await widget.aoSalvar(m);
    } catch (_) {
      sucesso = false;
    }
    if (!mounted) return;
    setState(() => _salvando = false);
    if (sucesso) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar. Tente novamente.'),
        ),
      );
    }
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    border: const OutlineInputBorder(),
  );

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_salvando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.registro == null ? 'Nova manutenção' : 'Editar manutenção',
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _veiculoId,
                    isExpanded: true,
                    decoration: _dec('Veículo', Icons.directions_car),
                    items: widget.veiculos
                        .map(
                          (v) => DropdownMenuItem(
                            value: v.id,
                            child: Text(
                              '${v.nome} - ${v.placa}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _salvando
                        ? null
                        : (id) {
                            if (id == null) return;
                            setState(() {
                              _veiculoId = id;
                              _km.text = widget.veiculos
                                  .firstWhere((v) => v.id == id)
                                  .quilometragem
                                  .toString();
                              _proximoKm.clear();
                            });
                          },
                    validator: (id) =>
                        id == null ? 'Selecione o veículo.' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _tipo,
                    isExpanded: true,
                    decoration: _dec('Tipo de manutenção', Icons.build),
                    items: _tipos
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: _salvando
                        ? null
                        : (t) {
                            if (t != null) setState(() => _tipo = t);
                          },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _salvando ? null : () => _selecionarData(),
                    icon: const Icon(Icons.calendar_today),
                    label: Text('Data do serviço: ${dataBr(_data)}'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _km,
                    enabled: !_salvando,
                    decoration: _dec('Quilometragem (km)', Icons.speed),
                    keyboardType: TextInputType.number,
                    validator: _validarKm,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _valor,
                    enabled: !_salvando,
                    decoration: _dec('Valor (R\$)', Icons.payments),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: _validarValor,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _oficina,
                    enabled: !_salvando,
                    decoration: _dec('Oficina (opcional)', Icons.place),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _obs,
                    enabled: !_salvando,
                    decoration: _dec('Observações (opcional)', Icons.notes),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Próxima revisão (opcional)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Text(
                    'Informe a data, a quilometragem ou ambas. Use os intervalos recomendados para seu veículo.',
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _salvando
                        ? null
                        : () => _selecionarData(proxima: true),
                    icon: const Icon(Icons.event),
                    label: Text(
                      _proximaData == null
                          ? 'Definir próxima data'
                          : dataBr(_proximaData!),
                    ),
                  ),
                  if (_proximaData != null)
                    TextButton(
                      onPressed: _salvando
                          ? null
                          : () => setState(() => _proximaData = null),
                      child: const Text('Remover próxima data'),
                    ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _proximoKm,
                    enabled: !_salvando,
                    decoration: _dec('Próxima quilometragem (km)', Icons.speed),
                    keyboardType: TextInputType.number,
                    validator: _validarProximoKm,
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _salvando ? null : _salvar,
                    icon: const Icon(Icons.save),
                    label: Text(
                      _salvando ? 'Salvando...' : 'Salvar manutenção',
                    ),
                  ),
                  if (_salvando) const LinearProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
