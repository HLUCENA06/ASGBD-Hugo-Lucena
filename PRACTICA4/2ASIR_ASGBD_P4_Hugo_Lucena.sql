-- Ejercicio 1
DELIMITER $
CREATE PROCEDURE juegosmoba()
BEGIN
    SELECT j.id_juego, j.nombre_juego, g.nombre_genero
    FROM juego j, genero g
    WHERE j.id_genero = g.id_genero AND nombre_genero = 'MOBA';
END $
DELIMITER ;

call juegosmoba()

-- Ejercicio 2
DELIMITER $
CREATE PROCEDURE juegossupercell()
BEGIN
    SELECT j.id_juego, j.nombre_juego, d.nombre_desarrollador
    FROM juego j
    JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    WHERE d.nombre_desarrollador = 'Supercell';
END $
DELIMITER ;

CALL juegossupercell();

-- Ejercicio 3
DELIMITER $
CREATE PROCEDURE juegosps()
BEGIN
    SELECT j.id_juego, j.nombre_juego, g.nombre_genero, nombre_plataforma
    FROM juego j
    JOIN genero g ON g.id_genero = j.id_genero
    JOIN desarrollador_juego dj ON dj.id_juego = j.id_juego
    JOIN plataforma_juego pj ON pj.id_desarrollador_juego = dj.id_des_juego
    JOIN plataforma p ON p.id_plataforma = pj.id_plataforma
    WHERE p.nombre_plataforma = 'PlayStation';
END $
DELIMITER ;

CALL juegosps;

-- Ejercicio 4
DELIMITER $
CREATE PROCEDURE juegos2022()
BEGIN
    SELECT COUNT(DISTINCT dj.id_juego) AS total_2022
    FROM juego j
    JOIN genero g ON g.id_genero = j.id_genero
    JOIN desarrollador_juego dj ON dj.id_juego = j.id_juego
    JOIN plataforma_juego pj ON pj.id_desarrollador_juego = dj.id_des_juego
    JOIN plataforma p ON p.id_plataforma = pj.id_plataforma
    WHERE pj.anio_lanzamiento = 2022;
END $
DELIMITER ;

CALL juegos2022;

-- Ejercicio 5

-- Ejercicio 6

-- Ejercicio 7

-- Ejercicio 8

-- Ejercicio 9

-- Ejercicio 10

-- Ejercicio 11

-- Ejercicio 12

-- Ejercicio 13

-- Ejercicio 14

-- Ejercicio 15

-- Ejercicio 16

-- Ejercicio 17

-- Ejercicio 18

-- Ejercicio 19

-- Ejercicio 20

-- Ejercicio 21

-- Ejercicio 22

-- Ejercicio 23

-- Ejercicio 24