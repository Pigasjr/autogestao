import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/abastecimento.dart';
import '../models/manutencao.dart';
import '../models/veiculo.dart';
import '../widgets/formatacao.dart';
import 'relatorio_service.dart';

class PdfService {
  static String _mes(DateTime data) =>
      '${data.month.toString().padLeft(2, '0')}/${data.year}';

  // Gera o documento com exatamente os mesmos filtros do painel.
  static Future<Uint8List> gerar({
    required List<Veiculo> veiculos,
    required List<Abastecimento> abastecimentos,
    required List<Manutencao> manutencoes,
    required DateTime referencia,
    required int quantidadeMeses,
    String? veiculoId,
  }) async {
    final resumo = RelatorioService.calcular(
      abastecimentos: abastecimentos,
      manutencoes: manutencoes,
      referencia: referencia,
      quantidadeMeses: quantidadeMeses,
      veiculoId: veiculoId,
    );
    final nomes = {for (final v in veiculos) v.id: '${v.nome} - ${v.placa}'};
    final todos = quantidadeMeses == RelatorioService.todosPeriodos;
    final inicio = resumo.meses.first.mes;
    final ultimo = resumo.meses.last.mes;
    final fim = DateTime(ultimo.year, ultimo.month + 1);
    bool inclui(String id, DateTime data) =>
        (veiculoId == null || id == veiculoId) &&
        (todos || (!data.isBefore(inicio) && data.isBefore(fim)));
    final abastecidos =
        abastecimentos.where((a) => inclui(a.veiculoId, a.data)).toList()
          ..sort(Abastecimento.comparar);
    final servicos =
        manutencoes.where((m) => inclui(m.veiculoId, m.data)).toList()
          ..sort(Manutencao.comparar);
    final consumo = resumo.consumo;
    final documento = pw.Document();
    final azul = PdfColor.fromInt(0xFF1565C0);
    pw.Widget titulo(String texto) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 16, bottom: 7),
      child: pw.Text(
        texto,
        style: pw.TextStyle(
          fontSize: 13,
          fontWeight: pw.FontWeight.bold,
          color: azul,
        ),
      ),
    );
    pw.Widget tabela(List<String> cabecalho, List<List<String>> dados) =>
        pw.TableHelper.fromTextArray(
          headers: cabecalho,
          data: dados,
          headerDecoration: pw.BoxDecoration(color: azul),
          headerStyle: pw.TextStyle(
            color: PdfColors.white,
            fontWeight: pw.FontWeight.bold,
            fontSize: 9,
          ),
          cellStyle: const pw.TextStyle(fontSize: 9),
          cellPadding: const pw.EdgeInsets.all(6),
          columnWidths: cabecalho.length == 2
              ? const {0: pw.FlexColumnWidth(3), 1: pw.FlexColumnWidth(2)}
              : const {
                  0: pw.FlexColumnWidth(3),
                  1: pw.FlexColumnWidth(2),
                  2: pw.FlexColumnWidth(1.5),
                  3: pw.FlexColumnWidth(1.5),
                },
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
        );
    documento.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(34),
        maxPages: 1000,
        header: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 9),
          child: pw.Text(
            'AUTOGESTÃO  |  Relatório de despesas',
            style: pw.TextStyle(
              fontSize: 17,
              fontWeight: pw.FontWeight.bold,
              color: azul,
            ),
          ),
        ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Página ${context.pageNumber} de ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ),
        build: (context) => [
          pw.Text(
            'Veículo: ${veiculoId == null ? 'Todos os veículos' : (nomes[veiculoId] ?? 'Veículo não identificado')}',
          ),
          pw.Text(
            todos
                ? 'Período: Todos os períodos (${_mes(inicio)} a ${_mes(ultimo)})'
                : 'Período: ${_mes(inicio)} a ${_mes(ultimo)} (inclui o mês atual da consulta)',
          ),
          pw.Text('Emissão: ${dataBr(referencia)}'),
          titulo('Resumo financeiro'),
          tabela(
            ['Indicador', 'Resultado'],
            [
              ['Total de despesas', moedaBr(resumo.total)],
              ['Combustível', moedaBr(resumo.combustivel)],
              ['Manutenção', moedaBr(resumo.manutencao)],
              ['Volume abastecido', '${decimalBr(resumo.litros)} L'],
              [
                'Abastecimentos / manutenções',
                '${resumo.quantidadeAbastecimentos} / ${resumo.quantidadeManutencoes}',
              ],
              [
                'Consumo médio estimado',
                consumo.kmPorLitro == null
                    ? 'Sem dados suficientes'
                    : '${decimalBr(consumo.kmPorLitro!)} km/L',
              ],
              [
                'Custo médio de combustível por km',
                consumo.custoPorKm == null
                    ? 'Sem dados suficientes'
                    : '${moedaBr(consumo.custoPorKm!)}/km',
              ],
            ],
          ),
          pw.SizedBox(height: 7),
          pw.Text(
            'Consumo e custo/km consideram intervalos entre tanques cheios encerrados no período; não incluem gastos de manutenção.',
            style: const pw.TextStyle(fontSize: 9),
          ),
          titulo('Despesas mensais'),
          if (todos)
            pw.Text(
              'Meses com registros e mês atual.',
              style: const pw.TextStyle(fontSize: 9),
            ),
          tabela(
            ['Mês', 'Combustível', 'Manutenção', 'Total'],
            [
              for (final mes in resumo.meses)
                [
                  _mes(mes.mes),
                  moedaBr(mes.combustivel),
                  moedaBr(mes.manutencao),
                  moedaBr(mes.total),
                ],
            ],
          ),
          titulo('Histórico de abastecimentos'),
          if (abastecidos.isEmpty)
            pw.Text('Nenhum abastecimento no período.')
          else
            tabela(
              ['Data / veículo', 'Combustível / litros', 'Km', 'Total'],
              [
                for (final a in abastecidos)
                  [
                    '${dataBr(a.data)}\n${nomes[a.veiculoId] ?? 'Veículo não identificado'}',
                    '${a.combustivel}\n${decimalBr(a.litros)} L',
                    '${a.quilometragem}',
                    moedaBr(a.valorTotal),
                  ],
              ],
            ),
          titulo('Histórico de manutenções'),
          if (servicos.isEmpty)
            pw.Text('Nenhuma manutenção no período.')
          else
            tabela(
              ['Data / veículo', 'Serviço', 'Km', 'Valor'],
              [
                for (final m in servicos)
                  [
                    '${dataBr(m.data)}\n${nomes[m.veiculoId] ?? 'Veículo não identificado'}',
                    m.tipo,
                    '${m.quilometragem}',
                    moedaBr(m.valor),
                  ],
              ],
            ),
        ],
      ),
    );
    return documento.save();
  }
}
