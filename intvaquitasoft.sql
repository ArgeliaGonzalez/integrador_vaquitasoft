CREATE DATABASE intvaquitasoft;
USE intvaquitasoft;  

CREATE TABLE USUARIO (
    usuario_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    telefono VARCHAR(15) UNIQUE,
    sexo VARCHAR (10) NOT NULL,
    edad INT CHECK (edad >= 0 AND edad <= 120),
    correo_electronico VARCHAR(100) UNIQUE NOT NULL,
    clave_acceso VARCHAR(100) NOT NULL,
    rancho_id INT DEFAULT 1 
);

INSERT INTO USUARIO (nombre, telefono, sexo, edad, correo_electronico, clave_acceso)
VALUES ('Propietario', '9611234567', 'Masculino', 56, 'propietario@vaquitasoft.com','$2b$10$T7WBuP1AcyCXtMESCpUiguHV69uquMpfP/EHx6TJ7wm943yOjZlVm'), 
        ('Empleado', '9613054856', 'Femenino', 20, 'empleado@vaquitasoft.com', '$2b$10$T7WBuP1AcyCXtMESCpUiguHV69uquMpfP/EHx6TJ7wm943yOjZlVm');

CREATE TABLE RANCHO (
    rancho_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    locacion VARCHAR(100) NOT NULL DEFAULT 'Ubicación Desconocida',
    propietario_id INT DEFAULT 1
);
INSERT INTO RANCHO (nombre, locacion, propietario_id)
VALUES ('cintalapa', 'cintalapa', 1);

ALTER TABLE USUARIO
ADD CONSTRAINT fk_usuario_rancho
FOREIGN KEY (rancho_id) REFERENCES RANCHO(rancho_id)
ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE RANCHO
ADD CONSTRAINT fk_rancho_propietario
FOREIGN KEY (propietario_id) REFERENCES USUARIO(usuario_id)
ON UPDATE CASCADE ON DELETE RESTRICT;

CREATE TABLE RAZA (
  raza_id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO RAZA (nombre) VALUES
('Angus'),
('Charolais'),
('Holstein'),
('Simmental'),
('Hereford'),
('Brahman'),
('Brangus'),
('Beefmaster'),
('Jersey'),
('Limousin');

CREATE TABLE ANIMAL (
  arete_id BIGINT PRIMARY KEY NOT NULL UNIQUE,
  nombre VARCHAR(50) NOT NULL,
  fecha_nacimiento DATE NOT NULL,
  peso DECIMAL(10,2) CHECK (peso >= 0),
  sexo VARCHAR(10) NOT NULL,
  rancho_id INT NOT NULL DEFAULT 1,
  raza_id INT DEFAULT 1,
  estado VARCHAR (10) DEFAULT 'Activo',
  fecha_baja DATE,
  FOREIGN KEY (rancho_id) REFERENCES RANCHO(rancho_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (raza_id) REFERENCES RAZA(raza_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE VENTA (
  venta_id INT AUTO_INCREMENT PRIMARY KEY,
  arete_id BIGINT,
  precio_venta DECIMAL(10,2) CHECK (precio_venta >= 0),
  peso_final DECIMAL(10,2) CHECK (peso_final >= 0),
  fecha_baja DATE,
  estado VARCHAR (10) DEFAULT 'Vendido',
  FOREIGN KEY (arete_id) REFERENCES ANIMAL(arete_id)
      ON UPDATE CASCADE ON DELETE CASCADE
);

DELIMITER $$
CREATE TRIGGER trg_actualizar_estado_animal_venta
AFTER INSERT ON VENTA
FOR EACH ROW
BEGIN
    UPDATE ANIMAL
    SET 
        estado = NEW.estado,     
        fecha_baja = NEW.fecha_baja
    WHERE 
        arete_id = NEW.arete_id;
END $$
DELIMITER ;      


CREATE TABLE ALIMENTO (
  compra_id INT AUTO_INCREMENT PRIMARY KEY,
  tipo VARCHAR(100) NOT NULL,
  alimento VARCHAR (50),
  cantidad DECIMAL(10,2) CHECK (cantidad > 0),
  precio DECIMAL(10,2) CHECK (precio >= 0),
  fecha_compra DATE NOT NULL,
  rancho_id INT DEFAULT 1,
  FOREIGN KEY (rancho_id) REFERENCES RANCHO(rancho_id)
      ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE CONSULTA (
  consulta_id INT AUTO_INCREMENT PRIMARY KEY,
  arete_id BIGINT NOT NULL,
  padecimiento VARCHAR(100) NOT NULL,
  FOREIGN KEY (arete_id) REFERENCES ANIMAL(arete_id)
      ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE MEDICAMENTO (
  medicamento_id INT AUTO_INCREMENT PRIMARY KEY UNIQUE,
  nombre VARCHAR(50) NOT NULL,
  descripcion VARCHAR(250)
);
INSERT INTO MEDICAMENTO (nombre, descripcion) VALUES
('Penicilina G Procaína', 'Combate una amplia gama de infecciones bacterianas, especialmente las causadas por bacterias Gram-positivas'),
('Oxitetraciclina L.A.', 'Se usa para tratar infecciones respiratorias, digestivas, urinarias y reproductivas'),
('Tilosina', 'Es muy eficaz contra infecciones respiratorias causadas por Mycoplasma'),
('Florfenicol', 'Utilizado para tratar enfermedades respiratorias graves'),
('Sulfadimidina', 'Para tratar infecciones del tracto urinario, respiratorio y digestivo.'),
('Cefalexina', 'Trata infecciones de la piel, infecciones del tracto urinario e infecciones de tejidos blandos.'),
('Ampicilina', 'Se usa para infecciones respiratorias, digestivas y urogenitales.'),
('Enrofloxacino', 'Trata infecciones severas o complicadas, especialmente del sistema respiratorio, digestivo y de tejidos blandos.');

CREATE TABLE RECORDATORIO (
  calendario_id INT AUTO_INCREMENT PRIMARY KEY,
  fecha DATE NOT NULL UNIQUE
);

CREATE TABLE RECETA (
  consulta_id INT NOT NULL,
  fecha_inicio DATE,
  medicamento_id INT NOT NULL,
  calendario_id INT NOT NULL,
  dosis INT CHECK (dosis > 0),
  PRIMARY KEY (consulta_id, medicamento_id, calendario_id),
  FOREIGN KEY (consulta_id) REFERENCES CONSULTA(consulta_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (medicamento_id) REFERENCES MEDICAMENTO(medicamento_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (calendario_id) REFERENCES RECORDATORIO(calendario_id)
      ON UPDATE CASCADE ON DELETE CASCADE
);