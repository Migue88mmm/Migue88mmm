# Documento teórico y metodológico

**Proyecto:** Modelo de probabilidad de captura y simulación con SQL
**Autor:** Miguel Ángel Chávez Arreola · Licenciatura en Actuaría y Ciencia de Datos, UMSNH

---

## 1. ¿Por qué? Problemática y contexto

### 1.1 Contexto
En actuaría y ciencia de datos es habitual enfrentar eventos cuya ocurrencia es incierta y depende de varios factores: que un siniestro ocurra, que un cliente pague, que un reclamo prospere. En todos los casos hay tres necesidades en común:

1. **Almacenar** los datos de forma ordenada, sin redundancia y con integridad.
2. **Calcular** la probabilidad teórica del evento a partir de reglas o parámetros.
3. **Contrastar** esa probabilidad con la frecuencia observada (o simulada) para validar el modelo.

Este proyecto resuelve las tres necesidades en un caso de estudio controlado y completamente documentado: la mecánica de captura de **Pokémon Rojo Fuego y Verde Hoja** (3.ª generación). Es un sistema con reglas públicas, parámetros discretos y una fórmula determinista de probabilidad, lo que permite verificar que el modelo funciona antes de aplicarlo a datos reales.

### 1.2 Problemática
Dada una criatura con una *tasa de captura base*, una *Poké Ball* (multiplicador), un *estado alterado* (multiplicador) y unos *puntos de vida* (HP) actuales, se requiere:

- conocer la probabilidad exacta de éxito en un intento;
- estimar cuántos éxitos se esperan en *n* intentos y con qué variabilidad;
- guardar cada experimento de forma que pueda consultarse y auditarse después.

### 1.3 Relevancia profesional
El proyecto demuestra, con un caso reproducible, competencias que se usan en trabajo actuarial y de datos: modelado de bases de datos relacionales, SQL analítico, modelos de probabilidad discreta, simulación Monte Carlo, verificación de modelos mediante intervalos de confianza y buenas prácticas de reproducibilidad.

---

## 2. ¿Para qué? Objetivos e impacto

**Objetivo general.** Diseñar e implementar una base de datos relacional normalizada, íntegra y optimizada que soporte un sistema de cálculo y simulación de la probabilidad de un evento aleatorio.

**Objetivos específicos**

- Construir un modelo entidad-relación y llevarlo hasta la tercera forma normal.
- Garantizar la integridad con claves primarias y foráneas y restricciones `CHECK`, `UNIQUE` y `NOT NULL`.
- Implementar la fórmula de probabilidad de captura con aritmética exacta.
- Simular los intentos con una distribución binomial y registrar cada experimento.
- Comparar la frecuencia experimental con la probabilidad teórica mediante consultas SQL e intervalos de confianza.
- Aplicar transacciones (`COMMIT`, `ROLLBACK`, `SAVEPOINT`) e índices y vistas para el rendimiento.

**Impacto esperado.** Un sistema reproducible que muestra de principio a fin el ciclo *datos → modelo → simulación → validación*, y que puede reutilizarse cambiando el catálogo (por ejemplo, de criaturas a pólizas o a tipos de riesgo).

---

## 3. ¿Cómo? Fundamento teórico

### 3.1 Ensayo de Bernoulli y distribución binomial
Cada intento de captura es un **ensayo de Bernoulli**: éxito con probabilidad *p*, fracaso con probabilidad 1 − *p*. Si se realizan *n* intentos independientes con la misma *p*, el número de éxitos *X* sigue una distribución **binomial**:

$$
X \sim \mathrm{Bin}(n, p), \qquad P(X = k) = \binom{n}{k} p^k (1-p)^{n-k}
$$

Sus momentos son:

$$
E[X] = np, \qquad \mathrm{Var}(X) = np(1-p), \qquad \sigma_X = \sqrt{np(1-p)}
$$

La **frecuencia experimental** es $\hat{p} = X/n$, con

$$
E[\hat{p}] = p, \qquad \mathrm{SE}(\hat{p}) = \sqrt{\frac{p(1-p)}{n}}
$$

### 3.2 Ley de los grandes números y teorema del límite central
- **Ley de los grandes números:** $\hat{p} \to p$ cuando $n \to \infty$. Por eso la frecuencia experimental se acerca a la teórica al aumentar los intentos.
- **Teorema del límite central:** para *n* suficientemente grande, $\hat{p} \approx \mathcal{N}\!\left(p,\ \tfrac{p(1-p)}{n}\right)$. De ahí el intervalo aproximado al 95 % para la frecuencia esperada:

$$
p \;\pm\; 1.96\sqrt{\frac{p(1-p)}{n}}
$$

Este intervalo no es un intervalo de confianza para *p* (que aquí es conocida), sino el **rango dentro del cual debe caer $\hat{p}$ en ~95 % de las ejecuciones**. Se usa para validar el simulador.

### 3.3 Fórmula de probabilidad de captura (3.ª generación)
Sean:

