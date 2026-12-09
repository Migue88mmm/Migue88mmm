# Miguel Ángel Chávez Arreola

**Estudiante de Actuaría y Ciencia de Datos** · Universidad Michoacana de San Nicolás de Hidalgo (UMSNH), Morelia, México

Modelación probabilística, simulación y bases de datos aplicadas a problemas de riesgo e incertidumbre.

---

## Sobre mí

Estudio la Licenciatura en Actuaría y Ciencia de Datos. Me interesa convertir problemas de incertidumbre (eventos aleatorios, frecuencias, riesgos) en modelos que se puedan calcular, simular y verificar. En cada proyecto de este perfil sigo el mismo ciclo: **datos validados, modelo con fundamento teórico, simulación y comprobación de los resultados**, todo documentado para que cualquier persona pueda reproducirlo.

## Enfoque profesional

- **Modelación de eventos aleatorios:** distribuciones de probabilidad (binomial, Poisson), esperanza, varianza e intervalos de confianza.
- **Simulación Monte Carlo:** validación de modelos teóricos, convergencia y error de estimación.
- **Bases de datos relacionales:** diseño normalizado, SQL analítico, integridad y optimización.
- **Calidad y reproducibilidad:** validación de datos, semillas fijas, rutas relativas y documentación técnica y teórica por proyecto.

## Objetivos de carrera

- Desarrollarme como actuario y analista de datos en seguros, finanzas o consultoría de riesgos.
- Profundizar en modelos de frecuencia y severidad, reservas y tarifación.
- Construir un portafolio de proyectos aplicados, documentados y reproducibles.

## Herramientas técnicas

| Área | Herramientas |
|---|---|
| Lenguajes | ![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white) ![SQL](https://img.shields.io/badge/SQL-4479A1?logo=sqlite&logoColor=white) |
| Análisis de datos | ![NumPy](https://img.shields.io/badge/NumPy-013243?logo=numpy&logoColor=white) ![pandas](https://img.shields.io/badge/pandas-150458?logo=pandas&logoColor=white) ![Matplotlib](https://img.shields.io/badge/Matplotlib-11557c) |
| Bases de datos | ![SQLite](https://img.shields.io/badge/SQLite-003B57?logo=sqlite&logoColor=white) |
| Entorno | ![Jupyter](https://img.shields.io/badge/Jupyter-F37626?logo=jupyter&logoColor=white) ![Google Colab](https://img.shields.io/badge/Google%20Colab-F9AB00?logo=googlecolab&logoColor=white) ![Git](https://img.shields.io/badge/Git-F05032?logo=git&logoColor=white) ![GitHub](https://img.shields.io/badge/GitHub-181717?logo=github&logoColor=white) |
| Estadística | Probabilidad, simulación Monte Carlo, inferencia básica |

## Proyectos destacados

| # | Proyecto | Qué demuestra | Herramientas |
|---|---|---|---|
| 1 | [**Modelo de probabilidad de captura y simulación con SQL**](https://github.com/<tu-usuario>/pokemon-captura-sql) | Diseño de una base relacional en 3FN con 8 tablas, 15 consultas SQL, transacciones, índices y vistas; cálculo exacto de una probabilidad y simulación binomial contrastada con intervalos del 95 %. | Python, SQLite, pandas, NumPy, Matplotlib |
| 2 | [**Predicción de partidos de la Liga MX con Poisson y Monte Carlo**](https://github.com/<tu-usuario>/prediccion-liga-mx) | Modelo de goles esperados (ataque y defensa), matriz de marcadores con Poisson, simulación Monte Carlo, estudio de convergencia y cobertura (94.7 % a 95.2 % frente al 95 % teórico) y probabilidades de los 306 cruces de la liga. | Python, NumPy, pandas, Matplotlib |
| 3 | **Proyecto actuarial de seguros** _(en desarrollo)_ | Aplicación directa de cálculo actuarial: modelos de frecuencia y severidad, mortalidad o reservas. | Python |

### Resumen de cada proyecto

**1. Modelo de probabilidad de captura y simulación con SQL**
Almacena en SQLite los datos de los 151 Pokémon de Kanto, calcula con aritmética exacta la probabilidad de capturar a cada uno según la mecánica de la tercera generación y registra miles de intentos simulados con una distribución binomial. Las consultas SQL comparan la probabilidad teórica con la frecuencia experimental.

**2. Predicción de partidos de la Liga MX**
Parte de la tabla general del torneo (FBref) para estimar los goles esperados de cada equipo, construye la distribución de marcadores con Poisson y calcula las probabilidades de victoria, empate y derrota. Valida los datos capturados, mide el error de la simulación y evalúa la consistencia del modelo. Incluye el aviso de que no es una herramienta para apostar.

## Cómo revisar los proyectos

Cada repositorio es independiente y contiene lo mismo:

1. `README.md` con el resumen ejecutivo, los requisitos y los pasos para ejecutarlo.
2. `docs/documento_teorico.md` con el **porqué**, el **para qué** y el **cómo** (marco teórico y metodología).
3. Un cuaderno de Jupyter con el producto principal y sus resultados ya visibles.
4. Una carpeta `data/` con los datos o su procedencia.

Todas las rutas son relativas, así que basta con clonar el repositorio, instalar las dependencias (`pip install -r requirements.txt`) y ejecutar el cuaderno.

## Contacto

- Correo: _agregar_
- LinkedIn: _agregar_
- Ubicación: Morelia, Michoacán, México
