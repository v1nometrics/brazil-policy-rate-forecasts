# Para prever a Selic, basta repetir a taxa do mês anterior?

Em 73 dos 120 meses entre 2016 e 2025, a meta Selic terminou o mês no mesmo patamar do mês anterior. Quem repetiu a última taxa errou em média **26,46 pontos-base**. A regressão com histórico de juros, expectativa de inflação e atividade errou **29,56**.

![Erros de previsão entre 2016 e 2025. O ponto cheio marca o menor erro de cada coluna.](results/errors.svg)

Quando dou mais peso aos erros grandes, o histórico da Selic com a expectativa de inflação do Focus apresenta a menor raiz do erro quadrático médio, **40,14 pontos-base**. Cem pontos-base equivalem a um ponto percentual. [Conferir as duas medidas e os resultados anuais](results/scores.csv).

## O que aconteceu em outubro e novembro de 2021

Em outubro, a meta subiu de 6,25% para 7,75%. O modelo completo estimou 6,74%. Ficou 101 pontos-base abaixo do observado, contra 150 de quem repetiu a taxa. Em novembro, a Selic ficou em 7,75%. O modelo projetou 8,41% e errou por 66 pontos-base. Repetir a taxa acertou em cheio.

O modelo completo perdeu em erro absoluto médio em nove dos dez anos. Nos 47 meses com mudança, seu erro caiu de 67,55 para 50,78 pontos-base frente à repetição. Nos 73 meses sem mudança, passou de zero para 15,90. Essa separação só é conhecida depois do fechamento.

## Como conferir

Na raiz do projeto, rode `Rscript --vanilla run.R` e depois `Rscript --vanilla tests/check.R`. A execução usa apenas R base e os dados incluídos. O [arquivo mensal](results/predictions.csv) traz as datas das informações e as quatro previsões. Os [resultados](results/scores.csv) incluem anos individuais e duas variações do teste.

A inspiração veio de um exercício da disciplina de Econometria da UFPB em 2024. Este estudo muda a especificação e a amostra. A meta é prever a taxa no fim de cada mês, inclusive quando não há reunião. O IBC-Br contém revisões posteriores. A análise não identifica a taxa ideal nem o efeito causal de uma decisão do Copom.

[Detalhes da estimação, limitações e fontes do Banco Central](METHOD.md)

[Vinícius Torres · trajetória na UFPB](https://v1torres.dev/pt-BR/readme)
