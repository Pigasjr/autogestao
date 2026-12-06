String decimalBr(double valor, [int casas = 2]) =>
    valor.toStringAsFixed(casas).replaceAll('.', ',');
// Agrupa milhares apenas na exibição monetária. decimalBr continua sem
// separadores de milhares para não alterar a leitura dos formulários.
String moedaBr(double valor) {
  final partes = decimalBr(valor).split(',');
  final inteiro = partes.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'R\$ $inteiro${partes.length > 1 ? ',${partes[1]}' : ''}';
}

String dataBr(DateTime data) =>
    '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
