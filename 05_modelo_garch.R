## ============================================================
## 05_modelo_garch.R
## Modela a volatilidade condicional dos retornos do dólar com
## um modelo GARCH(1,1), útil pois a volatilidade cambial tende
## a ter "clusters" (períodos calmos e turbulentos alternados).
## ============================================================

source("00_pacotes.R")

dolar <- read.csv("dados/dolar_com_retornos.csv") %>%
  mutate(data = as.Date(data))

retornos <- na.omit(dolar$retorno)

## ---- Especificação do modelo GARCH(1,1) com média ARMA(0,0) ----
especificacao <- rugarch::ugarchspec(
  variance.model = list(model = "sGARCH", garchOrder = c(1, 1)),
  mean.model     = list(armaOrder = c(0, 0), include.mean = TRUE),
  distribution.model = "std"   # t-Student: captura caudas pesadas dos retornos cambiais
)

modelo_garch <- rugarch::ugarchfit(spec = especificacao, data = retornos)

cat("\n--- Resumo do modelo GARCH(1,1) ---\n")
print(modelo_garch)
capture.output(print(modelo_garch), file = "saidas/resumo_garch.txt")

## ---- Extrai volatilidade condicional estimada ----
volatilidade_estimada <- rugarch::sigma(modelo_garch)

dolar_ret <- dolar %>% filter(!is.na(retorno))
dolar_ret$vol_garch <- as.numeric(volatilidade_estimada)

g_garch <- ggplot(dolar_ret, aes(x = data, y = vol_garch)) +
  geom_line(color = "#6a4c93", linewidth = 0.5) +
  labs(title = "Volatilidade condicional estimada - GARCH(1,1)",
       subtitle = "Distribuição t-Student nos retornos do Dólar",
       x = NULL, y = "Volatilidade condicional (%)") +
  theme_minimal(base_size = 12)

ggsave("graficos/10_volatilidade_garch.png", g_garch, width = 10, height = 5, dpi = 150)

## ---- Previsão de volatilidade para os próximos 30 dias ----
previsao_garch <- rugarch::ugarchforecast(modelo_garch, n.ahead = 30)
vol_futura <- as.numeric(rugarch::sigma(previsao_garch))

df_vol_futura <- data.frame(
  dia_futuro = 1:30,
  volatilidade_prevista = vol_futura
)
write.csv(df_vol_futura, "saidas/previsao_volatilidade_garch.csv", row.names = FALSE)

g_prev_garch <- ggplot(df_vol_futura, aes(x = dia_futuro, y = volatilidade_prevista)) +
  geom_line(color = "#e63946", linewidth = 0.8) +
  geom_point(color = "#e63946") +
  labs(title = "Previsão de volatilidade do Dólar (GARCH, 30 dias)",
       x = "Dias úteis à frente", y = "Volatilidade prevista (%)") +
  theme_minimal(base_size = 12)

ggsave("graficos/11_previsao_volatilidade_garch.png", g_prev_garch, width = 8, height = 5, dpi = 150)

cat("Modelagem GARCH concluída.\n")
