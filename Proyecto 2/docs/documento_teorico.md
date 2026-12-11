# Documento teórico y metodológico

**Proyecto:** Predicción de partidos de la Liga MX con Poisson y simulación Monte Carlo
**Autor:** Miguel Ángel Chávez Arreola · Licenciatura en Actuaría y Ciencia de Datos, UMSNH

---

## 1. ¿Por qué? Problemática y contexto

### 1.1 Contexto
El resultado de un partido de fútbol es un fenómeno aleatorio: equipos con mejor desempeño pierden con frecuencia y los marcadores bajos dominan. Cuantificar esa incertidumbre es un problema de **modelación de eventos de conteo** (los goles) y de **estimación de probabilidades**, el mismo tipo de problema que se enfrenta en actuaría al modelar la frecuencia de siniestros, reclamaciones o defunciones.

### 1.2 Problemática
Dada la tabla general del torneo (partidos, goles a favor, goles en contra, puntos y forma reciente), se quiere:

1. estimar cuántos goles se esperan de cada equipo en **cualquier** partido, incluso entre equipos que aún no se han enfrentado;
2. obtener la probabilidad de victoria local, empate y victoria visitante, y los marcadores más probables;
3. verificar que una simulación aleatoria reproduce el cálculo teórico, midiendo su error.

### 1.3 Relevancia profesional
El proyecto integra competencias que se usan en trabajo actuarial y de ciencia de datos: modelos de conteo con factores multiplicativos, simulación Monte Carlo, error estándar e intervalos, validación de la calidad de los datos y documentación reproducible. La estructura del modelo (tasa base multiplicada por factores relativos) es análoga a la de una tarifa multiplicativa de frecuencia en seguros.

---

## 2. ¿Para qué? Objetivos e impacto

**Objetivo general.** Construir un modelo probabilístico, reproducible y validado que estime los resultados de cualquier partido de la Liga MX a partir de la tabla general.

**Objetivos específicos**

- Validar la consistencia de los datos capturados manualmente antes de modelar.
- Estimar índices de ataque y defensa de cada equipo relativos al promedio de la liga.
- Obtener la distribución conjunta de marcadores con la distribución de Poisson.
- Calcular las probabilidades de forma **exacta** y mediante **simulación Monte Carlo**, y comparar ambas con un rango de confianza del 95 %.
- Medir la convergencia de la simulación y la cobertura del rango.
- Evaluar la consistencia interna del modelo y la sensibilidad a los ajustes heurísticos.

**Impacto esperado.** Una herramienta funcional para cualquier cruce de la liga, con resultados auditables, y un caso de estudio que muestra el ciclo *datos → modelo → simulación → validación*.

---

## 3. ¿Cómo? Fundamento teórico

### 3.1 Goles como variable de conteo: la distribución de Poisson
Si los goles de un equipo en un partido ocurren de forma aproximadamente independiente y con una intensidad constante, el número de goles $X$ se modela con una distribución de Poisson de parámetro $\lambda$ (goles esperados):

$$
P(X = k) = \frac{e^{-\lambda}\lambda^{k}}{k!}, \qquad E[X] = \mathrm{Var}(X) = \lambda
$$

Para un partido con goles del local $X \sim \mathrm{Poisson}(\lambda)$ y del visitante $Y \sim \mathrm{Poisson}(\mu)$, **independientes**, la probabilidad de cada marcador es el producto

$$
P(X=i,\,Y=j) = \frac{e^{-\lambda}\lambda^{i}}{i!}\cdot\frac{e^{-\mu}\mu^{j}}{j!}
$$

Este es el enfoque clásico de Maher (1982), refinado después por Dixon y Coles (1997).

### 3.2 Estimación de los goles esperados
Sean $PJ_i$, $GF_i$ y $GC_i$ los partidos jugados, goles a favor y goles en contra del equipo $i$. Los promedios de la liga son

$$
\bar g_{GF}=\frac{\sum_i GF_i}{\sum_i PJ_i}, \qquad \bar g_{GC}=\frac{\sum_i GC_i}{\sum_i PJ_i}
$$

(en una liga cerrada ambos coinciden; con los datos del proyecto valen 1.504 goles por equipo y partido). Los índices relativos son

