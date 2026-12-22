# O que torna a Selic previsível?

Em um exercício da graduação de 2024, tratei a meta Selic como uma série mensal comum, como se ela pudesse mudar todo mês. Desde 2006, porém, o Comitê de Política Monetária (Copom) faz **oito reuniões por ano**: em **40 dos 120 meses** de 2016 a 2025, nenhuma decisão entrou em vigor. Quando incluí o calendário das reuniões na estimação e na previsão, o erro absoluto médio caiu de **28,47 para 11,33 pontos-base** nos 120 meses — menos da metade do erro de quem apenas repetiu a taxa anterior (**26,46**).

[Explorar as previsões](https://v1torres.dev/pt-BR/blog/selic) · [Dados e método](METHOD.md) · [English](README.md) · [Nota en español](https://v1torres.dev/es/blog/selic)

[![Calendário da Selic de 2016 a 2025. Os círculos marcam 73 decisões anunciadas e vigentes no mesmo mês. Os quadrados indicam sete decisões anunciadas antes. Os traços indicam 40 meses sem entrada em vigor de uma decisão.](results/calendar-pt.svg)](results/calendar-pt.svg)

A meta Selic permanece em vigor entre as decisões do Copom. A cada fechamento de mês, estimei em R a taxa para o fim do mês seguinte, cobrindo janeiro de 2016 a dezembro de 2025.

## O que muda ao incluir o calendário no modelo

Ignorar o calendário atrapalha nos dois sentidos. Em novembro de 2021, sem reunião do Copom, a regressão mensal projetou alta para **8,41%** enquanto a meta ficou em **7,75%**. Em dezembro de 2021, quando o Copom voltou a se reunir e subiu a meta para **9,25%**, a planilha mensal leu novembro como variação zero e projetou só **7,94%** com o Focus (**8,02%** com atividade). Já o modelo que acompanha o calendário repetiu **7,75%** em novembro e, lendo a alta de 150 pontos-base da reunião de outubro, projetou **9,19%** para dezembro.

Comparei as regressões mensais sem calendário e o modelo com o calendário do Copom nos **120 meses completos** e nos **73 meses de decisão** marcados com círculos (43 mudanças e 30 manutenções, excluindo os 40 meses sem vigência nova e as sete decisões já anunciadas no fim do mês anterior, como em 31 de janeiro de 2024 para 1º de fevereiro). A tabela traz o erro absoluto médio em pontos-base (100 pontos-base = 1 ponto percentual).

| Previsão | Todos os 120 meses | 73 meses de decisão |
| --- | ---: | ---: |
| Repetir a taxa | 26,46 | 40,41 |
| Histórico da Selic | 29,46 | 34,91 |
| Histórico + Focus | 28,47 | 32,16 |
| Histórico + Focus + atividade econômica | 29,56 | 34,27 |
| Histórico + Focus + calendário do Copom | **11,33** | **17,08** |

Sem o calendário, todas as regressões mensais perderam no conjunto dos 120 meses para quem apenas repetiu a taxa anterior (26,46), embora o histórico com Focus já superasse a repetição nos 73 meses de decisão (32,16 contra 40,41, queda de 20,4%). Com o calendário no próprio modelo — mantendo a taxa nos 40 meses sem reunião, estimando a regressão apenas nos meses com vigência e medindo o movimento anterior pela **última reunião do Copom** — o erro caiu **57,2%** abaixo de repetir a taxa nos 120 meses (11,33) e **57,7%** nos 73 meses de decisão (17,08).

Na raiz do erro quadrático médio (que pesa mais os erros grandes), o modelo com Focus e calendário também liderou nos 120 meses (**17,98 pontos-base**, contra **40,14** de Histórico + Focus mensal e **47,27** ao repetir a taxa). Acrescentar o índice de atividade econômica (IBC-Br) ao modelo com calendário não melhorou o resultado: 11,42 pontos-base nos 120 meses e 17,28 nos 73 meses de decisão.

[Comparar as duas medidas](results/errors.svg) · [Previsões mensais](results/predictions.csv) · [Resultados anuais e testes de sensibilidade](results/scores.csv)

## De onde veio a pergunta

Em 2024, cursei Econometria na Universidade Federal da Paraíba com o professor Sinézio, um dos melhores professores que tive na minha formação como economista. No script de R daquela aula, encontrei uma dúvida sobre a queda do R² e, na linha 341, a ideia de testar o modelo fora da amostra.

Em uma [comparação controlada](results/fit.csv) nos 216 meses de 2008 a 2025, passar do nível da Selic para a variação mensal derrubou o R² de **98,84% para 29,52%** sem mudar nenhum resíduo, porque a taxa anterior já estava entre os regressores e apenas a dispersão da variável dependente diminuiu. Ao levar o exercício para fora da amostra, ficou evidente o que faltava no script da graduação: a Selic não é decidida todo mês, mas na cadência das reuniões do Copom.

Todos os modelos observam a mesma série da Selic até o fechamento do mês anterior; o modelo com calendário não lê taxas futuras nem comunicados divulgados após o fechamento. O Banco Central divulga o calendário das oito reuniões anuais em junho do ano anterior (e houve oito reuniões por ano de 2006 a 2025), mas o código usa as datas efetivas da tabela histórica do BCB, e o IBC-Br inclui revisões posteriores. [Conferir o desenho e as limitações](METHOD.md#calendar-windows-and-schedule-assumptions).

## Como reproduzir

Execute os comandos na raiz do repositório com o R base (testado na versão 4.5.3). Os [dados mensais](data/bcb.csv) e as [datas das decisões](data/copom.csv) estão incluídos para uso offline.

```sh
Rscript --vanilla run.R
Rscript --vanilla tests/check.R
```

O primeiro comando recria as figuras e as quatro tabelas de resultados. O segundo confere as datas dos dados, altera observações futuras para verificar ausência de vazamento e compara os números dos dois READMEs com os cálculos em R.

[Vinícius Torres](https://v1torres.dev/pt-BR/readme) · [Dados do Banco Central e atribuição](METHOD.md#data)
