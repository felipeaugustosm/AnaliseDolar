# Análise Estatística e Econométrica do Dólar (USD/BRL)

Projeto em R para análise da cotação do dólar frente ao real, com estatística
descritiva, gráficos e modelos econométricos (ARIMA, GARCH e regressão com
variáveis macroeconômicas).

## Fonte dos dados

Todos os dados são importados diretamente da API de Séries Temporais (SGS) do
Banco Central do Brasil, via pacote `GetBCBData`:

| Série  | Código SGS | Descrição                                   |
|--------|-----------|----------------------------------------------|
| Dólar  | 1         | Taxa de câmbio livre - USD (venda), diária    |
| Selic  | 4390      | Taxa Selic acumulada no mês (% a.m.)          |
| IPCA   | 433       | Variação mensal do IPCA (%)                   |

Não é necessário baixar nada manualmente: o script `01_importar_dados.R` faz
o download automaticamente (requer internet).

## Estrutura do projeto

```
analise-dolar-r/
├── 00_pacotes.R                # instala/carrega os pacotes necessários
├── 01_importar_dados.R         # baixa dólar, Selic e IPCA do BCB
├── 02_analise_exploratoria.R   # estatística descritiva + gráficos exploratórios
├── 03_testes_estacionariedade.R# testes ADF/KPSS, ACF/PACF
├── 04_modelo_arima.R           # ARIMA automático + previsão da cotação
├── 05_modelo_garch.R           # GARCH(1,1) + previsão de volatilidade
├── 06_regressao_macro.R        # regressão dólar ~ Selic + IPCA
├── main.R                      # roda o pipeline completo, na ordem
├── dados/                      # CSVs baixados e processados (criado ao rodar)
├── graficos/                   # PNGs gerados (criado ao rodar)
└── saidas/                     # tabelas de resultados em CSV/TXT (criado ao rodar)
```

## Como rodar

1. Abra o R ou RStudio com a pasta `analise-dolar-r/` como diretório de trabalho
   (no RStudio: File > Open Project, ou `setwd("caminho/para/analise-dolar-r")`).
2. Rode tudo de uma vez:

   ```r
   source("main.R")
   ```

   Ou rode cada etapa separadamente, na ordem numérica dos arquivos, para
   inspecionar os resultados intermediários.

Na primeira execução, o script `00_pacotes.R` vai instalar automaticamente
os pacotes que faltarem (`GetBCBData`, `tidyverse`, `forecast`, `rugarch`,
`urca`, `tseries`, `moments`, entre outros). Isso pode levar alguns minutos.

## O que cada etapa produz

- **Estatística descritiva**: média, mediana, desvio-padrão, assimetria e
  curtose da cotação e dos retornos diários (`saidas/estatisticas_descritivas.csv`).
- **Gráficos exploratórios**: série histórica, retornos diários, histograma
  dos retornos vs. normal, volatilidade móvel de 21 dias, boxplot anual.
- **Testes de estacionariedade**: ADF e KPSS em nível e em retornos, além de
  ACF/PACF — usados para justificar a ordem de diferenciação do ARIMA.
- **ARIMA**: seleção automática do modelo (via `auto.arima`), diagnóstico dos
  resíduos (teste de Ljung-Box) e previsão de 30 dias úteis com intervalos
  de confiança de 80% e 95%.
- **GARCH(1,1)**: modela os períodos de alta e baixa volatilidade cambial
  (clusters de volatilidade) e prevê a volatilidade para os próximos 30 dias.
- **Regressão macro**: correlação e regressão linear entre a variação do
  dólar, a Selic e o IPCA, incluindo gráfico de dispersão com linha de
  tendência.

## Observações metodológicas

- O ARIMA é ajustado sobre o **logaritmo** da cotação (prática padrão para
  séries de preços/câmbio, pois estabiliza a variância) e a previsão é
  convertida de volta para R$ ao final.
- O GARCH usa distribuição **t-Student** nos retornos, pois séries cambiais
  costumam ter caudas mais pesadas que a normal (eventos extremos são mais
  frequentes do que uma normal preveria).
- A regressão com Selic e IPCA é **mensal** (câmbio diário agregado pela
  média do mês) para casar a frequência com os indicadores macro, que só
  saem uma vez por mês.
- Este projeto é exploratório/educacional — não constitui recomendação de
  investimento.
