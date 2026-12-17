--Creacion de tablas
DROP DATABASE IF EXISTS tienda_informatica; 
CREATE DATABASE tienda_informatica CHARACTER SET utf8mb4 COLLATE 
utf8mb4_unicode_ci; 
USE tienda_informatica; 
 
CREATE TABLE fabricantes ( 
    id INT PRIMARY KEY, 
    nombre VARCHAR(100) NOT NULL UNIQUE, 
    pais VARCHAR(100) NOT NULL 
); 
 
CREATE TABLE articulos ( 
    id INT PRIMARY KEY, 
    nombre VARCHAR(150) NOT NULL, 
    precio DECIMAL(10, 2) NOT NULL, 
    fabricante_id INT NOT NULL, 
    CONSTRAINT fk_articulos_fabricantes  
        FOREIGN KEY (fabricante_id) REFERENCES fabricantes(id) 
        ON DELETE CASCADE ON UPDATE CASCADE 
); 
 
CREATE TABLE tecnicos ( 
    id INT PRIMARY KEY, 
    nombre VARCHAR(100) NOT NULL, 
    especialidad VARCHAR(100) NOT NULL, 
    salario DECIMAL(10, 2) NOT NULL 
); 
 
CREATE TABLE reparaciones ( 
    id INT PRIMARY KEY, 
    descripcion_averia VARCHAR(255) NOT NULL, 
    coste_reparacion DECIMAL(10, 2) NOT NULL, 
    tecnico_id INT NOT NULL, 
    CONSTRAINT fk_reparaciones_tecnicos  
        FOREIGN KEY (tecnico_id) REFERENCES tecnicos(id) 
        ON DELETE CASCADE ON UPDATE CASCADE 
);

--Insertar datos
INSERT INTO fabricantes (id, nombre, pais) VALUES 
(1, 'Kingston', 'Estados Unidos'), 
(2, 'Asus', 'Taiwán'), 
(3, 'Samsung', 'Corea del Sur'), 
(4, 'Logitech', 'Suiza'), 
(5, 'Intel', 'Estados Unidos'); 
 
INSERT INTO articulos (id, nombre, precio, fabricante_id) VALUES 
(1, 'Memoria RAM 16GB DDR4', 45.50, 1), 
(2, 'SSD NVMe 1TB', 79.99, 1), 
(3, 'Placa Base ROG Strix', 185.00, 2), 
(4, 'Monitor 27" IPS 144Hz', 249.00, 2), 
(5, 'Monitor 32" Curved', 320.00, 3), 
(6, 'Ratón Óptico Inalámbrico', 29.99, 4), 
(7, 'Teclado Mecánico RGB', 89.90, 4), 
(8, 'Procesador Core i7', 310.00, 5); 
 
INSERT INTO tecnicos (id, nombre, especialidad, salario) VALUES 
(1, 'Carlos Pérez', 'Hardware', 1800.00), 
(2, 'Ana Gómez', 'Redes y Servidores', 2100.00), 
(3, 'Luis Martínez', 'Portátiles', 1650.00), 
(4, 'Marta Ruiz', 'Movilidad y Tablets', 1750.00); 
 
INSERT INTO reparaciones (id, descripcion_averia, 
coste_reparacion, tecnico_id) VALUES 
(1, 'Sustitución de pantalla rota', 120.50, 3), 
(2, 'Cambio de fuente de alimentación', 65.00, 1), 
(3, 'Recuperación de datos en disco dañado', 150.00, 2), 
(4, 'Limpieza interna y cambio de pasta térmica', 45.00, 1), 
(5, 'Sustitución de conector de carga', 50.00, 3), 
(6, 'Ampliación de RAM y formateo', 80.00, 4);


-- Hugo Lucena Mariscal 
-- Batería de consultas 1 (Sin JOIN)
-- CONSULTA 1
-- Muestra el nombre y el precio de aquellos artículos que sean, exactamente, el
-- artículo más caro de su respectivo fabricante.
SELECT a.nombre, a.precio
FROM articulos a
JOIN fabricantes f ON a.fabricante_id = f.id
WHERE a.precio = (SELECT MAX(precio) FROM articulos WHERE fabricante_id = f.id);

-- CONSULTA 2
-- Muestra el nombre de los fabricantes que no tienen ningún artículo con un precio inferior o igual a la media general de precios de toda la tienda.
SELECT nombre 
FROM fabricante 
WHERE fabricante_id NOT IN (
    SELECT fabricante_id 
    FROM articulos 
    WHERE precio <= (SELECT AVG(precio) FROM articulos)
);

-- CONSULTA 3
-- Muestra la descripción y el coste de aquellas reparaciones cuyo coste sea estrictamente superior a la media de las reparaciones realizadas por su propio técnico.
SELECT descripcion_averia, coste_reparacion
FROM reparaciones r
WHERE coste_reparacion > (
    SELECT AVG(coste_reparacion)
    FROM reparaciones
    WHERE tecnico_id = r.tecnico_id
);

