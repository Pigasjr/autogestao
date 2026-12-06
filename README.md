# AutoGestão

Aplicativo Flutter para controle de veículos, abastecimentos, manutenções e despesas. Desenvolvido para o trabalho final da disciplina de Programação Móvel, no curso de Ciência da Computação do IFRS.

## Problema, público-alvo e objetivo

Motoristas e proprietários de veículos frequentemente registram despesas e revisões em lugares diferentes ou não mantêm um histórico. O AutoGestão centraliza essas informações para facilitar o acompanhamento dos gastos, a consulta de abastecimentos e a identificação de revisões próximas ou vencidas. Destina-se a proprietários e condutores que desejam administrar um ou mais veículos sem depender de uma conta online.

## Integrante

- José Roberto de Souza Silva Junior

## Funcionalidades

- Início com resumo de veículos e despesas acumuladas.
- Cadastro, consulta, edição, exclusão e pesquisa de veículos; validação de placa e demais campos.
- Consulta de marcas e modelos de automóveis na API FIPE, com alternativa de preenchimento manual.
- Cadastro, edição, exclusão e filtros de abastecimentos; cálculo de valor, consumo médio e custo de combustível por quilômetro.
- Cadastro, edição, exclusão e filtros de manutenções; registro da próxima revisão por data e/ou quilometragem.
- Alertas internos de revisão próxima (até 30 dias ou 500 km) e vencida; a maior quilometragem registrada é usada para avaliar os prazos.
- Relatórios de despesas por veículo e período (todos os períodos ou últimos 3, 6 ou 12 meses).
- Gráfico interativo de gastos mensais: tocar em um mês mostra seus detalhes.
- Exportação do relatório filtrado em PDF, com totais, despesas mensais e históricos.
- Tema claro/escuro com preferência salva localmente; calendários em português do Brasil.

## Tecnologias e dependências

Flutter, Dart, Material Design (`material_ui`), `shared_preferences` (persistência local), `http` (API REST), `pdf` (geração de PDF), `printing` (download ou compartilhamento), `flutter_test` (testes automatizados), Git e GitHub. Consulte `pubspec.yaml` e `pubspec.lock` para as versões das dependências.

## Estrutura do projeto

```text
lib/
  main.dart                 # aplicativo, tema, navegação e estado principal
  models/                   # Veiculo, Abastecimento, Manutencao e OpcaoFipe
  screens/                  # telas, formulários e busca FIPE
  services/                 # armazenamento, FIPE, consumo, revisões, relatórios e PDF
  widgets/                  # cards, gráfico interativo e formatação
test/                       # testes unitários e de widgets
docs/                       # diagrama e capturas de tela
```

## Ambiente e execução

- Flutter: 3.50.2 (canal stable).
- Dart: 3.14.2.
- DevTools: 2.61.0.
- Plataforma de execução: Flutter Web.
- Navegador: Google Chrome.
- Ambiente de desenvolvimento: Visual Studio Code.
- Sistema operacional: Windows.
- O projeto utiliza o pacote `material_ui`; utilize a versão do Flutter indicada acima ou outra versão compatível com as dependências declaradas.

Pré-requisitos: Flutter SDK instalado, Git e Chrome. Execute em um terminal:

```bash
git clone https://github.com/Pigasjr/autogestao.git
cd autogestao
flutter pub get
flutter run -d web-server --web-port=8080
```

Abra `http://localhost:8080` no Chrome. Para testar em largura de celular, abra as ferramentas de desenvolvedor do navegador (`F12`), ative a barra de dispositivos e selecione, por exemplo, 390 × 844 pixels. O uso da mesma origem (protocolo, endereço e porta) e do mesmo perfil do navegador é importante para recuperar os dados persistidos.

Para verificar o código:

```bash
flutter analyze
flutter test
```

No Windows, caso o Flutter solicite suporte a links simbólicos para os plugins, ative o Modo de Desenvolvedor nas configurações do sistema.

## Acesso aos dados

O aplicativo utiliza **as duas alternativas**: persistência local com CRUD completo e integração com API REST.

A classe `ArmazenamentoService` utiliza `SharedPreferencesAsync` para salvar as listas de veículos, abastecimentos e manutenções como JSON, além de persistir a preferência de tema. Os modelos possuem métodos `toJson` e `fromJson`. Os registros são carregados ao abrir o aplicativo. A exclusão de veículo com registros vinculados é bloqueada para preservar o histórico.

A classe `FipeService` consulta a API pública Parallelum, versão 2:

| Método | Endpoint                                                            | Finalidade              |
| ------ | ------------------------------------------------------------------- | ----------------------- |
| GET    | `https://fipe.parallelum.com.br/api/v2/cars/brands`                 | Listar marcas de carros |
| GET    | `https://fipe.parallelum.com.br/api/v2/cars/brands/{codigo}/models` | Listar modelos da marca |

