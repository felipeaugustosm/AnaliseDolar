## ============================================================
## 04_modelo_arima.R
## Ajusta um modelo ARIMA (selecionado automaticamente via
## auto.arima, com base no critério AICc) sobre o log da série
## do dólar e gera previsão para os próximos dias úteis.
## ============================================================

source("00_pacotes.R")

dolar <- read.csv("dados/dolar_com_retornos.csv") %>%
  mutate(data = as.Date(data))

log_dolar <- ts(dolar$log_dolar)

## ---- Seleção automática do modelo ARIMA ----
modelo_arima <- forecast::auto.arima(
  log_dolar,
  stepwise = FALSE,
  approximation = FALSE,
  trace = TRUE
)

cat("\n--- Resumo do modelo ARIMA selecionado ---\n")
print(summary(modelo_arima))
capture.output(summary(modelo_arima), file = "saidas/resumo_arima.txt")

## ---- Diagnóstico dos resíduos ----
png("graficos/08_diagnostico_arima.png", width = 900, height = 700)
forecast::checkresiduals(modelo_arima)
dev.off()

## Teste de Ljung-Box formal para autocorrelação residual
teste_ljungbox <- Box.test(residuals(modelo_arima), lag = 20, type = "Ljung-Box")
cat(sprintf("\nTeste de Ljung-Box nos resíduos: estatística = %.3f | p-valor = %.4f\n",
            teste_ljungbox$statistic, teste_ljungbox$p.value))
cat("p-valor > 0.05 indica que os resíduos se comportam como ruído branco (bom sinal).\n\n")

## ---- Previsão para os próximos 30 dias úteis ----
horizonte <- 30
previsao <- forecast::forecast(modelo_arima, h = horizonte)

## Converte de volta para a escala original (R$), pois o modelo foi ajustado em log
previsao_df <- data.frame(
  passo         = 1:horizonte,
  previsao      = exp(as.numeric(previsao$mean)),
  limite_inf_80 = exp(as.numeric(previsao$lower[, 1])),
  limite_sup_80 = exp(as.numeric(previsao$upper[, 1])),
  limite_inf_95 = exp(as.numeric(previsao$lower[, 2])),
  limite_sup_95 = exp(as.numeric(previsao$upper[, 2]))
)
write.csv(previsao_df, "saidas/previsao_arima_30dias.csv", row.names = FALSE)

## ---- Gráfico da previsão ----
ultimos_90 <- tail(dolar, 90)
datas_futuras <- seq(max(dolar$data) + 1, by = "day", length.out = horizonte * 2)
datas_futuras <- datas_futuras[!weekdays(datas_futuras) %in% c("Saturday", "Sunday")][1:horizonte]

df_previsao_plot <- data.frame(
  data = datas_futuras,
  previsao = previsao_df$previsao,
  limite_inf_95 = previsao_df$limite_inf_95,
  limite_sup_95 = previsao_df$limite_sup_95
)

g_prev <- ggplot() +
  geom_line(data = ultimos_90, aes(x = data, y = dolar), color = "#1b4965", linewidth = 0.6) +
  geom_line(data = df_previsao_plot, aes(x = data, y = previsao), color = "#e63946", linewidth = 0.7) +
  geom_ribbon(data = df_previsao_plot,
              aes(x = data, ymin = limite_inf_95, ymax = limite_sup_95),
              fill = "#e63946", alpha = 0.15) +
  labs(title = "Previsão ARIMA da cotação do Dólar (30 dias úteis)",
       subtitle = "Linha vermelha: previsão | Faixa sombreada: intervalo de confiança de 95%",
       x = NULL, y = "R$ por US$") +
  theme_minimal(base_size = 12)

ggsave("graficos/09_previsao_arima.png", g_prev, width = 10, height = 5, dpi = 150)

cat("Modelagem ARIMA e previsão concluídas.\n")
