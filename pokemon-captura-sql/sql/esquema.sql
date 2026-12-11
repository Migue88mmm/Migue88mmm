-- Esquema de la base de datos Pokemon_Captura.db (SQLite 3)
-- Reconstruido a partir del informe del proyecto (sección 4). Ejecutar con:
--   sqlite3 data/Pokemon_Captura.db < sql/esquema.sql
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS Generaciones (
    id_generacion INTEGER PRIMARY KEY,
    nombre        TEXT NOT NULL UNIQUE,
    juegos        TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS Tipos (
    id_tipo INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre  TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS Pokemon (
    id_pokemon    INTEGER PRIMARY KEY,
    nombre        TEXT NOT NULL UNIQUE,
    tasa_captura  INTEGER NOT NULL CHECK (tasa_captura BETWEEN 1 AND 255),
    id_generacion INTEGER NOT NULL,
    FOREIGN KEY (id_generacion) REFERENCES Generaciones(id_generacion)
);

CREATE TABLE IF NOT EXISTS Pokemon_Tipos (
    id_pokemon INTEGER NOT NULL,
    id_tipo    INTEGER NOT NULL,
    PRIMARY KEY (id_pokemon, id_tipo),
    FOREIGN KEY (id_pokemon) REFERENCES Pokemon(id_pokemon),
    FOREIGN KEY (id_tipo)    REFERENCES Tipos(id_tipo)
);

CREATE TABLE IF NOT EXISTS Pokeballs (
    id_pokeball         INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre              TEXT NOT NULL UNIQUE,
    multiplicador       REAL NOT NULL CHECK (multiplicador > 0),
    captura_garantizada INTEGER NOT NULL DEFAULT 0 CHECK (captura_garantizada IN (0, 1))
);

CREATE TABLE IF NOT EXISTS Estados (
    id_estado     INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre        TEXT NOT NULL UNIQUE,
    multiplicador REAL NOT NULL CHECK (multiplicador > 0)
);

CREATE TABLE IF NOT EXISTS Parametros_Captura (
    id_parametro    INTEGER PRIMARY KEY AUTOINCREMENT,
    id_generacion   INTEGER NOT NULL UNIQUE,
    descripcion     TEXT NOT NULL,
    version_formula TEXT NOT NULL,
    FOREIGN KEY (id_generacion) REFERENCES Generaciones(id_generacion)
);

CREATE TABLE IF NOT EXISTS Historial_Simulaciones (
    id_simulacion           INTEGER PRIMARY KEY AUTOINCREMENT,
    id_pokemon              INTEGER NOT NULL,
    id_pokeball             INTEGER NOT NULL,
    id_estado               INTEGER NOT NULL,
    hp_maximo               INTEGER NOT NULL CHECK (hp_maximo > 0),
    hp_actual               INTEGER NOT NULL CHECK (hp_actual BETWEEN 1 AND hp_maximo),
    numero_intentos         INTEGER NOT NULL CHECK (numero_intentos > 0),
    capturas_exitosas       INTEGER NOT NULL CHECK (capturas_exitosas BETWEEN 0 AND numero_intentos),
    capturas_fallidas       INTEGER NOT NULL CHECK (capturas_fallidas >= 0),
    probabilidad_teorica    REAL NOT NULL CHECK (probabilidad_teorica BETWEEN 0 AND 1),
    frecuencia_experimental REAL NOT NULL CHECK (frecuencia_experimental BETWEEN 0 AND 1),
    fecha_simulacion        TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (capturas_exitosas + capturas_fallidas = numero_intentos),
    FOREIGN KEY (id_pokemon)  REFERENCES Pokemon(id_pokemon),
    FOREIGN KEY (id_pokeball) REFERENCES Pokeballs(id_pokeball),
    FOREIGN KEY (id_estado)   REFERENCES Estados(id_estado)
);

-- Índices (sección 11.1 del informe)
CREATE INDEX IF NOT EXISTS idx_pokemon_tasa          ON Pokemon(tasa_captura);
CREATE INDEX IF NOT EXISTS idx_pokemon_tipos_tipo    ON Pokemon_Tipos(id_tipo);
CREATE INDEX IF NOT EXISTS idx_historial_pokemon     ON Historial_Simulaciones(id_pokemon);
CREATE INDEX IF NOT EXISTS idx_historial_pokeball    ON Historial_Simulaciones(id_pokeball);
CREATE INDEX IF NOT EXISTS idx_historial_fecha       ON Historial_Simulaciones(fecha_simulacion);

-- Vistas (sección 11.2 del informe)
CREATE VIEW IF NOT EXISTS Vista_Pokemon_Tipos AS
SELECT p.id_pokemon, p.nombre AS pokemon, p.tasa_captura,
       GROUP_CONCAT(t.nombre, ', ') AS tipos
FROM Pokemon p
LEFT JOIN Pokemon_Tipos pt ON p.id_pokemon = pt.id_pokemon
LEFT JOIN Tipos t ON pt.id_tipo = t.id_tipo
GROUP BY p.id_pokemon, p.nombre, p.tasa_captura;

CREATE VIEW IF NOT EXISTS Vista_Resumen_Simulaciones AS
SELECT p.nombre AS pokemon, pb.nombre AS pokeball, e.nombre AS estado,
       COUNT(h.id_simulacion) AS total_simulaciones,
       SUM(h.numero_intentos) AS total_intentos,
       SUM(h.capturas_exitosas) AS capturas_exitosas,
       SUM(h.capturas_fallidas) AS capturas_fallidas,
       AVG(h.probabilidad_teorica) AS probabilidad_teorica_promedio,
       AVG(h.frecuencia_experimental) AS frecuencia_experimental_promedio
FROM Historial_Simulaciones h
INNER JOIN Pokemon p ON h.id_pokemon = p.id_pokemon
INNER JOIN Pokeballs pb ON h.id_pokeball = pb.id_pokeball
INNER JOIN Estados e ON h.id_estado = e.id_estado
GROUP BY p.nombre, pb.nombre, e.nombre;
