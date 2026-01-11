Create DATABASE if not exists Proyecto_SBD;

-- Tabla de materiales

-- Creando tablas padres
USE proyecto_sbd;

CREATE TABLE if not exists materiales (
	id_material int primary key auto_increment,
    cantidad_actual INT NOT NULL CHECK (cantidad_actual >= 0),
    cantidad_minima INT NOT NULL CHECK (cantidad_minima >= 0) ,
    unidad_medida VARCHAR(30) NOT NULL,
    -- Discriminador de tipo
    tipo_material ENUM('Griferia', 'Soporteria', 'Tuberia', 'Consumible')
	);
    
CREATE TABLE IF NOT EXISTS familia (
	id_familia  int primary key auto_increment,
    material VARCHAR(50) NOT NULL,
    uso VARCHAR(50) NOT NULL,
    CONSTRAINT uq_nombre_familia UNIQUE (material, uso)
    ); 
    
CREATE TABLE IF NOT EXISTS caracteristicas (
	id_caracteristica  int primary key auto_increment,
    id_familia int NOT NULL,
    medida FLOAT(7,2) NOT NULL CHECK (medida >= 0),
    CONSTRAINT fk_familia
		FOREIGN KEY (id_familia)REFERENCES familia(id_familia)
        ON DELETE CASCADE, -- SI SE ELIMINA EL REGISTRO PADRE SE ELIMINAN LOS HIJOS
	CONSTRAINT uq_caracteristica UNIQUE (id_familia, medida)
    );
    
-- crear sub_tipos
CREATE TABLE IF NOT EXISTS griferia (
    id_material INT PRIMARY KEY,
    medida FLOAT(7,2) NOT NULL CHECK (medida >= 0),
    descripcion VARCHAR(50) NOT NULL,
    tipo VARCHAR(30) NOT NULL,
    CONSTRAINT fk_griferia_material 
        FOREIGN KEY (id_material) REFERENCES materiales(id_material)
        ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS soporteria (
    id_material INT PRIMARY KEY,
    material VARCHAR(50) NOT NULL,
    medida FLOAT(7,2) NOT NULL CHECK (medida >= 0),
    tipo VARCHAR(30) NOT NULL,
    CONSTRAINT fk_soporteria_material 
        FOREIGN KEY (id_material) REFERENCES materiales(id_material)
        ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS tuberias_accesorios (
    id_material INT PRIMARY KEY,
    es_tuberia BOOLEAN NOT NULL, -- si es tuberia marca true
    id_caracteristica INT NOT NULL,
    CONSTRAINT fk_tuberia_material 
        FOREIGN KEY (id_material) REFERENCES materiales(id_material)
        ON DELETE CASCADE,
    CONSTRAINT fk_tuberia_caracteristica
        FOREIGN KEY (id_caracteristica) REFERENCES caracteristicas(id_caracteristica)
);

CREATE TABLE IF NOT EXISTS consumibles (
	id_material INT PRIMARY KEY,
    descripcion VARCHAR(30) NOT NULL,
    CONSTRAINT fk_consumible_material 
        FOREIGN KEY (id_material) REFERENCES materiales(id_material)
        ON DELETE CASCADE
);
