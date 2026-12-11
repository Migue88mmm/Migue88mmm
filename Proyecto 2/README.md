# Predicción de partidos de la Liga MX con Poisson y simulación Monte Carlo

Modelo estadístico que estima la probabilidad de **victoria local, empate y victoria visitante** para cualquier partido de la Liga MX. A partir de la tabla general del torneo, calcula los goles esperados de cada equipo, construye la distribución de marcadores con la **distribución de Poisson** y contrasta el **cálculo exacto** con una **simulación Monte Carlo**.

**Autor:** Miguel Ángel Chávez Arreola · Licenciatura en Actuaría y Ciencia de Datos, UMSNH (EES Morelia)

---

## 1. Resumen ejecutivo

| | |
|---|---|
| **Problema** | Cuantificar la incertidumbre de un partido de fútbol: ¿qué tan probable es cada resultado y cada marcador? |
| **Enfoque** | Goles esperados a partir de índices de ataque y defensa; matriz de marcadores con Poisson; simulación Monte Carlo con rango de confianza del 95 %. |
| **Resultado** | Probabilidades para los 306 cruces posibles de la liga; la simulación reproduce el cálculo exacto con cobertura del rango del 95 % cercana al 95 %. |
| **Habilidades demostradas** | Distribuciones de conteo (Poisson), simulación Monte Carlo, intervalos y error estándar, validación de datos, Python (NumPy, pandas, Matplotlib), documentación reproducible. |

El modelo de conteo con factores multiplicativos (tasa base × índices relativos) es el mismo esquema que se usa en seguros para modelar la frecuencia de siniestros, por lo que el proyecto sirve como ejercicio de práctica de modelación de frecuencias.

Documento teórico completo: [`docs/documento_teorico.md`](docs/documento_teorico.md)

## 2. Estructura del repositorio

```
prediccion-liga-mx/
├── README.md
├── requirements.txt
├── docs/
│   └── documento_teorico.md                  # Porqué, para qué y cómo (marco teórico y metodología)
├── notebooks/
│   └── Prediccion_Partidos_Liga_MX.ipynb     # Producto principal (con resultados incluidos)
└── data/
    ├── tabla_liga_mx.csv                     # Tabla general capturada de FBref
    └── predicciones_todos_los_cruces.csv     # Probabilidades de los 306 cruces (generado)
```

## 3. Datos

