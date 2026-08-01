## ============================================================
## 06_regressao_macro.R
## Relaciona a cotação do dólar com variáveis macroeconômicas
## brasileiras (Selic e IPCA) usando correlação e uma regressão
## linear simples em frequência mensal.
##
## Objetivo: verificar hipóteses econômicas básicas, como a
## relação entre juros (Selic) e a atratividade do real frente
## ao dólar (juros mais altos tendem a valorizar o real, atraindo
## capital estrangeiro - efeito "carry trade").
## ============================================================

source("00_pacotes.R")

dolar <- read.csv("dados/dolar_com_retornos.csv") %>% mutate(data = as.Date(data))
selic <- read.csv("dados/selic.csv") %>% mutate(data = as.Date(data))
ipca  <- read.csv("dados/ipca.csv")  %>% mutate(data = as.Date(data))

## ---- Agrega o dólar para frequência mensal (média do mês) ----
dolar_mensal <- dolar %>%
  mutate(mes = floor_date(data, "month")) %>%
  group_by(mes) %>%
  summarise(dolar_medio = mean(dolar, na.rm = TRUE))

selic_mensal <- selic %>%
  mutate(mes = floor_date(data, "month")) %>%
  select(mes, selic)

ipca_mensal <- ipca %>%
  mutate(mes = floor_date(data, "month")) %>%
  select(mes, ipca)

base_macro <- dolar_mensal %>%
  inner_join(selic_mensal, by = "mes") %>%
  inner_join(ipca_mensal,  by = "mes") %>%
  arrange(mes) %>%
  mutate(var_dolar_pct = c(NA, diff(log(dolar_medio))) * 100)

write.csv(base_macro, "dados/base_macro_mensal.csv", row.names = FALSE)

## ---- Matriz de correlação ----
matriz_correlacao <- base_macro %>%
  select(dolar_medio, selic, ipca) %>%
  cor(use = "complete.obs")

print(kable(matriz_correlacao, digits = 3, caption = "Correlação entre Dólar, Selic e IPCA"))
write.csv(matriz_correlacao, "saidas/matriz_correlacao.csv")

## ---- Regressão linear: variação do dólar em função de Selic e IPCA ----
modelo_regressao <- lm(var_dolar_pct ~ selic + ipca, data = base_macro)

cat("\n--- Resumo da regressão linear (variação % do dólar ~ Selic + IPCA) ---\n")
print(summary(modelo_regressao))
capture.output(summary(modelo_regressao), file = "saidas/resumo_regressao.txt")

## ---- Gráfico: dólar x Selic (eixos duplos simplificado com padronização) ----
base_macro_long <- base_macro %>%
  mutate(dolar_padronizado = scale(dolar_medio)[, 1],
         selic_padronizada = scale(selic)[, 1]) %>%
  select(mes, dolar_padronizado, selic_padronizada) %>%
  pivot_longer(-mes, names_to = "variavel", values_to = "valor")

g_macro <- ggplot(base_macro_long, aes(x = mes, y = valor, color = variavel)) +
  geom_line(linewidth = 0.6) +
  scale_color_manual(values = c("dolar_padronizado" = "#1b4965",
                                 "selic_padronizada" = "#e63946"),
                      labels = c("Dólar (padronizado)", "Selic (padronizada)")) +
  labs(title = "Dólar x Selic ao longo do tempo (séries padronizadas)",
       subtitle = "Padronização (z-score) permite comparar escalas diferentes no mesmo gráfico",
       x = NULL, y = "Desvios-padrão em relação à média", color = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

ggsave("graficos/12_dolar_vs_selic.png", g_macro, width = 10, height = 5, dpi = 150)

## ---- Gráfico: dispersão dólar x Selic com linha de tendência ----
g_dispersao <- ggplot(base_macro, aes(x = selic, y = var_dolar_pct)) +
  geom_point(color = "#3a86ff", alpha = 0.7) +
  geom_smooth(method = "lm", color = "#e63946", se = TRUE) +
  labs(title = "Relação entre Selic e variação mensal do Dólar",
       x = "Selic mensal (%)", y = "Variação do Dólar no mês (%)") +
  theme_minimal(base_size = 12)

ggsave("graficos/13_dispersao_selic_dolar.png", g_dispersao, width = 8, height = 5, dpi = 150)

cat("Análise de regressão com variáveis macroeconômicas concluída.\n")
