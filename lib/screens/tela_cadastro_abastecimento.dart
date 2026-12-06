import 'package:material_ui/material_ui.dart';

import '../models/abastecimento.dart';
import '../models/veiculo.dart';
import '../widgets/formatacao.dart';

class TelaCadastroAbastecimento extends StatefulWidget {
  final List<Veiculo> veiculos;
  final List<Abastecimento> registros;
  final Abastecimento? registro;
  final String? veiculoInicial;
  final Future<bool> Function(Abastecimento) aoSalvar;
  const TelaCadastroAbastecimento({
    super.key,
    required this.veiculos,
    required this.registros,
    this.registro,
    this.veiculoInicial,
    required this.aoSalvar,
  });

  @override
  State<TelaCadastroAbastecimento> createState() =>
      _TelaCadastroAbastecimentoState();
}

class _TelaCadastroAbastecimentoState extends State<TelaCadastroAbastecimento> {
  final _form = GlobalKey<FormState>();
  late String _veiculoId;
  late String _combustivel;
  late DateTime _data;
  late bool _completo;
  bool _salvando = false;
  late final TextEditingController _km, _litros, _preco, _posto, _obs;
  static const _tipos = ['Gasolina', 'Etanol', 'Diesel', 'Outros (líquido)'];

  String _tipoPadrao(Veiculo v) =>
      _tipos.contains(v.combustivel) ? v.combustivel : 'Gasolina';

  @override
  void initState() {
    super.initState();
    final a = widget.registro;
    _veiculoId =
        a?.veiculoId ?? widget.veiculoInicial ?? widget.veiculos.first.id;
    final v = widget.veiculos.firstWhere((v) => v.id == _veiculoId);
    _combustivel = a?.combustivel ?? _tipoPadrao(v);
    _data = a?.data ?? DateUtils.dateOnly(DateTime.now());
    _completo = a?.tanqueCompleto ?? true;
    _km = TextEditingController(
      text: a?.quilometragem.toString() ?? v.quilometragem.toString(),
    );
    _litros = TextEditingController(
      text: a == null ? '' : decimalBr(a.litros, 3),
    );
    _preco = TextEditingController(
      text: a == null ? '' : decimalBr(a.precoLitro, 3),
    );
    _posto = TextEditingController(text: a?.posto ?? '');
    _obs = TextEditingController(text: a?.observacoes ?? '');
  }

  @override
  void dispose() {
    for (final c in [_km, _litros, _preco, _posto, _obs]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _numero(String? valor) =>
      double.tryParse((valor ?? '').trim().replaceAll(',', '.'));
  String? _validarDecimal(String? valor) {
    final n = _numero(valor);
    if (!RegExp(r'^\d+([.,]\d{1,3})?$').hasMatch((valor ?? '').trim()) ||
        n == null ||
        !n.isFinite ||
        n <= 0 ||
        n > 100000) {
      return 'Informe um valor positivo com até 3 casas decimais (máx. 100000).';
    }
    return null;
  }

  String? _validarKm(String? valor) {
    final km = int.tryParse((valor ?? '').trim());
    if (km == null || km < 0 || km > 99999999) {
      return 'Informe uma quilometragem válida.';
    }
    for (final a in widget.registros) {
      if (a.veiculoId != _veiculoId || a.id == widget.registro?.id) continue;
      if ((a.data.isBefore(_data) && a.quilometragem > km) ||
          (a.data.isAfter(_data) && a.quilometragem < km)) {
        return 'Quilometragem incompatível com o histórico.';
      }
    }
    return null;
  }

  Future<void> _escolherData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(1900),
      lastDate: DateUtils.dateOnly(DateTime.now()),
    );
    if (!mounted || data == null) return;
    setState(() => _data = data);
  }

  Future<void> _salvar() async {
    if (_salvando || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final registro = Abastecimento(
      id:
          widget.registro?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      veiculoId: _veiculoId,
      data: _data,
      quilometragem: int.parse(_km.text.trim()),
      combustivel: _combustivel,
      posto: _posto.text.trim(),
      litros: _numero(_litros.text)!,
      precoLitro: _numero(_preco.text)!,
      tanqueCompleto: _completo,
      observacoes: _obs.text.trim(),
    );
    setState(() => _salvando = true);
    var sucesso = false;
    try {
      sucesso = await widget.aoSalvar(registro);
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
    final litros = _numero(_litros.text) ?? 0;
    final preco = _numero(_preco.text) ?? 0;
    final total =
        litros.isFinite &&
            preco.isFinite &&
            litros > 0 &&
            preco > 0 &&
            litros <= 100000 &&
            preco <= 100000
        ? litros * preco
        : 0.0;
    return PopScope(
      canPop: !_salvando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.registro == null
                ? 'Novo abastecimento'
                : 'Editar abastecimento',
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
                            final v = widget.veiculos.firstWhere(
                              (v) => v.id == id,
                            );
                            setState(() {
                              _veiculoId = id;
                              _km.text = v.quilometragem.toString();
                              _combustivel = _tipoPadrao(v);
                            });
                          },
                    validator: (id) =>
                        id == null ? 'Selecione o veículo.' : null,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _salvando ? null : _escolherData,
                    icon: const Icon(Icons.calendar_today),
                    label: Text('Data: ${dataBr(_data)}'),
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
                  DropdownButtonFormField<String>(
                    key: ValueKey(_combustivel),
                    initialValue: _combustivel,
                    isExpanded: true,
                    decoration: _dec('Combustível', Icons.local_gas_station),
                    items: _tipos
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: _salvando
                        ? null
                        : (t) {
                            if (t != null) setState(() => _combustivel = t);
                          },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _litros,
                    enabled: !_salvando,
                    decoration: _dec('Quantidade de litros', Icons.water_drop),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: _validarDecimal,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _preco,
                    enabled: !_salvando,
                    decoration: _dec('Preço por litro (R\$)', Icons.payments),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: _validarDecimal,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      title: const Text('Valor total'),
                      subtitle: Text(
                        moedaBr(total),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Tanque completo'),
                    subtitle: const Text('Marque se encheu o tanque.'),
                    value: _completo,
                    onChanged: _salvando
                        ? null
                        : (v) => setState(() => _completo = v),
                  ),
                  TextFormField(
                    controller: _posto,
                    enabled: !_salvando,
                    decoration: _dec('Posto (opcional)', Icons.place),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _obs,
                    enabled: !_salvando,
                    decoration: _dec('Observações (opcional)', Icons.notes),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _salvando ? null : _salvar,
                    icon: const Icon(Icons.save),
                    label: Text(
                      _salvando ? 'Salvando...' : 'Salvar abastecimento',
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
