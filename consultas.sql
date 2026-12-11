-- 15 consultas del proyecto (sección 9 del informe)

-- 1. Mostrar todos los Pokémon
SELECT * FROM Pokemon ORDER BY id_pokemon;

-- 2. Diez Pokémon con mayor tasa de captura
SELECT nombre, tasa_captura FROM Pokemon ORDER BY tasa_captura DESC LIMIT 10;

-- 3. Pokémon difíciles de capturar (tasa <= 45)
SELECT nombre, tasa_captura FROM Pokemon WHERE tasa_captura <= 45 ORDER BY tasa_captura ASC;

-- 4. Buscar Pokémon por nombre
SELECT id_pokemon, nombre, tasa_captura FROM Pokemon WHERE nombre LIKE '%saur%';

-- 5. Poké Balls disponibles
SELECT nombre, multiplicador, captura_garantizada FROM Pokeballs ORDER BY multiplicador DESC;

-- 6. Pokémon junto con sus tipos
SELECT p.nombre AS pokemon, GROUP_CONCAT(t.nombre, ', ') AS tipos
FROM Pokemon p
INNER JOIN Pokemon_Tipos pt ON p.id_pokemon = pt.id_pokemon
INNER JOIN Tipos t ON pt.id_tipo = t.id_tipo
GROUP BY p.id_pokemon, p.nombre
ORDER BY p.id_pokemon;

-- 7. Pokémon que tienen dos tipos
SELECT p.nombre AS pokemon, COUNT(pt.id_tipo) AS cantidad_tipos
FROM Pokemon p
INNER JOIN Pokemon_Tipos pt ON p.id_pokemon = pt.id_pokemon
GROUP BY p.id_pokemon, p.nombre
HAVING COUNT(pt.id_tipo) = 2
ORDER BY p.nombre;

-- 8. Cantidad de Pokémon por tipo
SELECT t.nombre AS tipo, COUNT(DISTINCT pt.id_pokemon) AS total_pokemon
FROM Tipos t
LEFT JOIN Pokemon_Tipos pt ON t.id_tipo = pt.id_tipo
GROUP BY t.id_tipo, t.nombre
ORDER BY total_pokemon DESC;

-- 9. Tasa de captura promedio por tipo
SELECT t.nombre AS tipo,
       ROUND(AVG(p.tasa_captura), 2) AS promedio_captura,
       COUNT(DISTINCT p.id_pokemon) AS total_pokemon
FROM Tipos t
INNER JOIN Pokemon_Tipos pt ON t.id_tipo = pt.id_tipo
INNER JOIN Pokemon p ON pt.id_pokemon = p.id_pokemon
GROUP BY t.id_tipo, t.nombre
ORDER BY promedio_captura DESC;

-- 10. Veces que se utilizó cada Poké Ball
SELECT b.nombre AS pokeball, COUNT(h.id_simulacion) AS veces_utilizada
FROM Pokeballs b
LEFT JOIN Historial_Simulaciones h ON b.id_pokeball = h.id_pokeball
GROUP BY b.id_pokeball, b.nombre
ORDER BY veces_utilizada DESC;

-- 11. Estadísticas generales de las simulaciones
SELECT COUNT(*) AS total_simulaciones,
       SUM(numero_intentos) AS total_intentos,
       SUM(capturas_exitosas) AS total_exitosas,
       SUM(capturas_fallidas) AS total_fallidas,
       ROUND(AVG(probabilidad_teorica) * 100, 2) AS promedio_probabilidad_teorica,
       ROUND(SUM(capturas_exitosas) * 100.0 / NULLIF(SUM(numero_intentos), 0), 2) AS frecuencia_global
FROM Historial_Simulaciones;

-- 12. Resultados de las simulaciones por Pokémon
SELECT p.nombre AS pokemon,
       SUM(h.numero_intentos) AS intentos,
       SUM(h.capturas_exitosas) AS capturas,
       SUM(h.capturas_fallidas) AS fallidas,
       ROUND(SUM(h.capturas_exitosas) * 100.0 / NULLIF(SUM(h.numero_intentos), 0), 2) AS porcentaje_exito
FROM Pokemon p
INNER JOIN Historial_Simulaciones h ON p.id_pokemon = h.id_pokemon
GROUP BY p.id_pokemon, p.nombre
ORDER BY porcentaje_exito DESC;

-- 13. Comparación de Poké Balls por frecuencia de éxito
SELECT b.nombre AS pokeball,
       SUM(h.numero_intentos) AS intentos,
       SUM(h.capturas_exitosas) AS capturas,
       ROUND(SUM(h.capturas_exitosas) * 100.0 / NULLIF(SUM(h.numero_intentos), 0), 2) AS porcentaje_exito
FROM Pokeballs b
INNER JOIN Historial_Simulaciones h ON b.id_pokeball = h.id_pokeball
GROUP BY b.id_pokeball, b.nombre
ORDER BY porcentaje_exito DESC;

-- 14. Simulaciones por debajo de su probabilidad teórica
SELECT h.id_simulacion, p.nombre AS pokemon, b.nombre AS pokeball,
       ROUND(h.probabilidad_teorica * 100, 2) AS probabilidad_teorica,
       ROUND(h.frecuencia_experimental * 100, 2) AS frecuencia_experimental
FROM Historial_Simulaciones h
INNER JOIN Pokemon p ON h.id_pokemon = p.id_pokemon
INNER JOIN Pokeballs b ON h.id_pokeball = b.id_pokeball
WHERE h.frecuencia_experimental < h.probabilidad_teorica
ORDER BY h.id_simulacion;

-- 15. Pokémon con tasa de captura superior al promedio
SELECT nombre, tasa_captura
FROM Pokemon
WHERE tasa_captura > (SELECT AVG(tasa_captura) FROM Pokemon)
ORDER BY tasa_captura DESC;
