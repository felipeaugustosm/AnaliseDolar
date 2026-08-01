## ============================================================
## 03_testes_estacionariedade.R
## Testa se a série (em nível e em log-retornos) é estacionária,
## pré-requisito para a modelagem ARIMA/GARCH.
##   - ADF (Augmented Dickey-Fuller): H0 = série tem raiz unitária
##     (não estacionária)
##   - KPSS: H0 = série é estacionária (teste "invertido" em
##     relação ao ADF, usado como confirmação cruzada)
## ============================================================

source("00_pacotes.R")

dolar <- read.csv("dados/dolar_com_retornos.csv") %>%
  mutate(data = as.Date(data))

serie_nivel   <- ts(dolar$dolar)
serie_retorno <- na.omit(dolar$retorno)

## ---- Testes em nível (espera-se NÃO estacionária) ----
adf_nivel  <- tseries::adf.test(serie_nivel, alternative = "stationary")
kpss_nivel <- tseries::kpss.test(serie_nivel, null = "Level")

## ---- Testes nos retornos (espera-se estacionária) ----
adf_ret  <- tseries::adf.test(serie_retorno, alternative = "stationary")
kpss_ret <- tseries::kpss.test(serie_retorno, null = "Level")

resultado_testes <- data.frame(
  serie      = c("Dólar (nível)", "Dólar (nível)", "Retornos", "Retornos"),
  teste      = c("ADF", "KPSS", "ADF", "KPSS"),
  estatistica= c(adf_nivel$statistic, kpss_nivel$statistic,
                 adf_ret$statistic, kpss_ret$statistic),
  p_valor    = c(adf_nivel$p.value, kpss_nivel$p.value,
                 adf_ret$p.value, kpss_ret$p.value)
)

print(kable(resultado_testes, digits = 4,
            caption = "Testes de estacionariedade - ADF e KPSS"))
write.csv(resultado_testes, "saidas/testes_estacionariedade.csv", row.names = FALSE)

cat("\nInterpretação esperada:\n")
cat("- Nível: ADF não deve rejeitar H0 (p > 0.05) => série não estacionária (tem tendência/raiz unitária).\n")
cat("- Retornos: ADF deve rejeitar H0 (p < 0.05) => série de retornos é estacionária.\n\n")

## ---- ACF e PACF (nível e retornos) ----
png("graficos/06_acf_pacf_nivel.png", width = 900, height = 500)
par(mfrow = c(1, 2))
acf(serie_nivel, main = "ACF - Dólar (nível)", lag.max = 60)
pacf(serie_nivel, main = "PACF - Dólar (nível)", lag.max = 60)
dev.off()

png("graficos/07_acf_pacf_retornos.png", width = 900, height = 500)
par(mfrow = c(1, 2))
acf(serie_retorno, main = "ACF - Retornos do dólar", lag.max = 60)
pacf(serie_retorno, main = "PACF - Retornos do dólar", lag.max = 60)
dev.off()

cat("Testes de estacionariedade e gráficos de ACF/PACF concluídos.\n")