Os resultados JSON são convertidos em objetos Dart (`OpcaoFipe`). A aplicação exibe carregamento e mensagens em caso de falha, com limite de espera de 15 segundos. A consulta é opcional: é possível cadastrar veículos manualmente.

## Credenciais de demonstração

Não há login nem senha. O aplicativo não exige credenciais para o armazenamento local nem para as consultas públicas à API FIPE utilizadas nesta versão.

## Prints do aplicativo

### Tela inicial

![Tela inicial](docs/imagens/inicio.png)

### Meus veículos

![Veículos](docs/imagens/veiculos.png)

### Cadastro de veículos

![Cadastro de veículos](docs/imagens/cadastro-veiculo.png)

### Abastecimentos

![Abastecimentos](docs/imagens/abastecimentos.png)

### Cadastro de abastecimentos

![Cadastro de abastecimentos](docs/imagens/cadastro-abastecimento.png)

### Manutenções

![Manutenções](docs/imagens/manutencoes.png)

### Cadastro de manutenções

![Cadastro de manutenções](docs/imagens/cadastro-manutencoes.png)

### Relatórios e gráficos interativos

![Relatórios](docs/imagens/relatorios.png)
![Relatórios 2](docs/imagens/relatorios-2.png)
![Relatórios 3](docs/imagens/relatorios-3.png)

### Tema claro

![Tema claro](docs/imagens/tema-claro.png)

## Fluxo de telas

![Fluxo de telas](docs/fluxo-telas.png)

O menu inferior permite alternar entre as cinco áreas principais. As telas de cadastro e edição são abertas a partir das listas e retornam após salvar ou cancelar. O tema pode ser alterado pela barra superior. A busca FIPE retorna a marca e o modelo escolhidos ao formulário. O PDF é exportado a partir dos relatórios, usando os filtros selecionados.

## Recursos adicionais

**Gráfico interativo:** `GraficoDespesas` utiliza widgets Flutter para desenhar barras proporcionais à maior despesa mensal. `RelatorioService` agrupa os registros por mês e veículo; ao tocar em um mês, `setState` atualiza a área de detalhes. O gráfico não depende de uma biblioteca externa.

**Exportação em PDF:** `PdfService` utiliza `pdf` para construir um documento A4 com indicadores e tabelas, a partir dos filtros escolhidos. `Printing.sharePdf` entrega os bytes para download no navegador ou compartilhamento em plataformas compatíveis. O botão bloqueia envios duplicados e exibe feedback de sucesso ou falha. O cálculo é compartilhado com o painel para manter consistência.

Referências de implementação:

- Flutter: https://docs.flutter.dev/
- Layouts: https://docs.flutter.dev/ui/layout
- Gerenciamento de estado: https://docs.flutter.dev/data-and-backend/state-mgmt/simple
- Localização: https://docs.flutter.dev/ui/internationalization
- SharedPreferences: https://pub.dev/packages/shared_preferences
- HTTP: https://pub.dev/packages/http
- FIPE API: https://fipe.api.br/docs/comece-aqui
- PDF: https://pub.dev/packages/pdf
- Printing: https://pub.dev/packages/printing

## Testes automatizados

Na versão final testada, o projeto apresentou os seguintes resultados:

- `flutter analyze`: nenhum problema encontrado.
- `flutter test`: 25 testes aprovados.

Os testes abrangem funcionalidades e serviços do aplicativo, incluindo cálculos, consultas à API com respostas simuladas, geração de PDF e componentes da interface. A exportação de um relatório também foi verificada manualmente no navegador.

## Limitações conhecidas

- Os dados ficam no navegador/dispositivo; não há sincronização entre dispositivos, autenticação ou backup automático. Limpar o armazenamento do site remove os registros.
- A FIPE depende de conexão, disponibilidade e limites do serviço externo. A integração contempla marcas e modelos de automóveis, não consulta valores FIPE e não preenche automaticamente o ano.
- O consumo em km/L e custo por km são estimativas calculadas apenas para intervalos entre abastecimentos de tanque cheio, incluindo os parciais intermediários. Para vários veículos, o consumo é calculado pela razão entre a soma das distâncias e a soma dos litros. Não representa o custo total de operação; combustíveis não líquidos não fazem parte da proposta.
- Os alertas de revisão são internos, não notificações em segundo plano. Os intervalos são informados pelo usuário conforme a recomendação de cada veículo.
- O PDF contém os registros do período filtrado, não é backup restaurável. A ação de download depende do navegador; a fonte padrão do PDF pode não representar todos os caracteres especiais.
- A plataforma de apresentação é Web; outras plataformas exigem validação específica.

## Vídeo de apresentação

Vídeo demonstrativo das principais funcionalidades, do acesso aos dados, dos recursos adicionais e da organização do código.

Link do vídeo:https://youtu.be/2W4mdB-QdhI
