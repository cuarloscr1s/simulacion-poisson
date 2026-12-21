# Tres algoritmos para simular la distribución Poisson

Implementamos en R tres formas de simular $X \sim \text{Poisson}(\lambda)$ a partir de números uniformes, verificamos que producen la distribución correcta y medimos cuál es más rápida según el tamaño de muestra $n$ y el parámetro $\lambda$.

Simulación Estocástica · Facultad de Ciencias, UNAM · 2026

Es la Tarea 2 completa del curso: los algoritmos Poisson están en el ejercicio 3, y el reporte también incluye el ejercicio 1 (generador de Wichmann-Hill) y el 2 (distribución Cauchy).

📄 [Reporte completo (PDF)](simulacion-poisson.pdf)

## Los algoritmos

| Algoritmo | Idea | Cada paso cuesta |
|---|---|---|
| Inversa exacta | Acumula $P(X=k)$ hasta que $F(k) \ge U$; cada término se calcula desde cero | una exponencial, una potencia y un factorial |
| Inversa recursiva | Igual, pero con $P(X=k) = P(X=k-1) \cdot \lambda / k$ | una multiplicación y una división |
| Proceso Poisson | Cuenta cuántas llegadas con tiempos $\text{Exp}(\lambda)$ caben en $[0,1]$ | una llamada a `rexp()` |

Los tres dan en promedio del orden de $\lambda$ pasos por cada valor simulado; lo que los distingue es el costo de cada paso.

## Resultados

- **Los tres generan una Poisson.** Con $\lambda = 12$ y 10,000 valores por algoritmo, la media y la varianza estimadas coinciden, como se espera de una Poisson. La prueba chi-cuadrada de bondad de ajuste (cola derecha agrupada en $k \ge 30$, 30 grados de libertad) no rechaza en ningún caso: $\chi^2 = 23$ ($p = 0.8$) para la inversa, $\chi^2 = 38$ ($p = 0.1$) para la recursiva y $\chi^2 = 18$ ($p \approx 0.96$) para el proceso Poisson.

  ![Frecuencias simuladas y probabilidades teóricas de una Poisson(12) para cada algoritmo](figs/frecuencias.png)

  *Frecuencias simuladas (barras) y probabilidades teóricas de una Poisson(12) (puntos).*

- **La recursiva es la más rápida.** Medimos con `microbenchmark` (mediana de 6 repeticiones) para $n = 100, 1000, 10000, 100000$ y $\lambda = 1, 10, 50$. La recursiva reutiliza la probabilidad anterior, la inversa exacta recalcula cada término desde cero y en el proceso Poisson el tiempo crece al aumentar $\lambda$.

  ![Tiempo mediano de ejecución de cada algoritmo según n y λ](figs/tiempos.png)

  *Tiempo mediano de ejecución de cada algoritmo según n y λ.*

## Limitaciones

- Las dos versiones de la inversa empiezan con $e^{-\lambda}$, que en doble precisión se vuelve 0 para $\lambda$ mayor que 745 aproximadamente, así que no sirven para $\lambda$ muy grande.
- Los tres tienen costo proporcional a $\lambda$. Para $\lambda$ grande conviene un método como el que usa `rpois()`.

## Cómo reproducirlo

1. Instala los paquetes de R (y LaTeX, si no lo tienes):

   ```r
   install.packages(c("ggplot2", "patchwork", "ggthemes", "dplyr", "DescTools",
                      "randtoolbox", "tidyr", "microbenchmark", "rmarkdown", "tinytex"))
   tinytex::install_tinytex()  # solo si no tienes LaTeX
   ```

2. Abre `simulacion-poisson.Rmd` en RStudio y presiona **Knit**. Genera el PDF con XeLaTeX; la comparación de tiempos del ejercicio 3(e) puede tardar varios minutos.

## Estructura

```
├── simulacion-poisson.Rmd   reporte con todo el código (Tarea 2 completa)
└── simulacion-poisson.pdf   reporte compilado
```
