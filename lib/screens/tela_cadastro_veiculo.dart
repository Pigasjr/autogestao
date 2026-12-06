import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/veiculo.dart';
import 'tela_busca_fipe.dart';

class TelaCadastroVeiculo extends StatefulWidget {
  final Veiculo? veiculo;
  final List<Veiculo> veiculos;
  final Future<bool> Function(Veiculo) aoSalvar;

  const TelaCadastroVeiculo({
    super.key,
    this.veiculo,
    required this.veiculos,
    required this.aoSalvar,
  });

  @override
  State<TelaCadastroVeiculo> createState() => _TelaCadastroVeiculoState();
}

class _TelaCadastroVeiculoState extends State<TelaCadastroVeiculo> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _marca;
  late final TextEditingController _modelo;
  late final TextEditingController _ano;
  late final TextEditingController _placa;
  late final TextEditingController _km;
  late String _combustivel;
  bool _salvando = false;
  final _combustiveis = [
    'Gasolina',
    'Etanol',
    'Flex',
    'Diesel',
    'GNV',
    'Elétrico',
    'Híbrido',
  ];

  @override
  void initState() {
    super.initState();
    final v = widget.veiculo;
    _marca = TextEditingController(text: v?.marca ?? '');
    _modelo = TextEditingController(text: v?.modelo ?? '');
    _ano = TextEditingController(text: v?.ano.toString() ?? '');
    _placa = TextEditingController(text: v?.placa ?? '');
    _km = TextEditingController(text: v?.quilometragem.toString() ?? '');
    _combustivel = v?.combustivel ?? 'Gasolina';
  }

  @override
  void dispose() {
    _marca.dispose();
    _modelo.dispose();
    _ano.dispose();
    _placa.dispose();
    _km.dispose();
    super.dispose();
  }

  String? _obrigatorio(String? valor) {
    return (valor ?? '').trim().isEmpty ? 'Preencha este campo.' : null;
  }

  String _normalizarPlaca(String valor) =>
      valor.trim().toUpperCase().replaceAll('-', '').replaceAll(' ', '');

  String? _validarPlaca(String? valor) {
    final placa = _normalizarPlaca(valor ?? '');
    // Aceita placas brasileiras antigas e do padrao Mercosul.
    if (!RegExp(r'^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$').hasMatch(placa)) {
      return 'Informe uma placa válida (ABC1234 ou ABC1D23).';
    }
    if (widget.veiculos.any(
      (v) => v.placa == placa && v.id != widget.veiculo?.id,
    )) {
      return 'Esta placa já está cadastrada.';
    }
    return null;
  }

  Future<void> _buscarFipe() async {
    FocusScope.of(context).unfocus();
    final selecao = await Navigator.of(context).push<SelecaoFipe>(
      MaterialPageRoute(builder: (_) => const TelaBuscaFipe()),
    );
    if (!mounted || selecao == null) return;
    _marca.text = selecao.marca;
    _modelo.text = selecao.modelo;
  }

  Future<void> _salvar() async {
    if (_salvando || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final v = Veiculo(
      id:
          widget.veiculo?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      marca: _marca.text.trim(),
      modelo: _modelo.text.trim(),
      ano: int.parse(_ano.text.trim()),
      placa: _normalizarPlaca(_placa.text),
      combustivel: _combustivel,
      quilometragem: int.parse(_km.text.trim()),
    );
    setState(() => _salvando = true);
    final sucesso = await widget.aoSalvar(v);
    if (!mounted) return;
    setState(() => _salvando = false);
    if (sucesso) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar. Tente novamente.'),
        ),
      );
    }
  }

  InputDecoration _decoracao(String titulo, IconData icone) => InputDecoration(
    labelText: titulo,
    prefixIcon: Icon(icone),
    border: const OutlineInputBorder(),
  );

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_salvando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.veiculo == null ? 'Novo veículo' : 'Editar veículo',
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    OutlinedButton.icon(
                      onPressed: _salvando ? null : _buscarFipe,
                      icon: const Icon(Icons.search),
                      label: const Text('Buscar marca e modelo na FIPE'),
                    ),
                    const SizedBox(height: 8),
                    const Text('Ou preencha os dados manualmente.'),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _marca,
                      enabled: !_salvando,
                      decoration: _decoracao('Marca', Icons.directions_car),
                      validator: _obrigatorio,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _modelo,
                      enabled: !_salvando,
                      decoration: _decoracao('Modelo', Icons.car_rental),
                      validator: _obrigatorio,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _ano,
                      enabled: !_salvando,
                      decoration: _decoracao(
                        'Ano de fabricação',
                        Icons.calendar_today,
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      validator: (valor) {
                        final ano = int.tryParse(valor ?? '');
                        if (ano == null ||
                            ano < 1886 ||
                            ano > DateTime.now().year) {
                          return 'Informe um ano de fabricação válido.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _placa,
                      enabled: !_salvando,
                      decoration: _decoracao('Placa', Icons.pin),
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [LengthLimitingTextInputFormatter(8)],
                      validator: _validarPlaca,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _combustivel,
                      decoration: _decoracao(
                        'Combustível',
                        Icons.local_gas_station,
                      ),
                      isExpanded: true,
                      items: _combustiveis
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: _salvando
                          ? null
                          : (valor) {
                              if (valor != null) {
                                setState(() => _combustivel = valor);
                              }
                            },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _km,
                      enabled: !_salvando,
                      decoration: _decoracao(
                        'Quilometragem atual (km)',
                        Icons.speed,
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(9),
                      ],
                      validator: (valor) {
                        final km = int.tryParse(valor ?? '');
                        return km == null || km < 0
                            ? 'Informe uma quilometragem válida.'
                            : null;
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _salvando ? null : _salvar,
                      icon: _salvando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: Text(_salvando ? 'Salvando...' : 'Salvar veículo'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
