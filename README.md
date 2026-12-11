# Modelo de probabilidad de captura y simulación con SQL

Base de datos relacional (SQLite) y simulador estocástico que calcula la **probabilidad teórica de un evento** (capturar un Pokémon con la mecánica de la 3.ª generación), simula miles de intentos con una **distribución binomial** y compara la **frecuencia experimental** contra la probabilidad teórica.

**Autor:** Miguel Ángel Chávez Arreola · Licenciatura en Actuaría y Ciencia de Datos, UMSNH (EES Morelia)

---

## 1. Resumen ejecutivo

| | |
|---|---|
| **Problema** | Estimar la probabilidad de éxito de un evento aleatorio que depende de varios factores (tasa base, multiplicadores y estado) y verificar el modelo con simulación. |
| **Enfoque** | Diseño de base de datos normalizada (3FN) + cálculo exacto en enteros + simulación binomial B(n, p). |
| **Resultado** | La frecuencia experimental cae dentro del intervalo del 95 % esperado y su dispersión disminuye al aumentar n. |
| **Habilidades demostradas** | Modelado relacional, SQL (JOIN, GROUP BY, HAVING, subconsultas, transacciones, índices, vistas), probabilidad y estadística, Python (pandas, NumPy, Matplotlib), consumo de APIs. |

Documento teórico completo: [`docs/documento_teorico.md`](docs/documento_teorico.md)
Informe original del curso de Administración de Bases de Datos: [`docs/Informe_Proyecto_Final_Pokemon_BD.docx`](docs/Informe_Proyecto_Final_Pokemon_BD.docx)

## 2. Estructura del repositorio

```
pokemon-captura-sql/
├── README.md
├── docs/
│   ├── documento_teorico.md                 # Porqué, para qué y cómo (marco teórico y metodología)
│   └── Informe_Proyecto_Final_Pokemon_BD.docx
├── notebooks/
│   └── Proyecto_Final_Pokemon_BD.ipynb      # Producto principal (cuaderno de Google Colab)
├── sql/
│   ├── esquema.sql                          # Tablas, restricciones, índices y vista
│   └── consultas.sql                        # 15 consultas DML
└── data/
    ├── Pokemon_Captura.db                   # Base de datos generada por el cuaderno
    ├── pokemon.csv                          # Catálogo de los 151 Pokémon (respaldo sin conexión)
    └── historial_simulaciones.csv           # Historial de simulaciones exportado
```

## 3. Requisitos del entorno

- Python 3.10 o superior
- Librerías: `pandas`, `numpy`, `matplotlib`, `requests` (el módulo `sqlite3` ya viene con Python)
- Conexión a internet **solo** para la carga inicial desde PokéAPI (https://pokeapi.co). Si no hay conexión, usa la base ya incluida en `data/Pokemon_Captura.db` o el respaldo `data/pokemon.csv`.

```bash
pip install pandas numpy matplotlib requests
```

## 4. Cómo ejecutarlo (paso a paso)

### Opción A: Google Colab (la usada en el proyecto)
1. Abre `notebooks/Proyecto_Final_Pokemon_BD.ipynb` en [Google Colab](https://colab.research.google.com/) (Archivo → Abrir cuaderno → GitHub).
2. Ejecuta **Entorno → Ejecutar todo**.
3. El cuaderno crea `Pokemon_Captura.db`, carga catálogos y Pokémon, ejecuta las simulaciones, las 15 consultas, las transacciones y las gráficas.

### Opción B: local
1. Clona el repositorio y entra a la carpeta:
   ```bash
   git clone https://github.com/<tu-usuario>/pokemon-captura-sql.git
   cd pokemon-captura-sql
   ```
2. (Opcional) Crea un entorno virtual e instala dependencias:
   ```bash
   python -m venv .venv && source .venv/bin/activate   # en Windows: .venv\Scripts\activate
   pip install pandas numpy matplotlib requests jupyter
   ```
3. Abre el cuaderno:
   ```bash
   jupyter notebook notebooks/Proyecto_Final_Pokemon_BD.ipynb
   ```
4. Ejecuta todas las celdas en orden. Las rutas son relativas (`../data/Pokemon_Captura.db`).

### Solo SQL (sin Python)
```bash
sqlite3 data/Pokemon_Captura.db < sql/consultas.sql
```
Para recrear la estructura desde cero: `sqlite3 data/nueva.db < sql/esquema.sql`.

## 5. Contenido técnico

- **8 tablas** normalizadas hasta 3FN: Generaciones, Tipos, Pokemon, Pokemon_Tipos, Pokeballs, Estados, Parametros_Captura, Historial_Simulaciones.
- **Integridad:** claves primarias y foráneas (`PRAGMA foreign_keys = ON`), `UNIQUE`, `NOT NULL`, `DEFAULT` y `CHECK`.
- **15 consultas** con filtros, agregaciones, JOIN, HAVING y subconsultas.
- **Transacciones** con `COMMIT`, `ROLLBACK`, `SAVEPOINT` y manejo de errores (`try/except`).
- **Optimización:** 5 índices (verificados con `EXPLAIN QUERY PLAN`) y 2 vistas.
- **Cálculo exacto** de la probabilidad con enteros y `Fraction` para evitar errores de redondeo.

## 6. Resultados principales

| Escenario | Probabilidad teórica | Capturas esperadas (n) | Rango 95 % |
|---|---|---|---|
| Snorlax, Pokeball, Normal | 8.09 % | 64.7 (800) | 6.2 % – 10.0 % |
| Snorlax, Superball, Paralizado | 19.75 % | 158.0 (800) | 16.9 % – 22.6 % |
| Abra, Pokeball, Normal | 40.96 % | 245.7 (600) | 36.9 % – 45.0 % |
| Caterpie, Pokeball, Normal | 78.46 % | 235.4 (300) | 73.7 % – 83.2 % |
| Mewtwo, Ultraball, Dormido | 4.37 % | 21.8 (500) | 2.5 % – 6.2 % |

La simulación usa una semilla fija (`SEMILLA = 2026` en el cuaderno), por lo que los resultados se repiten en cada ejecución. Con `SEMILLA = None` cambian en cada corrida, y en ~95 % de ellas la frecuencia experimental cae dentro del rango indicado.

## 7. Notas de reproducibilidad

- Todas las rutas son **relativas**; no hay rutas absolutas locales.
- La base `Pokemon_Captura.db` pesa muy por debajo del límite de 100 MB de GitHub.
- El cuaderno usa `SEMILLA` (reproducibilidad) y `REINICIAR_BD` (recrea la base en cada ejecución); ambos se configuran en la sección 3.
- Los datos provienen de PokéAPI; la carga es idempotente (`INSERT OR IGNORE` / `ON CONFLICT DO UPDATE`), así que puede ejecutarse varias veces sin duplicar registros.

## 8. Limitaciones y trabajo futuro

- Solo se modela la 3.ª generación; la tabla `Parametros_Captura` permite agregar otras fórmulas.
- La Safari Ball no está soportada (requiere reglas especiales de la Zona Safari).
- SQLite no ofrece particionamiento ni gestión de usuarios; para mayor escala se podría migrar a PostgreSQL.
- Posible extensión: intervalos de confianza exactos (Clopper-Pearson), pruebas de bondad de ajuste (χ²) y simulación Monte Carlo de capturas sucesivas hasta el primer éxito (distribución geométrica).

## 9. Licencia y autoría

Proyecto de autoría propia desarrollado para el curso de Administración de Bases de Datos. Los datos de Pokémon pertenecen a sus respectivos titulares y se obtienen de la API pública PokéAPI con fines educativos.