- $a$: tasa de captura base del Pokémon (1 a 255);
- $m_b$: multiplicador de la Poké Ball;
- $m_e$: multiplicador del estado alterado;
- $HP_{\max}$ y $HP_{act}$: puntos de vida máximos y actuales.

Todas las divisiones son **enteras** (piso) y las raíces son raíces enteras:

1. Tasa con Poké Ball: $a_1 = \lfloor a \cdot m_b \rfloor$
2. Efecto de los HP: $a_2 = \left\lfloor \dfrac{(3\,HP_{\max} - 2\,HP_{act})\, a_1}{3\,HP_{\max}} \right\rfloor$
3. Efecto del estado: $a_3 = \max\!\left(1,\ \lfloor a_2 \cdot m_e \rfloor\right)$
4. Si $a_3 \ge 255$, la captura está garantizada: $p = 1$.
5. En otro caso se calcula el umbral de sacudida:

$$
b = \left\lfloor \frac{1\,048\,560}{\left\lfloor \sqrt{\sqrt{\left\lfloor \dfrac{16\,711\,680}{a_3} \right\rfloor}}\ \right\rfloor} \right\rfloor
$$

6. La captura exige superar **cuatro comprobaciones independientes**, cada una con probabilidad $b/65\,536$:

$$
p = \left(\frac{b}{65\,536}\right)^4
$$

**Ejemplo (Snorlax, $a=25$, 40/160 HP, Pokeball, estado Normal):**
$a_1 = 25$; $a_2 = \lfloor 10\,000/480 \rfloor = 20$; $a_3 = 20$; $\lfloor 16\,711\,680/20 \rfloor = 835\,584 \to \lfloor\sqrt{\sqrt{835\,584}}\rfloor = 30$; $b = \lfloor 1\,048\,560/30 \rfloor = 34\,952$;
$p = (34\,952/65\,536)^4 \approx 0.0809$ (8.09 %).

### 3.4 Interpretación de los factores
| Factor | Efecto en $p$ | Observación del proyecto |
|---|---|---|
| Tasa base $a$ | Crece con $a$ | Mewtwo ($a=3$) apenas llega a 4.37 % aun con Ultraball y dormido. |
| Multiplicador de Poké Ball | Crece con $m_b$ | Superball (1.5) frente a Pokeball (1.0). |
| Estado alterado | Crece con $m_e$ | Dormido/Congelado (2.0) frente a Normal (1.0). |
| HP actuales | Menos HP → mayor $p$ | El término $3HP_{\max}-2HP_{act}$ crece al bajar $HP_{act}$. |

### 3.5 Aritmética exacta
Con multiplicadores decimales (1.5, 2.0) y divisiones enteras, el redondeo de punto flotante podría alterar el piso en casos límite. Por eso el cálculo usa `fractions.Fraction`, el operador `//` y `math.isqrt`, que reproducen la fórmula sin error numérico.

### 3.6 Fundamento de base de datos
- **Modelo entidad-relación** con ocho entidades; la relación Pokémon–Tipo es N:M y se resuelve con una tabla intermedia de clave compuesta.
- **Normalización:** 1FN (atributos atómicos; los tipos son filas, no listas), 2FN (sin dependencias parciales) y 3FN (sin dependencias transitivas; cada dato descriptivo vive en un solo catálogo).
- **Desnormalización deliberada:** `Historial_Simulaciones` conserva `probabilidad_teorica`, `frecuencia_experimental` y `capturas_fallidas`, valores derivables, porque el historial es un **registro del experimento tal como se ejecutó** y no debe cambiar si el catálogo se modifica. La coherencia se protege con `CHECK (capturas_exitosas + capturas_fallidas = numero_intentos)`.
- **Propiedades ACID:** las transacciones garantizan que un conjunto de operaciones se aplique completo (`COMMIT`) o no se aplique (`ROLLBACK`).

---

## 4. Metodología paso a paso

| Etapa | Actividad | Entregable |
|---|---|---|
| 1. Diseño conceptual | Identificar entidades, relaciones y supuestos; dibujar el modelo E-R. | Diagrama E-R |
| 2. Normalización | Verificar 1FN, 2FN y 3FN y justificar el campo calculado del historial. | Tablas normalizadas |
| 3. Implementación física | Crear tablas con tipos y restricciones; activar `PRAGMA foreign_keys = ON`. | `sql/esquema.sql` |
| 4. Carga de datos | Catálogos (17 tipos, 7 Poké Balls, 6 estados) y los 151 Pokémon desde PokéAPI, dentro de una transacción. Se ajusta a la 3.ª generación: se descarta el tipo Hada y los Pokémon que quedan sin tipo reciben Normal. | `data/Pokemon_Captura.db` |
| 5. Cálculo teórico | Implementar `calcular_captura` con aritmética exacta. | Función validada con el ejemplo de Snorlax |
| 6. Simulación | Generar $X \sim \mathrm{Bin}(n,p)$ con NumPy y guardar el experimento. | Tabla `Historial_Simulaciones` |
| 7. Consultas | 15 consultas SQL de distinta complejidad. | `sql/consultas.sql` |
| 8. Transacciones | Cuatro casos: confirmada, cancelada, con `SAVEPOINT` y con error. | Cuaderno, sección 10 |
| 9. Optimización | Índices, vistas y verificación con `EXPLAIN QUERY PLAN`. | Cuaderno, sección 11 |
| 10. Validación | Comparar $\hat{p}$ con $p$ y con el rango del 95 %. | Tabla y gráficas |

