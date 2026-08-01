## ============================================================
## 01_importar_dados.R
## Importa a série do dólar (câmbio de venda, PTAX) e séries
## macroeconômicas complementares (Selic e IPCA) diretamente da
## API de Séries Temporais do Banco Central (SGS).
##
## Códigos SGS usados:
##   1    -> Taxa de câmbio - Livre - Dólar americano (venda) - diário
##   4390 -> Taxa Selic acumulada no mês (% a.m.)
##   433  -> IPCA (variação % mensal)
## ============================================================

source("00_pacotes.R")

data_inicio <- "2010-01-01"
data_fim    <- as.character(Sys.Date())

cat("Baixando dados do Banco Central (SGS)...\n")

dolar <- GetBCBData::gbcbd_get_series(
  id = c("USDBRL" = 1),
  first.date = data_inicio,
  last.date  = data_fim
)

selic <- GetBCBData::gbcbd_get_series(
  id = c("SELIC" = 4390),
  first.date = data_inicio,
  last.date  = data_fim
)

ipca <- GetBCBData::gbcbd_get_series(
  id = c("IPCA" = 433),
  first.date = data_inicio,
  last.date  = data_fim
)

## Padroniza nomes de colunas
dolar <- dolar %>% select(data = ref.date, dolar = value) %>% arrange(data)
selic <- selic %>% select(data = ref.date, selic = value) %>% arrange(data)
ipca  <- ipca  %>% select(data = ref.date, ipca  = value) %>% arrange(data)

## Salva os dados brutos localmente para reuso sem precisar baixar de novo
dir.create("dados", showWarnings = FALSE)
write.csv(dolar, "dados/dolar.csv", row.names = FALSE)
write.csv(selic, "dados/selic.csv", row.names = FALSE)
write.csv(ipca,  "dados/ipca.csv",  row.names = FALSE)

cat(sprintf("Série do dólar importada: %d observações (%s a %s)\n",
            nrow(dolar), min(dolar$data), max(dolar$data)))
