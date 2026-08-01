## ============================================================
## 02_analise_exploratoria.R
## Estatística descritiva, retornos logarítmicos e gráficos
## exploratórios da série do dólar.
## ============================================================

source("00_pacotes.R")

dolar <- read.csv("dados/dolar.csv") %>%
  mutate(data = as.Date(data)) %>%
  arrange(data)

dir.create("graficos", showWarnings = FALSE)
dir.create("saidas", showWarnings = FALSE)

## ---- Retornos logarítmicos (variação percentual diária) ----
dolar <- dolar %>%
  mutate(log_dolar = log(dolar),
         retorno   = c(NA, diff(log_dolar)) * 100)

## ---- Estatística descritiva ----
estat_descritiva <- dolar %>%
  summarise(
    n            = n(),
    media        = mean(dolar, na.rm = TRUE),
    mediana      = median(dolar, na.rm = TRUE),
    desvio_padrao= sd(dolar, na.rm = TRUE),
    minimo       = min(dolar, na.rm = TRUE),
    maximo       = max(dolar, na.rm = TRUE),
    assimetria   = moments::skewness(dolar, na.rm = TRUE),
    curtose      = moments::kurtosis(dolar, na.rm = TRUE),
    ret_medio_pct     = mean(retorno, na.rm = TRUE),
    ret_desvio_pct    = sd(retorno, na.rm = TRUE)
  )

print(kable(estat_descritiva, digits = 4, caption = "Estatísticas descritivas - USD/BRL"))
write.csv(estat_descritiva, "saidas/estatisticas_descritivas.csv", row.names = FALSE)

## ---- Gráfico 1: série histórica do dólar ----
g1 <- ggplot(dolar, aes(x = data, y = dolar)) +
  geom_line(color = "#1b4965", linewidth = 0.5) +
  labs(title = "Cotação do Dólar (USD/BRL) - Câmbio de venda",
       subtitle = paste("Período:", min(dolar$data), "a", max(dolar$data)),
       x = NULL, y = "R$ por US$") +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y") +
  theme_minimal(base_size = 12) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave("graficos/01_serie_historica.png", g1, width = 10, height = 5, dpi = 150)

## ---- Gráfico 2: retornos diários (log-retornos) ----
g2 <- ggplot(dolar, aes(x = data, y = retorno)) +
  geom_line(color = "#c1121f", linewidth = 0.3) +
  labs(title = "Retornos diários do Dólar (log-retornos, %)",
       x = NULL, y = "Retorno (%)") +
  theme_minimal(base_size = 12)

ggsave("graficos/02_retornos_diarios.png", g2, width = 10, height = 4.5, dpi = 150)

## ---- Gráfico 3: histograma dos retornos com curva normal ----
g3 <- ggplot(dolar %>% filter(!is.na(retorno)), aes(x = retorno)) +
  geom_histogram(aes(y = after_stat(density)), bins = 60,
                  fill = "#3a86ff", alpha = 0.7, color = "white") +
  stat_function(fun = dnorm,
                args = list(mean = mean(dolar$retorno, na.rm = TRUE),
                            sd   = sd(dolar$retorno, na.rm = TRUE)),
                color = "black", linewidth = 0.8, linetype = "dashed") +
  labs(title = "Distribuição dos retornos diários do Dólar",
       subtitle = "Linha tracejada: distribuição normal equivalente",
       x = "Retorno (%)", y = "Densidade") +
  theme_minimal(base_size = 12)

ggsave("graficos/03_histograma_retornos.png", g3, width = 8, height = 5, dpi = 150)

## ---- Gráfico 4: volatilidade móvel (desvio-padrão de 21 dias, ~1 mês útil) ----
dolar <- dolar %>%
  mutate(vol_movel_21d = zoo::rollapply(retorno, width = 21, FUN = sd,
                                         fill = NA, align = "right", na.rm = TRUE))

g4 <- ggplot(dolar, aes(x = data, y = vol_movel_21d)) +
  geom_line(color = "#6a4c93", linewidth = 0.5) +
  labs(title = "Volatilidade móvel do Dólar (desvio-padrão de 21 dias úteis)",
       x = NULL, y = "Volatilidade (%)") +
  theme_minimal(base_size = 12)

ggsave("graficos/04_volatilidade_movel.png", g4, width = 10, height = 4.5, dpi = 150)

## ---- Gráfico 5: boxplot por ano (dispersão e outliers ao longo do tempo) ----
dolar <- dolar %>% mutate(ano = factor(year(data)))

g5 <- ggplot(dolar, aes(x = ano, y = dolar)) +
  geom_boxplot(fill = "#8ecae6", outlier.color = "#e63946") +
  labs(title = "Distribuição anual da cotação do Dólar",
       x = NULL, y = "R$ por US$") +
  theme_minimal(base_size = 12) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave("graficos/05_boxplot_anual.png", g5, width = 10, height = 5, dpi = 150)

write.csv(dolar, "dados/dolar_com_retornos.csv", row.names = FALSE)

cat("Análise exploratória concluída. Gráficos salvos em /graficos.\n")
