import 'package:material_ui/material_ui.dart';

import '../models/veiculo.dart';
import '../widgets/card_veiculo.dart';
import 'tela_cadastro_veiculo.dart';

class TelaVeiculos extends StatefulWidget {
  final List<Veiculo> veiculos;
  final Future<bool> Function(Veiculo) aoSalvar;
  final Future<bool> Function(String) aoExcluir;
  final bool ocupado;
  final bool Function(String)? temAbastecimentos;
  final bool Function(String)? temManutencoes;

  const TelaVeiculos({
    super.key,
    required this.veiculos,
    required this.aoSalvar,
    required this.aoExcluir,
    required this.ocupado,
    this.temAbastecimentos,
    this.temManutencoes,
  });

  @override
  State<TelaVeiculos> createState() => _TelaVeiculosState();
}

class _TelaVeiculosState extends State<TelaVeiculos> {
  String _pesquisa = '';

  Future<void> _abrirCadastro([Veiculo? veiculo]) async {
    final salvo = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TelaCadastroVeiculo(
          veiculo: veiculo,
          veiculos: widget.veiculos,
          aoSalvar: widget.aoSalvar,
        ),
      ),
    );
    if (!mounted || salvo != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          veiculo == null
              ? 'Veículo cadastrado com sucesso!'
              : 'Veículo atualizado com sucesso!',
        ),
      ),
    );
  }

  Future<void> _confirmarExclusao(Veiculo veiculo) async {
    if (widget.temAbastecimentos?.call(veiculo.id) == true ||
        widget.temManutencoes?.call(veiculo.id) == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Exclua primeiro os abastecimentos e manutenções vinculados a este veículo.',
          ),
        ),
      );
      return;
    }
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir veículo?'),
        content: Text(
          'Deseja excluir ${veiculo.nome}? Esta ação não pode ser desfeita.',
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
    if (!mounted || confirmou != true) return;
    final sucesso = await widget.aoExcluir(veiculo.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sucesso
              ? 'Veículo excluído com sucesso!'
              : 'Não foi possível excluir. Tente novamente.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final termo = _pesquisa.trim().toLowerCase();
    final placa = termo.replaceAll('-', '').replaceAll(' ', '');
    final filtrados =
        widget.veiculos
            .where(
              (v) =>
                  v.nome.toLowerCase().contains(termo) ||
                  (placa.isNotEmpty && v.placa.toLowerCase().contains(placa)) ||
                  v.ano.toString().contains(termo),
            )
            .toList()
          ..sort(
            (a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()),
          );

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            decoration: const InputDecoration(
              labelText: 'Pesquisar veículos',
              hintText: 'Marca, modelo, placa ou ano',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (valor) => setState(() => _pesquisa = valor),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: widget.ocupado ? null : () => _abrirCadastro(),
            icon: const Icon(Icons.add),
            label: const Text('Novo veículo'),
          ),
          if (widget.ocupado) const LinearProgressIndicator(),
          const SizedBox(height: 12),
          Text('${filtrados.length} veículo(s) encontrado(s)'),
          const SizedBox(height: 8),
          Expanded(
            child: filtrados.isEmpty
                ? Center(
                    child: Text(
                      widget.veiculos.isEmpty
                          ? 'Nenhum veículo cadastrado.'
                          : 'Nenhum veículo encontrado.',
                    ),
                  )
                : ListView.builder(
                    itemCount: filtrados.length,
                    itemBuilder: (context, indice) {
                      final v = filtrados[indice];
                      return CardVeiculo(
                        key: ValueKey(v.id),
                        veiculo: v,
                        aoEditar: widget.ocupado
                            ? null
                            : () => _abrirCadastro(v),
                        aoExcluir: widget.ocupado
                            ? null
                            : () => _confirmarExclusao(v),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
