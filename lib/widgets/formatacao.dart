String decimalBr(double valor, [int casas = 2]) =>
    valor.toStringAsFixed(casas).replaceAll('.', ',');
String moedaBr(double valor) => 'R\$ ${decimalBr(valor)}';
String dataBr(DateTime data) =>
    '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
