# Documento teórico y metodológico

**Proyecto:** Simulador estadístico de Blackjack: valor esperado, Monte Carlo y riesgo de ruina
**Autor:** Miguel Ángel Chávez Arreola · Licenciatura en Actuaría y Ciencia de Datos, UMSNH

---

## 1. ¿Por qué? Problemática y contexto

### 1.1 Contexto
El Blackjack es un caso de estudio útil para la probabilidad aplicada: las reglas son públicas, el espacio de resultados es finito y las cartas se extraen **sin reemplazo**, por lo que las probabilidades cambian conforme se reparten cartas. Además reúne tres ideas centrales del trabajo actuarial:

- el **valor esperado** de un resultado aleatorio (pérdida o ganancia media por ronda);
- la **ventaja de la casa**, que es el valor esperado negativo para el jugador y equivale al margen con el que un asegurador carga una prima por encima de la pérdida esperada;
- el **riesgo de ruina**: aun con un valor esperado conocido, un capital finito puede agotarse por la variabilidad de los resultados.

### 1.2 Problemática
Dadas las dos cartas del jugador y la carta visible del dealer, se quiere:

1. conocer el valor esperado de cada acción (Pedir, Quedarse, Doblar y Dividir) y decidir cuál es mejor;
2. comprobar que una simulación aleatoria reproduce ese valor esperado y medir su error;
3. cuantificar qué tanto cambia el resultado y el riesgo de ruina según la política de decisión.

### 1.3 Relevancia profesional
El proyecto combina estimación por simulación, validación contra una solución exacta, intervalos de confianza y análisis de riesgo, que son competencias de trabajo actuarial y de ciencia de datos. El error de estimación y la cobertura de los intervalos son temas que aparecen siempre que un resultado se obtiene por simulación (por ejemplo, en modelos de capital o de reservas).

---

## 2. ¿Para qué? Objetivos e impacto

**Objetivo general.** Estimar y validar el valor esperado y el riesgo de las decisiones de un jugador de Blackjack bajo un modelo explícito, mediante simulación Monte Carlo y cálculo exacto.

**Objetivos específicos**

- Implementar un motor de simulación fiel a las reglas del modelo, con cartas sin reemplazo.
- Estimar el valor esperado de cada acción con error estándar e intervalo de confianza del 95 %.
- Calcular el valor esperado **exacto** por probabilidad condicional y recursión.
- Validar la simulación contra el cálculo exacto (diferencias, convergencia y cobertura del intervalo).
- Construir la tabla de mejores acciones para 550 combinaciones y comparar políticas de juego.
- Medir el riesgo de ruina de una sesión con una simulación del capital.

**Impacto esperado.** Un análisis reproducible donde cada número estimado por simulación puede contrastarse con su valor exacto, y un ejemplo claro de la diferencia entre el valor esperado y el riesgo.

---

## 3. ¿Cómo? Fundamento teórico

### 3.1 Resultado de una ronda y valor esperado
El resultado neto de una ronda, medido en unidades de la apuesta inicial, es una variable aleatoria $U$:

| Situación | Valor de $U$ |
|---|---|
| Gana / pierde / empata | $+1$ / $-1$ / $0$ |
| Gana con blackjack natural | $+1.5$ |
| Dobla y gana / pierde | $+2$ / $-2$ |
| Divide | suma de los resultados de las dos manos |

El valor esperado y la varianza son $EV=E[U]$ y $\mathrm{Var}(U)=E[U^2]-EV^2$. Un valor esperado negativo equivale a una **ventaja de la casa** de $-EV$ por unidad apostada.

### 3.2 Cartas sin reemplazo y probabilidad condicional
Las cartas se extraen de un mazo de 52 sin reemplazo, así que las extracciones **no son independientes**. Si quedan $N$ cartas y $c_k$ son de la clase de valor $k$, la probabilidad de que la siguiente carta sea de esa clase es $c_k/N$, y por la regla de la cadena la probabilidad de una secuencia de cartas es el producto de estas probabilidades condicionales, actualizando las cantidades en cada paso.

Para el cálculo se agrupan las cartas en **10 clases de valor** (As, 2 a 9 y "diez", que reúne 10, J, Q y K). El mazo inicial es $(4,4,4,4,4,4,4,4,4,16)$ y se le retiran las tres cartas conocidas.

### 3.3 Distribución final del dealer (recursión)
El dealer pide carta mientras su mejor total sea menor que 17. Sea $f(C,\,d,\,a)$ el vector de probabilidades de que el dealer termine en 17, 18, 19, 20, 21 o se pase, dado el mazo restante $C$, el total "duro" $d$ (ases contados como 1) y si tiene as $a$. El mejor total es $d+10$ si $a$ y $d+10\le 21$; en otro caso es $d$. La recursión es

$$
f(C,d,a)=\sum_{k:\,c_k>0}\frac{c_k}{N}\;f\big(C-e_k,\;d+(k+1),\;a\lor(k=0)\big)
$$

con los casos base: si el mejor total es al menos 17, el vector es degenerado en ese total; si $d>21$, el dealer se pasa. Como muchas ramas llegan a la misma composición del mazo, los resultados se guardan en memoria (`lru_cache`), lo que hace el cálculo muy rápido.

