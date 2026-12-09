CREATE DATABASE IF NOT EXISTS empresa_transporte;
USE empresa_transporte;

-- 1. MARCAS
CREATE TABLE marcas (
    pk_marca INT AUTO_INCREMENT PRIMARY KEY,
    marca VARCHAR(100) NOT NULL
);


-- 2. CATEGORIAS DE CONDUCTORES
CREATE TABLE categoria_conductores (
    pk_categoria INT AUTO_INCREMENT PRIMARY KEY,
    descripcion VARCHAR(100) NOT NULL
);


-- 3. DEPARTAMENTOS
CREATE TABLE departamentos (
    pk_departamento INT AUTO_INCREMENT PRIMARY KEY,
    departamento VARCHAR(50) NOT NULL
);


-- 4. EMPLEADOS
CREATE TABLE empleados (
    pk_dni VARCHAR(20) PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    apellido1 VARCHAR(50) NOT NULL,
    apellido2 VARCHAR(50),
    telefono VARCHAR(20)
);


-- 5. CONDUCTORES
CREATE TABLE conductores (
    fk_dni VARCHAR(20) PRIMARY KEY,
    carnet VARCHAR(50) NOT NULL,
    fk_categoria INT NOT NULL,

    FOREIGN KEY (fk_dni)
        REFERENCES empleados(pk_dni)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    FOREIGN KEY (fk_categoria)
        REFERENCES categoria_conductores(pk_categoria)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);


-- 6. ADMINISTRATIVOS
CREATE TABLE administrativos (
    fk_dni VARCHAR(20) PRIMARY KEY,
    fk_departamento INT NOT NULL,

    FOREIGN KEY (fk_dni)
        REFERENCES empleados(pk_dni)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    FOREIGN KEY (fk_departamento)
        REFERENCES departamentos(pk_departamento)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);


-- 7. MODELOS
CREATE TABLE modelos (
    pk_modelo INT AUTO_INCREMENT PRIMARY KEY,
    fk_marca INT NOT NULL,
    modelo VARCHAR(50) NOT NULL,

    FOREIGN KEY (fk_marca)
        REFERENCES marcas(pk_marca)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);


-- 8. VEHICULOS
CREATE TABLE vehiculos (
    pk_matricula VARCHAR(20) PRIMARY KEY,
    fk_modelo INT NOT NULL,
    anyo INT NOT NULL,

    FOREIGN KEY (fk_modelo)
        REFERENCES modelos(pk_modelo)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);


-- 9. CAMIONES
CREATE TABLE camiones (
    fk_matricula VARCHAR(20) PRIMARY KEY,
    tonelaje_maximo DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (fk_matricula)
        REFERENCES vehiculos(pk_matricula)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


-- 10. FURGONETAS
CREATE TABLE furgonetas (
    fk_matricula VARCHAR(20) PRIMARY KEY,
    capacidad_maxima_m3 DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (fk_matricula)
        REFERENCES vehiculos(pk_matricula)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


-- 11. VIAJES
CREATE TABLE viajes (
    pk_viaje INT AUTO_INCREMENT PRIMARY KEY,
    fecha_salida DATE NOT NULL,
    origen VARCHAR(100) NOT NULL,
    destino VARCHAR(100) NOT NULL,
    fk_conductor VARCHAR(20) NOT NULL,
    fk_vehiculo VARCHAR(20) NOT NULL,

    FOREIGN KEY (fk_conductor)
        REFERENCES conductores(fk_dni)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    FOREIGN KEY (fk_vehiculo)
        REFERENCES vehiculos(pk_matricula)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);


-- 12. TRAMOS DE VIAJE
CREATE TABLE tramos_viaje (
    fk_viaje INT NOT NULL,
    numero_tramo INT NOT NULL,
    distancia_km DECIMAL(10,2) NOT NULL,
    fecha_inicio DATETIME,
    fecha_fin DATETIME,

    PRIMARY KEY (fk_viaje, numero_tramo),

    FOREIGN KEY (fk_viaje)
        REFERENCES viajes(pk_viaje)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


-- 13. RELACION ADMINISTRATIVOS - VIAJES
CREATE TABLE administrativo_viajes (
    fk_viaje INT NOT NULL,
    fk_dni VARCHAR(20) NOT NULL,

    PRIMARY KEY (fk_viaje, fk_dni),

    FOREIGN KEY (fk_viaje)
        REFERENCES viajes(pk_viaje)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    FOREIGN KEY (fk_dni)
        REFERENCES administrativos(fk_dni)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


-- COMPROBACION DE TABLAS
SHOW TABLES;


-- COMPROBACION DE RELACIONES

USE empresa_transporte;

SELECT
    TABLE_NAME AS tabla,
    COLUMN_NAME AS columna,
    REFERENCED_TABLE_NAME AS tabla_referenciada,
    REFERENCED_COLUMN_NAME AS columna_referenciada
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'empresa_transporte'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;