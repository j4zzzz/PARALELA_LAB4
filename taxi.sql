-- Crear base de datos
CREATE DATABASE IF NOT EXISTS taxi_db;
USE taxi_db;

-- Tabla externa apuntando directo a los Parquet en HDFS
CREATE EXTERNAL TABLE IF NOT EXISTS taxi_trips_raw (
    VendorID              INT,
    tpep_pickup_datetime  TIMESTAMP,
    tpep_dropoff_datetime TIMESTAMP,
    passenger_count       DOUBLE,
    trip_distance         DOUBLE,
    RatecodeID            DOUBLE,
    store_and_fwd_flag    STRING,
    PULocationID          INT,
    DOLocationID          INT,
    payment_type          DOUBLE,
    fare_amount           DOUBLE,
    extra                 DOUBLE,
    mta_tax               DOUBLE,
    tip_amount            DOUBLE,
    tolls_amount          DOUBLE,
    improvement_surcharge DOUBLE,
    total_amount          DOUBLE,
    congestion_surcharge  DOUBLE,
    airport_fee           DOUBLE
)
STORED AS PARQUET
LOCATION '/user/hadoop/taxi/raw/';

-- Tabla particionada en formato ORC (más eficiente que Parquet para Hive)
CREATE TABLE IF NOT EXISTS taxi_trips_partitioned (
    VendorID              INT,
    tpep_pickup_datetime  TIMESTAMP,
    tpep_dropoff_datetime TIMESTAMP,
    passenger_count       DOUBLE,
    trip_distance         DOUBLE,
    RatecodeID            DOUBLE,
    store_and_fwd_flag    STRING,
    PULocationID          INT,
    DOLocationID          INT,
    payment_type          DOUBLE,
    fare_amount           DOUBLE,
    extra                 DOUBLE,
    mta_tax               DOUBLE,
    tip_amount            DOUBLE,
    tolls_amount          DOUBLE,
    improvement_surcharge DOUBLE,
    total_amount          DOUBLE,
    congestion_surcharge  DOUBLE,
    airport_fee           DOUBLE
)
PARTITIONED BY (trip_year INT, trip_month INT)
STORED AS ORC;
