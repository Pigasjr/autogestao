import 'package:material_ui/material_ui.dart';

import '../models/opcao_fipe.dart';
import '../services/fipe_service.dart';

class SelecaoFipe {
  final String marca;
  final String modelo;

  const SelecaoFipe({required this.marca, required this.modelo});
}

class TelaBuscaFipe extends StatefulWidget {
  final FipeService servico;

  const TelaBuscaFipe({super.key, this.servico = const FipeService()});

  @override
  State<TelaBuscaFipe> createState() => _TelaBuscaFipeState();
}

class _TelaBuscaFipeState extends State<TelaBuscaFipe> {
  final _pesquisa = TextEditingController();
  List<OpcaoFipe> _opcoes = [];
  OpcaoFipe? _marca;
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _pesquisa.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
      _opcoes = [];
    });
    try {
      final marca = _marca;
      final dados = marca == null
          ? await widget.servico.buscarMarcas()
          : await widget.servico.buscarModelos(marca.codigo);
      if (!mounted) return;
      setState(() => _opcoes = dados);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erro =
            'Não foi possível consultar a FIPE. Verifique a conexão ou '
            'volte para preencher os dados manualmente.';
      });
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  void _escolher(OpcaoFipe opcao) {
    final marca = _marca;
    if (marca == null) {
      setState(() => _marca = opcao);
      _pesquisa.clear();
      _carregar();
    } else {
      Navigator.of(context)
          .pop(SelecaoFipe(marca: marca.nome, modelo: opcao.nome));
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtradas = _opcoes
        .where(
          (opcao) => opcao.nome.toLowerCase().contains(
            _pesquisa.text.trim().toLowerCase(),
          ),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar na FIPE')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _marca == null
                        ? '1. Escolha a marca'
                        : '2. Escolha o modelo — ${_marca!.nome}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (_marca != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: _carregando
                            ? null
                            : () {
                                setState(() => _marca = null);
                                _pesquisa.clear();
                                _carregar();
                              },
                        child: const Text('Trocar marca'),
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pesquisa,
                    enabled: !_carregando && _erro == null,
                    decoration: InputDecoration(
                      labelText: _marca == null
                          ? 'Pesquisar marca'
                          : 'Pesquisar modelo',
                      prefixIcon: const Icon(Icons.search),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _carregando
                        ? const Center(child: CircularProgressIndicator())
                        : _erro != null
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(_erro!, textAlign: TextAlign.center),
                                TextButton(
                                  onPressed: _carregar,
                                  child: const Text('Tentar novamente'),
                                ),
                              ],
                            ),
                          )
                        : filtradas.isEmpty
                        ? const Center(
                            child: Text('Nenhum resultado encontrado.'),
                          )
                        : ListView.separated(
                            itemCount: filtradas.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, indice) => ListTile(
                              title: Text(filtradas[indice].nome),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => _escolher(filtradas[indice]),
                            ),
                          ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Preencher manualmente'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
