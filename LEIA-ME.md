# O que torna a Selic previsível?

Em **40 dos 120 meses** que estudei, nenhuma decisão do Copom entrou em vigor. Em todos eles, bastava repetir a taxa anterior para acertar a Selic no fim do mês. Nos meses em que ainda havia uma decisão pela frente, quis saber quanto as expectativas de inflação ajudavam a prever a taxa.

[Explorar as previsões](https://v1torres.dev/pt-BR/blog/selic) · [Dados e método](METHOD.md) · [English](README.md) · [Nota en español](https://v1torres.dev/es/blog/selic)

[![Calendário da Selic de 2016 a 2025. Os círculos marcam 73 decisões anunciadas e vigentes no mesmo mês. Os quadrados indicam sete decisões anunciadas antes. Os traços indicam 40 meses sem entrada em vigor de uma decisão.](results/calendar-pt.svg)](results/calendar-pt.svg)

A meta Selic permanece em vigor entre as decisões do Comitê de Política Monetária (Copom). A cada fechamento de mês, estimei em R a taxa para o fim do mês seguinte. O teste cobre janeiro de 2016 a dezembro de 2025.

## O que o calendário explica

Cada decisão aparece no mês em que **entrou em vigor**. Em 31 de janeiro de 2024, por exemplo, o Copom anunciou um corte que passou a valer em 1º de fevereiro. Por isso, fevereiro aparece com um quadrado. Quem fez a previsão no fechamento de janeiro já conhecia a nova taxa.

Avaliei as mesmas previsões em dois recortes. Primeiro, nos dez anos completos. Depois, nos 73 meses marcados com círculos, em que o Copom anunciou a decisão e ela entrou em vigor no mesmo mês. Foram **43 mudanças e 30 manutenções**. A tabela mostra o erro absoluto médio em pontos-base. Cem pontos-base equivalem a um ponto percentual.

| Previsão | Todos os 120 meses | 73 meses de decisão |
| --- | ---: | ---: |
| Repetir a taxa | **26,46** | 40,41 |
| Histórico da Selic | 29,46 | 34,91 |
| Histórico + Focus | 28,47 | **32,16** |
| Histórico + Focus + atividade econômica | 29,56 | 34,27 |

Para quem precisava projetar a taxa todo mês, repetir a Selic anterior deu o menor erro médio. Nos 73 meses de decisão, o modelo com histórico da Selic e expectativas de inflação teve **erro absoluto médio 20,4% menor que o de repetir a taxa**.

Quanto acrescentou a expectativa de inflação ao modelo que já usava o histórico da Selic? O erro caiu de 34,91 para 32,16 pontos-base. A variável adicional foi a distância entre a mediana das expectativas de inflação da pesquisa Focus e a meta de inflação.

## Quanto custa um erro grande?

Em outubro de 2021, a meta subiu de 6,25% para 7,75%. Repetir a taxa anterior significou errar por 150 pontos-base. O modelo que incluía a atividade econômica projetou 6,74% e errou por 101. Em novembro, sem reunião do Copom, o modelo projetou outra alta, para 8,41%. A Selic ficou em 7,75%.

Dar mais peso aos erros grandes muda o resultado mesmo nos 120 meses. O histórico da Selic com o Focus teve a menor raiz do erro quadrático médio, **40,14 pontos-base**, contra **47,27** ao repetir a taxa. Acrescentar a atividade econômica piorou um pouco as duas medidas nessa amostra.

[Comparar as duas medidas](results/errors.svg) · [Previsões mensais](results/predictions.csv) · [Resultados anuais e testes de sensibilidade](results/scores.csv)

## De onde veio a pergunta

Em 2024, cursei Econometria na Universidade Federal da Paraíba com o professor Sinézio, um dos melhores professores que tive na minha formação como economista. No script de R daquela aula, encontrei uma dúvida sobre a queda do R² e, na linha 341, a ideia de testar o modelo fora da amostra.

Retomei as duas questões separadamente. Em uma [nova comparação](results/fit.csv), passei do nível da Selic para a variação mensal e o R² caiu de **98,84% para 29,52%**. Como a taxa anterior já entrava nas duas regressões, os resíduos ficaram idênticos. A variação mensal tinha muito menos dispersão que o nível da taxa.

Para testar as previsões, comecei com oito anos de dados e reestimei os modelos a cada mês. Só usei o calendário para agrupar as previsões prontas. Escolhi os modelos e o período depois de conhecer as séries, e o índice de atividade econômica do Banco Central inclui revisões posteriores. Os resultados descrevem essa amostra histórica. [Conferir as datas e limitações](METHOD.md#the-calendar-check).

## Como reproduzir

Execute os comandos na raiz do repositório com o R base (testado na versão 4.5.3). Os [dados mensais](data/bcb.csv) e as [datas das decisões](data/copom.csv) estão incluídos para uso offline.

```sh
Rscript --vanilla run.R
Rscript --vanilla tests/check.R
```

O primeiro comando recria as figuras e as quatro tabelas de resultados. O segundo confere as datas dos dados, altera observações futuras para verificar se afetam previsões anteriores e compara os números dos dois READMEs com os cálculos em R.

[Vinícius Torres](https://v1torres.dev/pt-BR/readme) · [Dados do Banco Central e atribuição](METHOD.md#data)