### 4.1 Validación de integridad
- `PRAGMA foreign_key_check` debe devolver cero errores.
- Una consulta busca simulaciones donde éxitos + fallos ≠ intentos (debe devolver cero filas).
- Un `INSERT` inválido (15 capturas en 10 intentos) debe ser rechazado por el `CHECK` y deshacerse con `ROLLBACK`.

### 4.2 Criterio de validación del simulador
Para cada escenario con $0 < p < 1$ se calcula el rango $p \pm 1.96\sqrt{p(1-p)/n}$. El simulador se considera consistente si la frecuencia experimental cae dentro de ese rango en la gran mayoría de las ejecuciones (≈ 95 %). En los escenarios con $p = 1$ la frecuencia debe ser exactamente 1, pues no hay variación. Para que los resultados sean reproducibles, el cuaderno fija la semilla del generador aleatorio (`SEMILLA = 2026`); con `SEMILLA = None` cada ejecución produce una muestra distinta.

---

## 5. Resultados

| Escenario | HP | n | Tasa mod. | $p$ teórica | $E[X]$ | $\sigma_X$ | Rango 95 % |
|---|---|---|---|---|---|---|---|
| Pikachu, Ultraball, Dormido | 20/65 | 1000 | 604 | 100.00 % | 1000.0 | 0.0 | 100 % – 100 % |
| Mewtwo, Masterball, Normal | 30/150 | 500 | 255 | 100.00 % | 500.0 | 0.0 | 100 % – 100 % |
| Mewtwo, Ultraball, Dormido | 30/150 | 500 | 10 | 4.37 % | 21.8 | 4.6 | 2.5 % – 6.2 % |
| Snorlax, Superball, Paralizado | 40/160 | 800 | 45 | 19.75 % | 158.0 | 11.3 | 16.9 % – 22.6 % |
| Snorlax, Pokeball, Normal | 40/160 | 800 | 20 | 8.09 % | 64.7 | 7.7 | 6.2 % – 10.0 % |
| Caterpie, Pokeball, Normal | 20/45 | 300 | 179 | 78.46 % | 235.4 | 7.1 | 73.7 % – 83.2 % |
| Abra, Pokeball, Normal | 30/40 | 600 | 100 | 40.96 % | 245.7 | 12.0 | 36.9 % – 45.0 % |

**Observaciones**

- **Captura garantizada:** con tasa modificada ≥ 255 (Pikachu) o Master Ball, $p=1$ y no hay variación aleatoria.
- **Efecto combinado de Poké Ball y estado:** Snorlax pasa de 8.09 % a 19.75 % (más del doble) con los mismos HP.
- **Efecto de la tasa base:** Mewtwo ($a=3$) sigue en 4.37 % aun con Ultraball y dormido; Caterpie ($a=255$) alcanza 78.46 % con una Pokeball.
- **Efecto de los HP:** a menos vida, mayor tasa modificada y mayor probabilidad.
- **Variabilidad:** $\mathrm{SE}(\hat{p})$ disminuye con $\sqrt{n}$, de modo que más intentos producen frecuencias más cercanas a la teórica.

---

## 6. Extensiones teóricas posibles

- **Distribución geométrica:** el número de intentos hasta el primer éxito tiene $E[N] = 1/p$ (por ejemplo, ≈ 12.4 intentos esperados para Snorlax con Pokeball). Sirve para estimar el *costo esperado* de lograr una captura.
- **Intervalos exactos** de Clopper-Pearson y **prueba χ²** de bondad de ajuste para contrastar formalmente la simulación.
- **Otros modelos de conteo** (Poisson) para eventos raros, y analogías con modelos de frecuencia de siniestros en seguros.

---

## 7. Limitaciones

- Modelo restringido a la 3.ª generación y a los 151 Pokémon de Kanto.
- La Safari Ball no se modela.
- Los intentos se suponen independientes y con $p$ constante (los HP no cambian entre intentos).
- La carga inicial depende de la disponibilidad de PokéAPI.

---

## 8. Referencias

- Bulbapedia. *Catch rate* (mecánica de captura de la 3.ª generación). https://bulbapedia.bulbagarden.net/wiki/Catch_rate
- PokéAPI. Documentación de la API pública. https://pokeapi.co/docs/v2
- Ross, S. M. *Introducción a la estadística / A First Course in Probability.* Pearson.
- Elmasri, R. y Navathe, S. *Fundamentals of Database Systems.* Pearson.
- Documentación oficial de SQLite. https://www.sqlite.org/docs.html