- **Fuente:** tabla general de la Liga MX en FBref (https://fbref.com/en/comps/31/Liga-MX-Stats), copiada manualmente a `data/tabla_liga_mx.csv`.
- **Torneo y fecha de captura:** Apertura 2026, con 12 o 13 partidos por equipo. Fecha de captura: _completar_.
- **Columnas:** `Rk` (posición), `Equipo`, `Partidos disputados`, `W` (victorias), `D` (empates), `L` (derrotas), `GF` (goles a favor), `GC` (goles en contra), `Puntos` y `Últimos 5` (forma reciente).
- **Validación de la captura manual:** el cuaderno comprueba que PJ = W + D + L, que Puntos = 3W + D, que los goles a favor totales igualen a los goles en contra totales, que las victorias totales igualen a las derrotas totales y que cada equipo tenga cinco resultados válidos en la forma reciente. Esas comprobaciones pasan con los datos incluidos.
- **Nota:** el equipo "Atlante" ocupa desde el Apertura 2026 la plaza de Mazatlán FC.

## 4. Requisitos del entorno

- Python 3.10 o superior
- `numpy`, `pandas`, `matplotlib` (y opcionalmente `ipywidgets` para la interfaz de menús)
- No requiere conexión a internet: los datos están en el repositorio.

```bash
pip install -r requirements.txt
```

## 5. Cómo ejecutarlo (paso a paso)

### Opción A: local
1. Clona el repositorio y entra a la carpeta:
   ```bash
   git clone https://github.com/<tu-usuario>/prediccion-liga-mx.git
   cd prediccion-liga-mx
   ```
2. (Opcional) Crea un entorno virtual e instala las dependencias:
   ```bash
   python -m venv .venv && source .venv/bin/activate   # en Windows: .venv\Scripts\activate
   pip install -r requirements.txt
   ```
3. Abre el cuaderno:
   ```bash
   jupyter notebook notebooks/Prediccion_Partidos_Liga_MX.ipynb
   ```
4. Ejecuta todas las celdas en orden (Kernel → Restart & Run All). Las rutas son relativas.

### Opción B: Google Colab
1. Abre el cuaderno desde GitHub en [Google Colab](https://colab.research.google.com/) (Archivo → Abrir cuaderno → GitHub).
2. Sube la carpeta `data/` al entorno (o clona el repositorio con `!git clone`) y ejecuta todo.

### Predecir un partido cualquiera
Una vez ejecutadas las celdas del modelo, en una celda nueva:

```python
predecir_partido("Cruz Azul", "Toluca", n_simulaciones=50_000)
predecir_partido("Chivas", "Pumas")      # también acepta apodos
```

La sección 10 del cuaderno incluye una interfaz con menús desplegables para elegir equipos y número de simulaciones.

## 6. Contenido técnico

- **Validación de datos** antes de modelar (7 comprobaciones).
- **Índices de ataque y defensa** por equipo, relativos al promedio de la liga.
- **Goles esperados** con ventaja de local (1.08) y ajustes opcionales por puntos por partido y forma reciente.
- **Matriz de marcadores** (0 a 10 goles por equipo) con Poisson y corrección opcional de Dixon-Coles.
- **Cálculo exacto** de las probabilidades y **simulación Monte Carlo** con rango del 95 %.
- **Estudio de convergencia** (error ∝ 1/√n) y de **cobertura** del rango del 95 %.
- **Consistencia interna:** puntos por partido esperados frente a reales (correlación de Spearman).
- **Mapa de calor** con los 306 cruces y exportación a CSV.
- Semilla fija (`SEMILLA = 2026`) para reproducibilidad.

## 7. Resultados principales

Ejemplo (con ajustes, América de local):

| Partido | Goles esperados | Gana local | Empate | Gana visitante | Marcador más probable |
|---|---|---|---|---|---|
| América vs Guadalajara | 1.88 - 1.19 | 53.5 % | 22.5 % | 23.9 % | 1-1 (10.4 %) |
| Guadalajara vs UANL | 1.61 - 0.58 | 62.7 % | 24.3 % | 13.1 % | 1-0 (18.0 %) |

Validación del simulador:

| Simulaciones (n) | Error máximo promedio | Cota 0.5/√n |
|---|---|---|
| 100 | 0.0563 | 0.0500 |
| 1 000 | 0.0173 | 0.0158 |
| 10 000 | 0.0054 | 0.0050 |
| 100 000 | 0.0016 | 0.0016 |
| 1 000 000 | 0.0005 | 0.0005 |

La cobertura empírica del rango del 95 % en 5 000 repeticiones fue de 94.7 %, 95.2 % y 94.8 % para victoria local, empate y victoria visitante.

Consistencia interna (puntos por partido esperados vs reales): correlación de Spearman de **0.869** usando solo goles y **0.910** con los ajustes. Los ajustes llevan ventaja por construcción, porque usan los puntos por partido reales.

## 8. Limitaciones y trabajo futuro

- Con 12 o 13 partidos por equipo, los índices de ataque y defensa son poco estables.
- La tabla no separa partidos de local y visitante; la ventaja de local es un valor fijo.
- Los coeficientes de los ajustes por puntos y forma son heurísticos y no se calibraron estadísticamente.
- No se validó fuera de muestra, porque la tabla no contiene resultados partido por partido.
- Trabajo futuro: obtener los resultados de cada partido, estimar los parámetros por máxima verosimilitud (modelo de Dixon y Coles), separar el rendimiento local y visitante y evaluar con la puntuación de Brier.

## 9. Aviso y autoría

Proyecto de autoría propia con fines académicos. Las probabilidades provienen de un modelo simple y **no son una recomendación para apostar**. Los datos pertenecen a FBref y se usan con fines educativos.
