# Tres algoritmos para simular la distribución Poisson

Implementamos en R tres formas de simular $X \sim \text{Poisson}(\lambda)$ a partir de números uniformes, verificamos que producen la distribución correcta y medimos cuál es más rápida según el tamaño de muestra $n$ y el parámetro $\lambda$.

Simulación Estocástica · Facultad de Ciencias, UNAM · 2026

📄 **[Reporte completo (PDF, 6 páginas)](simulacion-poisson.pdf)**

![Tiempo mediano de ejecución de cada algoritmo según n y λ](figs/tiempos-1.png)

## Los algoritmos

| Algoritmo | Idea | Cada paso cuesta |
|---|---|---|
| Inversa exacta | Acumula $P(X = k)$ hasta que $F(k) \ge U$; cada término se calcula desde cero | una exponencial, una potencia y un factorial |
| Inversa recursiva | Igual, pero con $P(X = k) = P(X = k - 1)\,\lambda / k$ | una multiplicación y una división |
| Proceso Poisson | Cuenta cuántas llegadas con tiempos $\text{Exp}(\lambda)$ caben en $[0, 1]$ | una llamada a `rexp()` |

Los tres dan en promedio del orden de $\lambda$ pasos por cada valor simulado; lo que los distingue es el costo de cada paso.

## Resultados

- **Los tres generan una Poisson.** Con $\lambda = 12$ y 10,000 valores, las medias quedan entre 12.00 y 12.08. La prueba chi-cuadrada, con las colas agrupadas para que cada categoría tenga frecuencia esperada de al menos 5, no rechaza en ningún caso (valores p de 0.51 a 0.86).
- **La recursiva es la más rápida** en las 12 combinaciones de $n$ y $\lambda$. Con $n = 100{,}000$, la inversa exacta tarda de 1.5 a 4.8 veces más y el proceso Poisson de 1.9 a 15.5 veces más.
- **La diferencia crece con $\lambda$:** de $\lambda = 1$ a $\lambda = 50$, el tiempo de la recursiva se multiplica por 2.8 y el del proceso Poisson por 22.9.
- **`rpois()` de R es de 48 a 106 veces más rápido** que la recursiva, porque está escrito en C y, para $\lambda \ge 10$, usa el algoritmo de Ahrens y Dieter (1982).

![Frecuencias simuladas y probabilidades teóricas de una Poisson(12)](figs/validacion-1.png)

*Frecuencias simuladas (barras) y probabilidades teóricas de una Poisson(12) (puntos).*

## Limitaciones

- Los dos métodos de la inversa empiezan con $e^{-\lambda}$, que en doble precisión se vuelve 0 para $\lambda$ mayor que 745 aproximadamente; ahí el ciclo no termina.
- Los tres tienen costo proporcional a $\lambda$. Para $\lambda$ grande conviene un método como el que usa `rpois()`.

## Cómo reproducirlo

1. Instala los paquetes de R (y LaTeX, si no lo tienes):
   ```r
   install.packages(c("ggplot2", "bench", "rmarkdown", "tinytex"))
   tinytex::install_tinytex()
   ```
2. Desde la carpeta del repositorio:
   ```r
   source("R/algoritmos_poisson.R")      # carga los generadores
   rpois_recursiva(1000, lambda = 5)     # por ejemplo

   source("R/benchmark.R")               # vuelve a medir los tiempos (un par de minutos)
   ```
3. Abre `simulacion-poisson.Rmd` en RStudio y presiona **Knit** para generar el reporte y las figuras. Si existe `resultados/tiempos.csv`, el reporte usa esos tiempos en lugar de volver a medir.

## Estructura

```
├── simulacion-poisson.Rmd     reporte
├── simulacion-poisson.pdf     reporte compilado
├── R/
│   ├── algoritmos_poisson.R   los tres generadores y la prueba chi-cuadrada
│   └── benchmark.R            medición de tiempos
├── resultados/
│   └── tiempos.csv            tiempo mediano por algoritmo, n y λ
└── figs/                      gráficas del reporte y de este README
```

## Referencias

- Ahrens, J. H. y Dieter, U. (1982). Computer generation of Poisson deviates from modified normal distributions. *ACM Transactions on Mathematical Software*, 8(2), 163–179.
- Ross, S. M. (2013). *Simulation* (5.ª ed.). Academic Press.
