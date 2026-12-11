# Simulador estadístico de Blackjack: valor esperado, Monte Carlo y riesgo de ruina

Dada una mano inicial y la carta visible del dealer, el proyecto estima el **resultado esperado de cada acción** (Pedir, Quedarse, Doblar y Dividir) de dos maneras independientes: **simulación Monte Carlo** (con error estándar e intervalo de confianza) y **cálculo exacto** por probabilidad condicional y recursión. Con el cálculo exacto construye la tabla de mejores acciones, compara políticas de juego y mide el **riesgo de ruina** de una sesión.

**Autor:** Miguel Ángel Chávez Arreola · Licenciatura en Actuaría y Ciencia de Datos, UMSNH (EES Morelia)

---

## 1. Resumen ejecutivo

| | |
|---|---|
| **Problema** | Cuantificar el valor esperado y el riesgo de decisiones bajo incertidumbre cuando las cartas se extraen sin reemplazo. |
| **Enfoque** | Monte Carlo con error estándar e IC del 95 %, validado contra un cálculo exacto (recursión sobre la composición del mazo). Después, tabla de 550 combinaciones, valor esperado por política y simulación de sesiones. |
| **Resultado** | Simulación y cálculo exacto coinciden (cobertura del IC del 95 %: 94.0 %). Elegir la acción por valor esperado reduce la ventaja de la casa de 15.65 % a 2.25 % y la probabilidad de ruina de 41.0 % a 11.2 % en sesiones de 100 rondas. |
| **Habilidades demostradas** | Valor esperado y varianza, probabilidad condicional, muestreo sin reemplazo, simulación Monte Carlo, intervalos de confianza, riesgo de ruina, Python (NumPy, pandas, Matplotlib) y documentación reproducible. |

El valor esperado, la ventaja de la casa y la probabilidad de ruina son conceptos centrales en actuaría (valor esperado de una pérdida, recargo de seguridad y teoría del riesgo); aquí se estudian en un caso controlado donde el resultado exacto se puede verificar.

Documento teórico completo: [`docs/documento_teorico.md`](docs/documento_teorico.md)

## 2. Estructura del repositorio

```
simulador-blackjack-monte-carlo/
├── README.md
├── requirements.txt
├── docs/
│   └── documento_teorico.md                     # Porqué, para qué y cómo (marco teórico y metodología)
├── notebooks/
│   └── Simulador_Blackjack_Monte_Carlo.ipynb    # Producto principal (con resultados incluidos)
└── data/                                        # Generados por el cuaderno (no hay datos externos)
    ├── estrategia_exacta.csv                    # 550 combinaciones: EV de cada acción y mejor acción
    ├── ev_por_politica.csv                      # Valor esperado de tres políticas
    └── resumen_sesiones.csv                     # Riesgo de ruina y capital final por política
```

## 3. Datos

Este proyecto **no usa datos externos**: el mazo de 52 cartas y las reglas del juego definen el problema por completo. Los archivos de `data/` son resultados generados por el cuaderno:

- `estrategia_exacta.csv`: mano inicial, carta visible del dealer, valor esperado exacto de cada acción, mejor acción y probabilidad de recibir esa combinación.
- `ev_por_politica.csv`: valor esperado por ronda y ventaja de la casa para tres políticas.
- `resumen_sesiones.csv`: probabilidad de ruina, capital final promedio y percentiles de 3 000 sesiones simuladas por política.

## 4. Reglas del modelo

| Regla | Valor |
|---|---|
| Mazo | Una baraja de 52 cartas sin reemplazo; se retiran las tres cartas conocidas. |
| Dealer | Pide hasta tener 17 o más; se planta en todos los 17. |
| Blackjack natural | Paga 3 a 2; el dealer revisa su carta oculta. |
| Pedir / Doblar | Una sola carta adicional (doblar con apuesta doble) y el jugador se planta. |
| Dividir | Solo pares de igual valor; cada mano recibe una carta y se enfrenta al mismo dealer. |
| Resultado | En unidades de la apuesta inicial. |

Las acciones son simplificadas a propósito para poder calcular su valor esperado de forma exacta (ver limitaciones).

## 5. Requisitos del entorno

- Python 3.10 o superior
- `numpy`, `pandas`, `matplotlib` (y opcionalmente `ipywidgets` para la interfaz de menús)
- Tiempo de ejecución: unos 30 segundos. Memoria: cerca de 600 MB, por la recursión con memoria del cálculo exacto.
- No requiere conexión a internet.

```bash
pip install -r requirements.txt
```

## 6. Cómo ejecutarlo (paso a paso)

### Opción A: local
1. Clona el repositorio y entra a la carpeta:
   ```bash
   git clone https://github.com/<tu-usuario>/simulador-blackjack-monte-carlo.git
   cd simulador-blackjack-monte-carlo
   ```
