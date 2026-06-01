CREATE DATABASE IF NOT EXISTS db_wikipedia;
USE db_wikipedia;

-- Tabla externa que apunta a los datos crudos en HDFS
CREATE EXTERNAL TABLE wikipedia_raw (
    linea STRING
)
STORED AS TEXTFILE
LOCATION 'hdfs:///dataset/wikipedia/input/';

-- Tabla intermedia para la fase Map (una palabra por fila)
CREATE TABLE wikipedia_palabras (
    palabra STRING
);

-- Tabla de resultados para la fase Reduce (palabra y su conteo)
CREATE TABLE wikipedia_wordcount (
    palabra STRING,
    frecuencia BIGINT
);

-- proceso de mapeo con insersiones y limpieza de las palabras
INSERT OVERWRITE TABLE wikipedia_palabras
SELECT explode(split(lower(linea), '[^a-zA-ZáéíóúÁÉÍÓÚñÑ0-9]+')) AS palabra
FROM wikipedia_raw;

INSERT OVERWRITE TABLE wikipedia_wordcount
SELECT palabra, COUNT(1) AS frecuencia
FROM wikipedia_palabras
WHERE palabra != '' AND length(palabra) > 1
GROUP BY palabra;


SELECT * FROM wikipedia_wordcount 

SELECT * FROM wikipedia_wordcount
ORDER BY frecuencia DESC
LIMIT 20;

SELECT palabra, frecuencia
FROM wikipedia_wordcount
WHERE length(palabra) >= 15
ORDER BY frecuencia DESC
LIMIT 15;
SELECT palabra, frecuencia
FROM wikipedia_wordcount
WHERE palabra IN ('linux', 'fedora', 'windows', 'aws', 'spark', 'python', 'cpp')
ORDER BY frecuencia DESC;
SELECT palabra, frecuencia
FROM wikipedia_wordcount
WHERE palabra IN ('perú', 'lima', 'arequipa', 'cusco', 'puno')
ORDER BY frecuencia DESC;

WHERE palabra IN ('datos', 'software', 'hadoop', 'computación', 'redes');


USE db_wikipedia;
-- Exportar los resultados a S3 separados por tabuladores (como el output de Python)
INSERT OVERWRITE DIRECTORY 's3://lab04-hadoop/resultados/hive_wordcount/'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
SELECT * FROM wikipedia_wordcount
ORDER BY frecuencia DESC;
