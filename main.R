## ============================================================
## main.R
## Executa o pipeline completo de análise do Dólar (USD/BRL):
##   1. Importação dos dados (BCB/SGS)
##   2. Análise exploratória e estatística descritiva
##   3. Testes de estacionariedade e autocorrelação
##   4. Modelo ARIMA e previsão da cotação
##   5. Modelo GARCH e previsão de volatilidade
##   6. Regressão com variáveis macroeconômicas (Selic, IPCA)
##
## Basta rodar: source("main.R")  (com a pasta do projeto como
## diretório de trabalho no R/RStudio)
## ============================================================

inicio <- Sys.time()

setwd("C:/Users/felip/OneDrive/Documents/R Codes/analise-dolar-r")

source("00_pacotes.R")
source("01_importar_dados.R")
source("02_analise_exploratoria.R")
source("03_testes_estacionariedade.R")
source("04_modelo_arima.R")
source("05_modelo_garch.R")
source("06_regressao_macro.R")

fim <- Sys.time()

cat(sprintf("\n\n==============================================\n"))
cat(sprintf("Pipeline concluído em %.1f segundos.\n", as.numeric(fim - inicio, units = "secs")))
cat("Gráficos disponíveis em: ./graficos\n")
cat("Tabelas e resultados em: ./saidas\n")
cat("==============================================\n")
