CREATE TABLE duenos (
    id_dueno SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) UNIQUE NOT NULL
);

CREATE TABLE mascotas (
    id_mascota SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    especie VARCHAR(50) NOT NULL,
    id_dueno INT NOT NULL,
    -- Relación 1:N: un dueño puede tener varias mascotas
    CONSTRAINT fk_dueno_mascota FOREIGN KEY (id_dueno) REFERENCES duenos(id_dueno)
);

CREATE TABLE historias_clinicas (
    id_historia SERIAL PRIMARY KEY,
    fecha_creacion DATE DEFAULT CURRENT_DATE,
    id_mascota INT UNIQUE NOT NULL,
    -- Relación 1:1: cada mascota tiene una sola historia clínica
    CONSTRAINT fk_mascota_historia FOREIGN KEY (id_mascota) REFERENCES mascotas(id_mascota)
);

CREATE TABLE citas (
    id_cita SERIAL PRIMARY KEY,
    fecha_hora TIMESTAMP NOT NULL,
    estado VARCHAR(20) CHECK (estado IN ('Programada', 'Completada', 'Cancelada')),
    id_mascota INT NOT NULL,
    -- Relación 1:N: cada cita pertenece a una mascota
    CONSTRAINT fk_mascota_cita FOREIGN KEY (id_mascota) REFERENCES mascotas(id_mascota)
);

CREATE TABLE tratamientos (
    id_tratamiento SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    costo DECIMAL(10,2) CHECK (costo >= 0) NOT NULL
);

CREATE TABLE cita_tratamiento (
    id_cita INT NOT NULL,
    id_tratamiento INT NOT NULL,
    PRIMARY KEY (id_cita, id_tratamiento),
    -- Relación N:N: una cita puede incluir varios tratamientos y un tratamiento estar en varias citas
    CONSTRAINT fk_cita FOREIGN KEY (id_cita) REFERENCES citas(id_cita),
    CONSTRAINT fk_tratamiento FOREIGN KEY (id_tratamiento) REFERENCES tratamientos(id_tratamiento)
);

-- Carga de datos

INSERT INTO duenos (nombre, telefono) VALUES
('Camilo Desza', '3624123456'),
('Ana Rodríguez', '3624654321'),
('Lautaro Canela', '3624987654');

INSERT INTO mascotas (nombre, especie, id_dueno) VALUES
('Firulais', 'Perro', 1),
('Michi', 'Gato', 1),
('Luna', 'Perro', 2),
('Coco', 'Loro', 3);

INSERT INTO historias_clinicas (id_mascota) VALUES
(1),
(2),
(3),
(4);

INSERT INTO citas (fecha_hora, estado, id_mascota) VALUES
('2026-11-12 10:00:00', 'Completada', 1),
('2026-11-13 16:30:00', 'Programada', 3),
('2026-11-14 09:15:00', 'Programada', 1);

INSERT INTO tratamientos (nombre, costo) VALUES
('Vacuna Antirrábica', 15000.00),
('Desparasitación', 8500.00),
('Control General', 5000.00);

INSERT INTO cita_tratamiento (id_cita, id_tratamiento) VALUES
(1, 1),
(1, 2),
(2, 3),
(3, 1);