-- CONSULTA 4
-- Muestra el identificador y la especialidad de los técnicos cuya suma total del coste de las reparaciones que han realizado supere el doble de su propio salario.
SELECT id, especialidad
FROM tecnicos t
WHERE COALESCE((
    SELECT SUM(coste_reparacion)
    FROM reparaciones
    WHERE tecnico_id = t.id
), 0) > 2 * salario;

-- CONSULTA 5
-- Muestra el nombre del fabricante (o fabricantes) que posee el mayor número de artículos registrados en la base de datos.
SELECT nombre
FROM fabricantes f
WHERE (
    SELECT COUNT(*)
    FROM articulos a
    WHERE a.fabricante_id = f.id
) = (
    SELECT MAX(total)
    FROM (
        SELECT COUNT(*) AS total
        FROM articulos
        GROUP BY fabricante_id
    ) AS cantidades
);

-- CONSULTA 6
-- Muestra el nombre de los técnicos que han realizado alguna reparación, pero que nunca han realizado ninguna reparación cuyo coste haya superado los 100.00 euros.


-- CONSULTA 7
-- Muestra el nombre y el salario de los técnicos cuyo salario sea inferior a la media salarial de su propia especialidad. salarial de su especialidad
SELECT nombre, salario
FROM tecnicos t
WHERE salario < (
    SELECT AVG(salario)
    FROM tecnicos
    WHERE especialidad = t.especialidad
);

-- CONSULTA 8
-- Muestra el nombre de los fabricantes cuyo país coincide con el país del fabricante que produce el artículo más caro de toda la tienda.
SELECT nombre
FROM fabricantes
WHERE pais IN (
    SELECT pais
    FROM fabricantes
    WHERE id IN (
        SELECT fabricante_id
        FROM articulos
        WHERE precio = (
            SELECT MAX(precio)
            FROM articulos
        )
    )
);

-- CONSULTA 9
-- Muestra el nombre y el precio del artículo más barato de entre todos los fabricantes que son originarios de 'Estados Unidos'.
SELECT nombre, precio
FROM articulos
WHERE precio = (
    SELECT MIN(precio)
    FROM articulos
    WHERE fabricante_id IN (
        SELECT id
        FROM fabricantes
        WHERE pais = 'Estados Unidos'
    )
)
AND fabricante_id IN (
    SELECT id
    FROM fabricantes
    WHERE pais = 'Estados Unidos'
);

-- CONSULTA 10
-- Muestra el identificador del técnico (tecnico_id) que ha acumulado el mayor coste total en reparaciones.
SELECT tecnico_id
FROM reparaciones
GROUP BY tecnico_id
HAVING SUM(coste_reparacion) >= ALL (
    SELECT SUM(coste_reparacion)
    FROM reparaciones
    GROUP BY tecnico_id
);

-- Batería de consultas 2 (Con JOIN)
-- CONSULTA 1
-- Muestra el nombre de cada artículo junto con el nombre de su fabricante, pero únicamente para aquellos artículos cuyo precio sea superior a 100.00 euros.
SELECT a.nombre, f.nombre AS fabricante
FROM articulos a
INNER JOIN fabricantes f ON a.fabricante_id = f.id
WHERE a.precio > 100.00;

-- CONSULTA 2
-- Muestra el nombre de todos los fabricantes de la base de datos y, al lado, el nombre de sus artículos. Asegúrate de que aparezcan los fabricantes que no tienen ningún artículo registrado.
SELECT f.nombre AS fabricante, a.nombre AS articulo
FROM fabricantes f
LEFT JOIN articulos a ON f.id = a.fabricante_id;

-- CONSULTA 3
-- Muestra el nombre del fabricante y la media de los precios de sus artículos, pero solo para aquellos fabricantes cuya media de precios supere los 150.00 euros.
SELECT f.nombre AS fabricante,
       AVG(a.precio) AS avgprecio
FROM fabricantes f
INNER JOIN articulos a ON f.id = a.fabricante_id
GROUP BY f.id, f.nombre
HAVING AVG(a.precio) > 150.00;

-- CONSULTA 4
-- Muestra la descripción de la avería, el coste de la reparación y el nombre del técnico que la ha llevado a cabo, ordenado por el coste de mayor a menor.
SELECT r.descripcion_averia,
       r.coste_reparacion,
       t.nombre AS tecnico
FROM reparaciones r
INNER JOIN tecnicos t ON r.tecnico_id = t.id
ORDER BY r.coste_reparacion DESC;

-- CONSULTA 5
-- Muestra el nombre de aquellos técnicos que no han realizado ninguna reparación, utilizando obligatoriamente un cruce externo de tablas.
SELECT t.nombre
FROM tecnicos t
LEFT JOIN reparaciones r ON t.id = r.tecnico_id
WHERE r.id IS NULL;

