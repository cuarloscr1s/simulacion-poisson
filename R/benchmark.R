# Mide el tiempo mediano de cada algoritmo para varios tamaños de muestra n y
# valores de lambda, y guarda los resultados en resultados/tiempos.csv.
# rpois() de R se incluye como referencia.
#
# Uso, desde la carpeta principal del repositorio:
#   source("R/benchmark.R")

source("R/algoritmos_poisson.R")

n_valores      <- c(100, 1000, 10000, 100000)
lambda_valores <- c(1, 10, 50)

medir <- function(n, lambda) {
  bm <- bench::mark(
    Inversa   = rpois_inversa(n, lambda),
    Recursiva = rpois_recursiva(n, lambda),
    Proceso   = rpois_proceso(n, lambda),
    rpois     = rpois(n, lambda),
    check = FALSE, memory = FALSE, filter_gc = FALSE,
    min_iterations = 5, max_iterations = 100, min_time = 0.5
  )
  data.frame(n         = n,
             lambda    = lambda,
             algoritmo = c("Inversa", "Recursiva", "Proceso", "rpois"),
             segundos  = as.numeric(bm$median))
}

tiempos <- do.call(rbind, lapply(lambda_valores, function(lambda)
  do.call(rbind, lapply(n_valores, function(n) medir(n, lambda)))))

dir.create("resultados", showWarnings = FALSE)
write.csv(tiempos, "resultados/tiempos.csv", row.names = FALSE)
