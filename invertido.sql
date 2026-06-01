CREATE DATABASE IF NOT EXISTS db_indice_invertido;
USE db_indice_invertido;

-- Habilitar lectura recursiva (muy útil si la data se dividió en carpetas)
SET mapred.input.dir.recursive=true;
SET hive.mapred.supports.subdirectories=true;

-- 1. Tabla cruda apuntando a nuestros documentos fragmentados
CREATE EXTERNAL TABLE IF NOT EXISTS docs_individuales (
    line STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\n'
LOCATION 'hdfs:///dataset/indice_invertido/input/';

-- 2. Parámetros de optimización para la fase Map (Explode)
SET hive.exec.reducers.max=10;
SET hive.tez.container.size=2048;

-- Tabla intermedia optimizada con ORC
CREATE TABLE IF NOT EXISTS tokens_con_documento (
    palabra STRING,
    archivo_origen STRING
)
STORED AS ORC;

-- Poblar tabla intermedia (Regex optimizado)
INSERT INTO TABLE tokens_con_documento
SELECT 
    t.palabra,
    regexp_extract(INPUT__FILE__NAME, '.*/([^/]+)$', 1) AS archivo_origen
FROM 
    docs_individuales
LATERAL VIEW EXPLODE(SPLIT(LOWER(REGEXP_REPLACE(line, '[^a-zA-Z0-9\\s]', '')), '\\s+')) t AS palabra
WHERE 
    t.palabra != '';

-- 3. Aumentar memoria para la fase Reduce (Group By y Collect Set)
SET hive.tez.container.size=4096;
SET hive.exec.reducers.max=10;

-- Crear la tabla del índice invertido SIN el Order By global
CREATE TABLE IF NOT EXISTS indice_invertido
STORED AS ORC
AS
SELECT 
    palabra, 
    collect_set(archivo_origen) AS lista_documentos,
    size(collect_set(archivo_origen)) AS total_documentos
FROM 
    tokens_con_documento
GROUP BY 
    palabra;

-- 4. Consultas de prueba rápidas
SELECT * FROM indice_invertido LIMIT 10;

SELECT palabra, total_documentos 
FROM indice_invertido 
WHERE array_contains(lista_documentos, 'doc_aa') 
LIMIT 20;

SELECT palabra, total_documentos, lista_documentos
FROM indice_invertido 
WHERE palabra = 'hadoop';

-- 5. Exportar los datos directamente al bucket S3 correcto
INSERT OVERWRITE DIRECTORY 's3://lab04-hadoop/resultados/indice_invertido/'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
SELECT * FROM indice_invertido;