$$
\text{ataque}_i=\frac{GF_i/PJ_i}{\bar g_{GF}}, \qquad \text{defensa}_i=\frac{GC_i/PJ_i}{\bar g_{GC}}
$$

Un ataque mayor que 1 marca más que el promedio; una defensa mayor que 1 recibe más goles que el promedio (es débil). Para el local $L$ contra el visitante $V$:

$$
\lambda=\bar g_{GF}\cdot \text{ataque}_L\cdot \text{defensa}_V\cdot h, \qquad \mu=\bar g_{GC}\cdot \text{ataque}_V\cdot \text{defensa}_L\cdot \frac{1}{h}
$$

donde $h=1.08$ es la **ventaja de local**, un factor fijo: aumenta 8 % los goles esperados del local y reduce en la misma proporción los del visitante. No se estima con los datos porque la tabla no separa partidos de local y visitante.

Es una estructura **multiplicativa**: una tasa base ($\bar g$) multiplicada por factores relativos, igual que una tarifa de frecuencia en seguros.

**Ejemplo (América vs Guadalajara, sin ajustes).**
$\text{ataque}_{Am}=1.773$, $\text{defensa}_{Gd}=0.614$, $\text{ataque}_{Gd}=1.023$, $\text{defensa}_{Am}=0.886$.
$\lambda = 1.504 \times 1.773 \times 0.614 \times 1.08 \approx 1.77$ y $\mu = 1.504 \times 1.023 \times 0.886 / 1.08 \approx 1.26$.

### 3.3 Ajustes heurísticos por puntos y por forma
Se incluyen dos factores opcionales que corrigen $\lambda$ y $\mu$ en sentidos opuestos:

$$
f_{pts}=\mathrm{clip}\big(1+0.08\,(ppp_L-ppp_V);\,0.85,\,1.15\big), \qquad
f_{forma}=\mathrm{clip}\big(1+0.04\,(F_L-F_V);\,0.90,\,1.10\big)
$$

$$
\lambda \leftarrow \lambda\, f_{pts}f_{forma}, \qquad \mu \leftarrow \mu\,/\,(f_{pts}f_{forma})
$$

con $ppp$ los puntos por partido y $F\in[-1,1]$ el promedio de los últimos cinco resultados (victoria = 1, empate = 0, derrota = −1). Finalmente $\lambda$ y $\mu$ se acotan al intervalo $[0.2,\,4.0]$.

Estos coeficientes (0.08 y 0.04) son **heurísticos**: no se estimaron estadísticamente y se solapan con la información que ya contienen los goles. Por eso el cuaderno mide su efecto (sección 6) y evalúa el modelo con y sin ellos (sección 8).

**Ejemplo (América vs Guadalajara, con ajustes).** $ppp_{Am}-ppp_{Gd}=2.250-1.769=0.481$ y $F_{Am}-F_{Gd}=0.6-0=0.6$, de modo que $f_{pts}=1.0385$ y $f_{forma}=1.024$. Entonces $\lambda\approx1.77\times1.0634=1.88$ y $\mu\approx1.26/1.0634=1.19$.

### 3.4 Matriz de marcadores y probabilidades exactas
Se construye la matriz $M_{ij}=P(X=i,Y=j)$ para $i,j=0,\dots,10$ (se trunca en 10 goles; la masa omitida es despreciable) y se renormaliza para que sume 1. Las probabilidades del resultado se obtienen sumando regiones de la matriz:

$$
P(\text{local})=\sum_{i>j}M_{ij}, \qquad P(\text{empate})=\sum_{i=j}M_{ij}, \qquad P(\text{visitante})=\sum_{i<j}M_{ij}
$$

Los puntos esperados del local son $E[\text{pts}]=3P(\text{local})+P(\text{empate})$.

### 3.5 Corrección de Dixon-Coles (opcional)
La independencia entre los goles subestima los marcadores bajos empatados. Dixon y Coles (1997) corrigen las celdas 0-0, 0-1, 1-0 y 1-1 multiplicándolas por

$$
\tau_{00}=1-\lambda\mu\rho,\quad \tau_{01}=1+\lambda\rho,\quad \tau_{10}=1+\mu\rho,\quad \tau_{11}=1-\rho
$$