2. (Opcional) Crea un entorno virtual e instala las dependencias:
   ```bash
   python -m venv .venv && source .venv/bin/activate   # en Windows: .venv\Scripts\activate
   pip install -r requirements.txt
   ```
3. Abre el cuaderno:
   ```bash
   jupyter notebook notebooks/Simulador_Blackjack_Monte_Carlo.ipynb
   ```
4. Ejecuta todas las celdas en orden (Kernel → Restart & Run All). Las rutas son relativas y los resultados se guardan en `data/`.

### Opción B: Google Colab
1. Abre el cuaderno desde GitHub en [Google Colab](https://colab.research.google.com/) (Archivo → Abrir cuaderno → GitHub).
2. Ejecuta todo (Entorno de ejecución → Ejecutar todo). Descarga los CSV de `data/` si los necesitas.

### Analizar una mano
La sección 10 del cuaderno ofrece una interfaz con menús para elegir las dos cartas del jugador y la visible del dealer. También se puede llamar directamente:

```python
comparar_caso(["8", "8", "10"], n=20_000)   # jugador 8 y 8 contra dealer 10
```

## 7. Contenido técnico

- Motor de simulación de rondas con las cuatro acciones, blackjack natural y un único dealer por ronda.
- Estimación Monte Carlo del valor esperado con error estándar e IC del 95 %.
- **Cálculo exacto** con distribución final del dealer por recursión y memoria (`lru_cache`).
- Estudio de **convergencia** y de **cobertura** del intervalo de confianza.
- Tabla exacta de las 550 combinaciones con mapa de calor.
- Valor esperado ponderado por política y estimación de la ventaja de la casa.
- **Riesgo de ruina** con 3 000 sesiones simuladas por política.
- Semilla fija (`SEMILLA = 2026`) para reproducibilidad.

## 8. Resultados principales

Ejemplo: jugador 8 y 8 contra dealer 10 (valor esperado exacto por ronda, en unidades de apuesta).

| Acción | Valor esperado exacto |
|---|---|
| Pedir | -0.5516 |
| Quedarse | -0.5576 |
| Doblar | -1.0216 |
| Dividir | -0.7254 |

Validación del simulador (10 y 6 contra 10, acción Pedir, valor exacto -0.5472):

| Rondas (n) | Error estándar | Error absoluto |
|---|---|---|
| 100 | 0.0795 | 0.0228 |
| 1 000 | 0.0249 | 0.0148 |
| 10 000 | 0.0080 | 0.0025 |
| 100 000 | 0.0025 | 0.0016 |

Políticas de juego (valor esperado por ronda sobre todas las manos iniciales posibles):

| Política | Valor esperado | Ventaja de la casa |
|---|---|---|
| Siempre quedarse | -0.1565 | 15.65 % |
| Pedir si el total es menor que 17 | -0.0643 | 6.43 % |
| Mejor acción por valor esperado | -0.0225 | 2.25 % |

Sesiones de hasta 100 rondas con 20 unidades de capital y apuesta de 1 unidad (3 000 sesiones):

| Política | Probabilidad de ruina | Capital final promedio | Percentil 5 | Percentil 95 |
|---|---|---|---|---|
| Mejor acción | 11.2 % | 17.88 | -0.5 | 37.5 |
| Siempre quedarse | 41.0 % | 6.21 | -0.5 | 20.5 |

## 9. Cambios respecto al código original

- El dealer juega **una sola vez** por ronda. Al dividir, el código original lo hacía jugar de nuevo contra cada mano.
- Se añadieron el blackjack natural (3 a 2) y la revisión de la carta oculta del dealer.
- Se añadieron error estándar e intervalo de confianza, el cálculo exacto, la tabla de estrategia, las políticas y las sesiones.
- Generador aleatorio con semilla para reproducir los resultados.

## 10. Limitaciones y trabajo futuro

- "Pedir" permite una sola carta, así que no se reproduce la estrategia básica completa. Por eso la ventaja de la casa del modelo (2.25 %) es mayor que la de un juego real con estrategia óptima.
- Una sola baraja, sin rendición ni seguro; al dividir, cada mano recibe una carta.
- Apuesta fija de una unidad y capital que puede quedar por debajo de cero en la ronda de la ruina.
- Trabajo futuro: programación dinámica para pedir cartas repetidamente, varios mazos y métricas de riesgo adicionales (valor en riesgo, pérdida esperada de cola).

## 11. Aviso y autoría

Proyecto de autoría propia con fines académicos de probabilidad y estadística. Los resultados provienen de un modelo simplificado y **no son una recomendación para apostar**: la ventaja de la casa es positiva en cualquier versión del juego.
