# Para prever a Selic, basta repetir a taxa do mês anterior?

[Ler a nota interativa](https://v1torres.dev/pt-BR/blog/selic) · [English](README.md) · [Español](https://v1torres.dev/es/blog/selic)

Reconstruí em R 120 previsões mensais da meta Selic, de 2016 a 2025. Para quem precisava projetar a taxa no fim de cada mês, repetir a taxa anterior deu o menor erro absoluto médio. Nos meses em que o Copom anunciou uma decisão e ela entrou em vigor, o melhor resultado veio do histórico da Selic com as expectativas de inflação do Focus.

## O que o calendário explica

Avaliei as mesmas previsões em dois recortes. A tabela mostra o erro absoluto médio em pontos-base. Cem pontos-base equivalem a um ponto percentual.

| Previsão | Todos os 120 meses | 73 meses de decisão |
| --- | ---: | ---: |
| Repetir a taxa | **26,46** | 40,41 |
| Histórico da Selic | 29,46 | 34,91 |
| Histórico + Focus | 28,47 | **32,16** |
| Histórico + Focus + atividade econômica | 29,56 | 34,27 |

Em 40 meses, nenhuma decisão entrou em vigor. Quem repetiu a Selic acertou em todos eles. Essa regularidade ajuda a explicar a força de uma previsão tão simples no horizonte mensal.

Das [80 decisões que entraram em vigor no período](data/copom.csv), sete já eram públicas na data da previsão. As outras 73 incluíram **43 mudanças e 30 manutenções**. Nesse recorte, o modelo com histórico e Focus reduziu o erro absoluto médio em **20,4% em relação a repetir a taxa**. O modelo usa a distância entre a expectativa de inflação para os 12 meses seguintes e a meta de inflação.

Usei o calendário para agrupar as previsões depois de gerá-las. O resultado descreve essa amostra. Uma estratégia que usasse a agenda do Copom para prever a taxa exigiria um novo teste. [Conferir o recorte e o cálculo](METHOD.md#the-calendar-check).

## O que aconteceu em outubro e novembro de 2021

Em outubro, a meta subiu de 6,25% para 7,75%. O modelo completo estimou 6,74%. Ficou 101 pontos-base abaixo do observado, contra 150 de quem repetiu a taxa. Em novembro, a Selic ficou em 7,75%. O modelo projetou 8,41% e errou por 66 pontos-base. Repetir a taxa acertou em cheio.

Em nove dos dez anos, o modelo completo teve erro absoluto médio maior que o de repetir a taxa. Nos 47 meses com mudança, seu erro caiu de 67,55 para 50,78 pontos-base frente à repetição. Nos 73 meses sem mudança, passou de zero para 15,90. Essa separação só é conhecida depois do fechamento.

Quando dou mais peso aos erros grandes, o histórico da Selic com a expectativa de inflação do Focus apresenta a menor raiz do erro quadrático médio nos 120 meses, **40,14 pontos-base**, contra **47,27** ao repetir a taxa.

![Erros nos 120 meses. O ponto cheio marca o menor erro de cada coluna.](results/errors.svg)

## Como conferir

Na raiz do projeto, execute os dois comandos. O estudo usa apenas o R base (testado na versão 4.5.3) e os dados incluídos.

```sh
Rscript --vanilla run.R
Rscript --vanilla tests/check.R
```

O primeiro comando recria a figura e as quatro tabelas. O segundo verifica as datas, o uso das informações disponíveis e os resultados. O [arquivo mensal](results/predictions.csv) traz as datas das informações e as quatro previsões. Os [resultados](results/scores.csv) incluem anos individuais e duas variações do teste.

## Por que o R² caiu?

Em 2024, cursei Econometria na UFPB com Sinézio, um dos melhores professores que tive na minha formação como economista. Uma anotação no meu script de R me levou a retomar uma dúvida daquela aula.

Em um [novo exercício](results/fit.csv), mantive a amostra e os regressores, incluindo a taxa anterior. Ao trocar o nível da Selic pela variação mensal, o R² caiu de **98,84%** para **29,52%**. Os resíduos ficaram idênticos. Como as variações mensais têm menos dispersão, os mesmos erros passaram a representar uma parcela maior da variação total.

O teste de previsão é separado e retrospectivo. Escolhi os modelos e o período depois de conhecer as séries. A meta é prever a taxa no fim de cada mês, inclusive quando não há reunião. O índice de atividade econômica do Banco Central (IBC-Br) contém revisões posteriores. A análise não identifica a taxa ideal nem o efeito causal de uma decisão do Copom.

[Detalhes da estimação, limitações e fontes do Banco Central](METHOD.md)

[Vinícius Torres · trajetória na UFPB](https://v1torres.dev/pt-BR/readme)