El parámetro $\rho$ no se pudo calibrar con estos datos (se necesitan resultados partido por partido), por lo que el valor por defecto es $\rho=0$ (sin corrección). La función existe para extender el modelo.

### 3.6 Simulación Monte Carlo
Se sortean $n$ marcadores de la distribución $M$ (se aplana la matriz y se muestrea con probabilidades $M_{ij}$). La frecuencia de cada resultado, $\hat p=k/n$, es una proporción binomial:

$$
E[\hat p]=p, \qquad \mathrm{SE}(\hat p)=\sqrt{\frac{p(1-p)}{n}} \le \frac{0.5}{\sqrt{n}}
$$

- **Ley de los grandes números:** $\hat p\to p$ cuando $n\to\infty$.
- **Teorema del límite central:** $\hat p\approx\mathcal N\big(p,\,p(1-p)/n\big)$, de donde el rango en el que debe caer la frecuencia simulada con 95 % de probabilidad es

$$
p \pm 1.96\sqrt{\frac{p(1-p)}{n}}
$$

Como el cálculo exacto existe, la simulación no es necesaria para obtener las probabilidades; se usa para **validar** el procedimiento, para generar marcadores aleatorios y para ilustrar la convergencia estocástica.

---

## 4. Metodología paso a paso

| Etapa | Actividad | Producto |
|---|---|---|
| 1. Captura de datos | Copiar la tabla general desde FBref a un CSV. | `data/tabla_liga_mx.csv` |
| 2. Validación | Comprobar PJ = W+D+L, Puntos = 3W+D, GF total = GC total, W total = L total y formas válidas. | 7 comprobaciones en el cuaderno |
| 3. Índices | Calcular ataque y defensa relativos por equipo. | Tabla de fuerzas |
| 4. Goles esperados | Calcular $\lambda$ y $\mu$ con ventaja de local y ajustes opcionales. | Función `tasas_goles` |
| 5. Distribución | Construir la matriz de marcadores con Poisson y renormalizar. | Función `matriz_goles` |
| 6. Cálculo exacto | Sumar regiones de la matriz. | Probabilidades exactas |
| 7. Simulación | Sortear $n$ marcadores y calcular frecuencias con rango del 95 %. | Función `predecir_partido` |
| 8. Validación del simulador | Estudiar la convergencia y la cobertura del rango. | Tablas y gráfica |
| 9. Consistencia interna | Comparar puntos por partido esperados y reales. | Correlación de Spearman |
| 10. Aplicación general | Calcular los 306 cruces y exportarlos. | `data/predicciones_todos_los_cruces.csv` |

Se fija la semilla del generador (`SEMILLA = 2026`) para que los resultados sean reproducibles; con `SEMILLA = None` cada ejecución produce una muestra distinta.

---

## 5. Resultados

### 5.1 Validación de los datos
Las siete comprobaciones de la captura manual se cumplen: 18 equipos sin repetir; PJ = W+D+L y Puntos = 3W+D en todos; 346 goles a favor y 346 en contra; 85 victorias y 85 derrotas; y suma de partidos par (230).

### 5.2 Predicciones de ejemplo (con ajustes)

| Partido | $\lambda$ - $\mu$ | Local | Empate | Visitante | Marcador más probable |
|---|---|---|---|---|---|
| América vs Guadalajara | 1.88 - 1.19 | 53.5 % | 22.5 % | 23.9 % | 1-1 (10.4 %) |
| Guadalajara vs UANL | 1.61 - 0.58 | 62.7 % | 24.3 % | 13.1 % | 1-0 (18.0 %) |

### 5.3 Efecto de los ajustes por puntos y forma

| Partido | Local sin → con ajustes | Visitante sin → con ajustes |
|---|---|---|
| América vs Guadalajara | 49.3 % → 53.5 % | 27.4 % → 23.9 % |
| Cruz Azul vs Toluca | 39.8 % → 42.2 % | 40.7 % → 38.3 % |
| Monterrey vs FC Juárez | 89.5 % → 93.6 % | 3.0 % → 1.6 % |
| Puebla vs América | 15.7 % → 11.1 % | 64.6 % → 72.4 % |

