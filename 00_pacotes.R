## ============================================================
## 00_pacotes.R
## Instala (se necessário) e carrega todos os pacotes usados
## no projeto de análise do dólar (USD/BRL).
## ============================================================

pacotes <- c(
  "GetBCBData",   # importar séries do Banco Central (SGS)
  "tidyverse",    # manipulação de dados e ggplot2
  "lubridate",    # manipulação de datas
  "tseries",      # testes de raiz unitária (adf.test), estatísticas
  "urca",         # testes de estacionariedade (ADF, KPSS, PP)
  "forecast",     # auto.arima, previsão, diagnósticos
  "rugarch",      # modelos GARCH para volatilidade
  "moments",      # assimetria (skewness) e curtose
  "scales",       # formatação de eixos nos gráficos
  "gridExtra",    # organizar múltiplos gráficos
  "zoo",          # médias móveis / séries irregulares
  "knitr"         # tabelas formatadas no console
)

instalar_se_faltando <- function(pkg) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    install.packages(pkg, dependencies = TRUE)
  }
}

invisible(lapply(pacotes, instalar_se_faltando))
invisible(lapply(pacotes, function(p) suppressPackageStartupMessages(library(p, character.only = TRUE))))

cat("Pacotes carregados com sucesso.\n")
