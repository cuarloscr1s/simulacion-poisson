# Tres algoritmos para simular X ~ Poisson(lambda) y una prueba de bondad de ajuste.
# Cada generador recibe el tamaño de muestra n y el parámetro lambda, y regresa
# un vector con n simulaciones.

# 1. Transformada inversa generalizada evaluando la masa de forma exacta.
#    Se busca el primer k con F(k) = sum_{j <= k} exp(-lambda) lambda^j / j! >= U.
#    Cada término de la masa se calcula desde cero con exp(), ^ y factorial().
rpois_inversa <- function(n, lambda) {
  X <- numeric(n)
  for (i in 1:n) {
    U  <- runif(1)
    k  <- 0
    Fx <- exp(-lambda) * lambda^k / factorial(k)   # P(X = 0)
    while (Fx < U) {
      k  <- k + 1
      Fx <- Fx + exp(-lambda) * lambda^k / factorial(k)
    }
    X[i] <- k
  }
  X
}

# 2. Transformada inversa usando la propiedad recursiva de la masa:
#    P(X = k) = P(X = k - 1) * lambda / k, con P(X = 0) = exp(-lambda).
rpois_recursiva <- function(n, lambda) {
  X <- numeric(n)
  for (i in 1:n) {
    U  <- runif(1)
    k  <- 0
    p  <- exp(-lambda)                              # P(X = 0)
    Fx <- p
    while (Fx < U) {
      k  <- k + 1
      p  <- p * lambda / k                          # actualización recursiva
      Fx <- Fx + p
    }
    X[i] <- k
  }
  X
}

# 3. A partir del proceso Poisson: con tiempos entre llegadas T_1, T_2, ... ~ Exp(lambda)
#    independientes, X = N es el número de llegadas en [0, 1], es decir,
#    T_1 + ... + T_N <= 1 < T_1 + ... + T_N + T_{N+1}.
rpois_proceso <- function(n, lambda) {
  X <- numeric(n)
  for (i in 1:n) {
    N <- 0
    S <- 0                                          # T_1 + ... + T_N
    repeat {
      T_sig <- rexp(1, rate = lambda)               # siguiente tiempo entre llegadas
      if (S + T_sig > 1) break
      S <- S + T_sig
      N <- N + 1
    }
    X[i] <- N
  }
  X
}

# Prueba chi-cuadrada de bondad de ajuste a una Poisson(lambda).
# Las colas se agrupan en {X <= a} y {X >= b} para que cada categoría tenga
# frecuencia esperada de al menos min_esperada, condición usual para que la
# aproximación chi-cuadrada sea válida. Como lambda es conocida, gl = categorías - 1.
prueba_chi2_poisson <- function(X, lambda, min_esperada = 5) {
  n <- length(X)
  a <- qpois(min_esperada / n, lambda)              # n * P(X <= a) >= min_esperada
  b <- qpois(1 - min_esperada / n, lambda)          # n * P(X >= b) >= min_esperada
  centro <- (a + 1):(b - 1)

  p   <- c(ppois(a, lambda),
           dpois(centro, lambda),
           ppois(b - 1, lambda, lower.tail = FALSE))
  obs <- c(sum(X <= a),
           vapply(centro, function(k) sum(X == k), numeric(1)),
           sum(X >= b))

  prueba <- chisq.test(obs, p = p)
  list(estadistico  = unname(prueba$statistic),
       gl           = unname(prueba$parameter),
       p_valor      = prueba$p.value,
       categorias   = length(p),
       min_esperada = min(n * p))
}