Los ajustes mueven las probabilidades entre 2 y 8 puntos porcentuales, así que no son despreciables; como son heurísticos, su calibración queda como trabajo futuro.

### 5.4 Convergencia y cobertura del simulador
El error máximo promedio entre la frecuencia simulada y la exacta (200 repeticiones, América vs Guadalajara) decrece como $1/\sqrt{n}$ y queda siempre cerca de la cota $0.5/\sqrt{n}$:

| $n$ | Error máximo promedio | Cota $0.5/\sqrt{n}$ |
|---|---|---|
| 100 | 0.0563 | 0.0500 |
| 1 000 | 0.0173 | 0.0158 |
| 10 000 | 0.0054 | 0.0050 |
| 100 000 | 0.0016 | 0.0016 |
| 1 000 000 | 0.0005 | 0.0005 |

(El error máximo de los tres resultados puede superar ligeramente la cota, que es la del error estándar de una sola proporción.)

La **cobertura** del rango del 95 % en 5 000 repeticiones con $n=10\,000$ fue de 94.7 % (local), 95.2 % (empate) y 94.8 % (visitante), prácticamente el 95 % teórico. Esto explica por qué, en una sola simulación, a veces un resultado cae fuera de su rango: ocurre aproximadamente una de cada veinte veces y no indica un error del código.

### 5.5 Consistencia interna
Los puntos por partido esperados de cada equipo, promediados contra los 17 rivales en casa y de visita, se comparan con los reales:

| Modelo | Correlación de Spearman | Error absoluto medio |
|---|---|---|
| Solo goles | 0.869 | 0.118 |
| Con ajustes | 0.910 | 0.095 |

El modelo con ajustes tiene ventaja por construcción, pues el factor $f_{pts}$ usa los puntos por partido reales; la comparación más honesta es la de solo goles. El mayor desacuerdo es Pachuca: sus goles (20 a favor, 18 en contra) sugieren unos 1.48 puntos por partido esperados, pero su tabla real es de 1.00, lo que indica un desempeño por debajo de lo que sus goles anticipan. Este tipo de diferencia es el que un modelo con más datos permitiría distinguir de la simple variabilidad.

---

## 6. Limitaciones

- **Poca información por equipo:** 12 o 13 partidos por equipo hacen que los índices de ataque y defensa sean inestables.
- **Sin separación local/visitante:** la ventaja de local es un valor fijo, no estimado.
- **Independencia de los goles:** se supone sin corrección calibrada de Dixon-Coles; la igualdad media = varianza de Poisson no se pudo contrastar sin datos por partido.
- **Heurísticos sin calibrar:** los coeficientes de los ajustes por puntos y forma y la ventaja de local son valores razonables, no estimados.
- **Sin validación fuera de muestra:** la tabla no contiene los resultados de cada partido, por lo que solo se evalúa la consistencia interna, no la capacidad predictiva.
- **Variables omitidas:** lesiones, alineaciones, calendario, calidad de los rivales ya enfrentados.

## 7. Trabajo futuro

- Obtener los resultados partido por partido y estimar los parámetros por **máxima verosimilitud** (modelo de Dixon y Coles), incluyendo ventaja de local y $\rho$.
- Evaluar fuera de muestra con la **puntuación de Brier** y la log-verosimilitud, y comparar contra una línea base (por ejemplo, la frecuencia histórica de resultados).
- Probar distribuciones con sobredispersión (binomial negativa) si los datos lo piden.
- Ponderar los partidos recientes con un decaimiento temporal.

---

## 8. Referencias

- Maher, M. J. (1982). Modelling association football scores. *Statistica Neerlandica*, 36(3), 109-118.
- Dixon, M. J., y Coles, S. G. (1997). Modelling association football scores and inefficiencies in the football betting market. *Journal of the Royal Statistical Society: Series C (Applied Statistics)*, 46(2), 265-280.
- Ross, S. M. *A First Course in Probability.* Pearson.
- FBref. Estadísticas de la Liga MX. https://fbref.com/en/comps/31/Liga-MX-Stats
- Documentación de NumPy (generadores aleatorios) y pandas. https://numpy.org/doc/ · https://pandas.pydata.org/docs/