-- CONSULTA 6
-- Muestra el nombre del técnico y la suma total del dinero recaudado con sus reparaciones, filtrando únicamente aquellos técnicos cuya recaudación total supere los 100.00 euros.
SELECT t.nombre AS tecnico,
       SUM(r.coste_reparacion) AS total_rep
FROM tecnicos t
INNER JOIN reparaciones r ON t.id = r.tecnico_id
GROUP BY t.id, t.nombre
HAVING SUM(r.coste_reparacion) > 100.00;

-- CONSULTA 7
-- Muestra el nombre de los artículos y el nombre de su respectivo fabricante, pero filtrando exclusivamente aquellos artículos cuyos fabricantes sean originarios de 'Estados Unidos' o 'Taiwán' .
SELECT a.nombre AS articulo,
       f.nombre AS fabricante
FROM articulos a
INNER JOIN fabricantes f ON a.fabricante_id = f.id
WHERE f.pais IN ('Estados Unidos', 'Taiwán');

-- CONSULTA 8
-- Muestra el nombre de todos los técnicos y, al lado, el número total de reparaciones que ha realizado cada uno de ellos.
SELECT t.nombre AS tecnico,
       COUNT(r.id) AS total_reparaciones
FROM tecnicos t
LEFT JOIN reparaciones r ON t.id = r.tecnico_id
GROUP BY t.id, t.nombre;

-- CONSULTA 9
-- Muestra el nombre del fabricante y el número total de artículos que produce, pero solo de aquellos fabricantes que tengan un número de artículos mayor o igual a 2.
SELECT f.nombre AS fabricante,
       COUNT(a.id) AS total_articulos
FROM fabricantes f
INNER JOIN articulos a ON f.id = a.fabricante_id
GROUP BY f.id, f.nombre
HAVING COUNT(a.id) >= 2;

-- CONSULTA 10
-- Muestra el nombre del técnico, su especialidad y la descripción de la reparación más costosa que ha realizado cada uno de ellos.
SELECT t.nombre AS tecnico,
       t.especialidad,
       r.descripcion_averia
FROM tecnicos t
INNER JOIN reparaciones r ON t.id = r.tecnico_id
WHERE r.coste_reparacion = (
    SELECT MAX(r2.coste_reparacion)
    FROM reparaciones r2
    WHERE r2.tecnico_id = t.id
);

--Ejemplos de UPDATE 
-- 1. Actualizar un solo campo (rebajar el 'SSD NVMe 1TB' de 79.99 a 74.99)
UPDATE articulos
SET precio = 74.99
WHERE id = 2;

-- 2. Actualizar varias columnas a la vez (ascenso y subida de sueldo a Luis Martínez)
UPDATE tecnicos
SET especialidad = 'Portátiles y Microsoldadura', salario = 1850.00
WHERE id = 3;

-- 3. Actualizar con cálculo matemático y filtro múltiple (subir 10% los productos de Asus)
UPDATE articulos
SET precio = precio * 1.10
WHERE fabricante_id = 2;

-- 4. Aprovechar ON UPDATE CASCADE (cambiar el ID de Logitech de 4 a 40)
UPDATE fabricantes
SET id = 40
WHERE id = 4;

--Crear usuarios y permisos
-- 1. Crear usuario para un técnico de taller (solo conexión local)
CREATE USER 'tecnico_taller'@'localhost' IDENTIFIED BY 'Taller2026#';

-- Permitirle consultar el catálogo de artículos, pero no modificar precios
GRANT SELECT ON tienda_informatica.articulos TO 'tecnico_taller'@'localhost';

-- Permitirle ver, registrar y actualizar reparaciones (sin acceso a la tabla 'tecnicos' ni a los salarios)
GRANT SELECT, INSERT, UPDATE ON tienda_informatica.reparaciones TO 'tecnico_taller'@'localhost';

-- 2. Crear usuario encargado con control total sobre toda la base de datos
CREATE USER 'encargado'@'localhost' IDENTIFIED BY 'AdminTienda2026!';
GRANT ALL PRIVILEGES ON tienda_informatica.* TO 'encargado'@'localhost';

-- Comprobar qué permisos tiene activos un usuario
SHOW GRANTS FOR 'tecnico_taller'@'localhost';

--Quitar permisos o borrar usuarios
-- Quitarle al técnico el permiso de registrar nuevas reparaciones
REVOKE INSERT ON tienda_informatica.reparaciones FROM 'tecnico_taller'@'localhost';

-- Eliminar el usuario por completo
DROP USER 'tecnico_taller'@'localhost'; 

--Una vista
CREATE VIEW v_articulos_gama_baja AS 
	SELECT *
    FROM articulos
	WHERE precio <= 50.00
    WITH CHECK OPTION;