El valor esperado de un total del jugador $t$ contra el dealer es

$$
EV(t)=P(\text{dealer se pasa})+\sum_{r<t}P(r)-\sum_{r>t}P(r)
$$

y vale $-1$ si el jugador se pasa de 21 (en ese caso el dealer ya no juega).

### 3.4 Valor esperado exacto de cada acción
Se enumera primero la carta oculta del dealer $h$ con probabilidad $c_h/N$. Si el dealer completa un blackjack natural, la ronda termina (el jugador pierde 1, salvo que también tenga natural, caso en que empata). Si el jugador tiene natural y el dealer no, gana 1.5. En el resto:

- **Quedarse:** $EV(t)$ con la distribución $f$ del mazo restante.
- **Pedir:** se enumera la carta $k$ que roba el jugador, con probabilidad $c_k/(N-1)$, y se evalúa $EV(t')$ con el total $t'$ resultante y el mazo sin esa carta.
- **Doblar:** el mismo cálculo que Pedir, multiplicado por 2. Por eso $EV(\text{Doblar})=2\,EV(\text{Pedir})$ en este modelo.
- **Dividir:** se enumeran las dos cartas nuevas $k_1,k_2$; ambas manos se comparan contra **la misma** distribución del dealer, calculada con el mazo restante, y se suman sus resultados.

Como las cartas $h$, $k$, $k_1$ y $k_2$ se roban en ese orden del mismo mazo, el cálculo es equivalente a la simulación y ambos deben coincidir.

### 3.5 Estimación Monte Carlo
Se simulan $n$ rondas con resultados $u_1,\dots,u_n$ independientes e idénticamente distribuidos. El estimador, su error estándar y el intervalo de confianza son

$$
\widehat{EV}=\bar u,\qquad \mathrm{SE}=\frac{s}{\sqrt n},\qquad \widehat{EV}\pm 1.96\,\mathrm{SE}
$$

- **Ley de los grandes números:** $\widehat{EV}\to EV$ cuando $n\to\infty$.
- **Teorema del límite central:** $\widehat{EV}$ es aproximadamente normal, de donde el intervalo del 95 %. El error disminuye como $1/\sqrt{n}$: para reducirlo a la mitad hay que simular cuatro veces más rondas.
- **Cobertura:** si el intervalo es correcto, en aproximadamente el 95 % de las repeticiones contiene al valor exacto. Como se conoce el valor exacto, esta propiedad se puede **comprobar empíricamente**.

### 3.6 Valor esperado de una política
Una política asigna una acción a cada combinación (mano inicial $m$, carta visible $u$). Su valor esperado por ronda es

$$
EV_{\text{pol}}=\sum_{(m,u)}P(m,u)\;EV\big(\text{acción}(m,u)\big)
$$

donde $P(m,u)$ es la probabilidad de recibir esa combinación, calculada con probabilidades condicionales secuenciales (sumando los dos órdenes posibles de las cartas del jugador). Las probabilidades de las 550 combinaciones suman 1, lo que sirve como comprobación.

### 3.7 Riesgo de ruina
Con apuestas de una unidad, el capital tras $k$ rondas es una **caminata aleatoria** con incremento medio negativo $EV$ por ronda. La **ruina** ocurre si el capital llega a cero o menos antes de terminar la sesión. Con un valor esperado cercano a cero, la ruina es posible por pura variabilidad; con una deriva más negativa, la probabilidad de ruina crece rápidamente. Se estima por simulación de sesiones y se reportan, además, el capital final promedio y los percentiles 5 y 95 (el percentil 5 es una medida de pérdida en el peor 5 % de los casos, análoga a un valor en riesgo).

---

## 4. Metodología paso a paso

| Etapa | Actividad | Producto |
|---|---|---|
| 1. Modelo | Definir reglas, acciones y resultados en unidades. | Tabla de reglas |
| 2. Motor | Simular una ronda con cartas sin reemplazo y un único dealer. | Funciones `jugar_ronda`, `simular_accion` |
| 3. Estimación | Estimar EV, error estándar e IC del 95 % por acción. | Función `estimar_accion` |
| 4. Cálculo exacto | Recursión sobre la composición del mazo. | Función `ev_exacto` |
| 5. Validación | Comparar simulación y exacto; convergencia y cobertura. | Tablas y gráfica |
| 6. Estrategia | Evaluar 550 combinaciones y elegir la mejor acción. | `data/estrategia_exacta.csv` |
| 7. Políticas | Ponderar por la probabilidad de cada combinación. | `data/ev_por_politica.csv` |
| 8. Riesgo | Simular 3 000 sesiones por política. | `data/resumen_sesiones.csv` |

Se fija la semilla del generador (`SEMILLA = 2026`) para que los resultados sean reproducibles.

---

## 5. Resultados

### 5.1 Simulación frente a cálculo exacto
En las 14 acciones comparadas (cuatro manos de ejemplo), las diferencias entre el valor simulado y el exacto son del tamaño del error aleatorio. Una quedó ligeramente fuera de su intervalo del 95 % (jugador A y 7 contra 9, acción Quedarse), a cerca de 2 errores estándar, lo cual es esperable: cada intervalo falla aproximadamente una de cada veinte veces.

| Mano | Acción | EV exacto |
|---|---|---|
| 8 y 8 contra 10 | Pedir / Quedarse / Doblar / Dividir | -0.5516 / -0.5576 / -1.0216 / -0.7254 |
| 10 y 6 contra 10 | Pedir / Quedarse / Doblar | -0.5472 / -0.5803 / -1.0127 |
| A y A contra 6 | Pedir / Quedarse / Doblar / Dividir | 0.1240 / -0.1035 / 0.2479 / 0.7583 |
| A y 7 contra 9 | Pedir / Quedarse / Doblar | -0.1272 / -0.1788 / -0.2545 |

### 5.2 Convergencia y cobertura
Para 10 y 6 contra 10 con la acción Pedir (EV exacto $-0.5472$):

| $n$ | EV simulado | Error estándar | Error absoluto |
|---|---|---|---|
| 100 | -0.5700 | 0.0795 | 0.0228 |
| 1 000 | -0.5620 | 0.0249 | 0.0148 |
| 10 000 | -0.5497 | 0.0080 | 0.0025 |
| 100 000 | -0.5488 | 0.0025 | 0.0016 |

El error estándar cae como $1/\sqrt n$ (de 0.0795 a 0.0025 al multiplicar $n$ por 1 000). La cobertura empírica del intervalo del 95 % fue de **94.0 %** en 300 repeticiones de 2 000 rondas, consistente con el 95 % teórico.

### 5.3 Tabla de mejores acciones
De las 550 combinaciones, la mejor acción es Pedir en 223, Quedarse en 171, Doblar en 136 y Dividir en 20. Aparecen patrones conocidos de la estrategia básica: doblar con 11, dividir ases y plantarse con totales altos. La probabilidad de recibir un blackjack natural es 4.83 %, que coincide con el cálculo directo para una baraja: $2\cdot\frac{4}{52}\cdot\frac{16}{51}\approx 0.0483$.

### 5.4 Valor esperado por política

| Política | Valor esperado por ronda | Ventaja de la casa |
|---|---|---|
| Siempre quedarse | -0.1565 | 15.65 % |
| Pedir si el total es menor que 17 | -0.0643 | 6.43 % |
| Mejor acción por valor esperado | -0.0225 | 2.25 % |

### 5.5 Riesgo de ruina
Sesiones de hasta 100 rondas, capital inicial de 20 unidades y apuesta de 1 unidad (3 000 sesiones por política):

| Política | Probabilidad de ruina | Capital final promedio (error estándar) | Mediana | Percentil 95 |
|---|---|---|---|---|
| Mejor acción | 11.2 % | 17.88 (0.209) | 18.0 | 37.5 |
| Siempre quedarse | 41.0 % | 6.21 (0.135) | 4.0 | 20.5 |

El capital final promedio de la mejor acción (17.88) es consistente con $20+100\times(-0.0225)=17.75$. Las dos políticas tienen valor esperado negativo, pero el riesgo de ruina es muy distinto: la política con mayor deriva negativa agota el capital en cuatro de cada diez sesiones.

---

## 6. Limitaciones

- **Acciones simplificadas.** "Pedir" permite una sola carta adicional; no hay estrategia de pedir repetidamente. Por eso la ventaja de la casa del modelo (2.25 %) es mayor que la de un juego real con estrategia óptima.
- **Reglas reducidas.** Una sola baraja, el dealer se planta en todos los 17, sin rendición ni seguro, y al dividir cada mano recibe una sola carta.
- **Agrupación por clases.** El cálculo exacto trata igual el 10, J, Q y K, lo cual es correcto porque solo importa el valor.
- **Apuestas y capital.** La apuesta es fija; el capital puede quedar por debajo de cero en la ronda de ruina porque doblar y dividir arriesgan más de una unidad.
- **Error de la simulación de sesiones.** Con 3 000 sesiones, la probabilidad de ruina tiene un error estándar de alrededor de 0.6 puntos porcentuales para la mejor acción.

## 7. Trabajo futuro

- Permitir pedir cartas de forma repetida y obtener la estrategia óptima completa por programación dinámica.
- Considerar varios mazos y el conteo de cartas, y comparar con el valor esperado exacto.
- Calcular la varianza exacta por acción y métricas de riesgo adicionales (valor en riesgo y pérdida esperada de cola).
- Aproximar la probabilidad de ruina con resultados teóricos de caminatas aleatorias y compararla con la simulación.

---

## 8. Referencias

- Thorp, E. O. (1966). *Beat the Dealer.* Random House.
- Griffin, P. A. (1979). *The Theory of Blackjack.* Gambling Times.
- Ross, S. M. *A First Course in Probability.* Pearson.
- Feller, W. (1968). *An Introduction to Probability Theory and Its Applications*, vol. 1 (ruina del jugador). Wiley.
- Documentación de NumPy y pandas. https://numpy.org/doc/ · https://pandas.pydata.org/docs/
