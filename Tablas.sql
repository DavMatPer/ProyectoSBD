Create DATABASE if not exists Proyecto_SBD;

-- Tabla de materiales

-- Creando tablas padres
USE proyecto_sbd;

select * from consumibles;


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



-- Creacion clase padre
create table if not exists movimientos (
	id_movimiento int primary key,
    -- Discriminador de tipo
    tipo_material enum('Compra', 'Retorno', 'Despacho', 'Perdida')
);

create table if not exists proveedor (
	ruc char(13) primary key,
    nombre_empresa varchar(120) not null,
    numero_contacto varchar(20) not null
);

create table if not exists usuario (
	id_usuario int primary key auto_increment,
    nombre varchar(100) not null,
    telefono varchar(20) not null,
    correo varchar(250) not null,
    ocupacion varchar (50) not null
);

create table if not exists compra (
	id_compra int primary key auto_increment,
    id_usuario int not null,
    costo_total decimal(10,2) not null,
    
    constraint fk_compra_usuario
		foreign key (id_usuario)
	references usuario(id_usuario)
    on delete cascade
);

create table if not exists detalle_compra (
	id_detalle_compra int auto_increment primary key,
    fecha_compra date not null,
    precio_unitario decimal(10,2) not null,
    cantidad int not null,
    id_compra int not null,
    id_material int not null,
    
    constraint fk_detalle_compra 
		foreign key (id_compra)
	references compra(id_compra),
    
    constraint fk_material_detalle 
		foreign key (id_material)
	references materiales(id_material)
    on delete cascade
);

create table if not exists venta (
	ruc char(13) not null,
    id_compra int not null,
    
	constraint fk_venta_proveedor 
		foreign key (ruc)
	references proveedor(ruc),
    
    constraint fk_compra_venta
		foreign key (id_compra)
	references compra(id_compra)
    on delete cascade
);

create table if not exists recepcion(
	id_movimiento int primary key,
    id_compra int not null,
    id_usuario int not null,
    
    constraint fk_recepcion_mov 
		foreign key (id_movimiento)
	references movimientos(id_movimiento),
    
    constraint fk_usuario_recepcion
		foreign key (id_usuario)
	references usuario(id_usuario)
    on delete cascade,
    
    constraint fk_compra_recepcion
		foreign key (id_compra)
	references compra(id_compra)
);

create table if not exists perdida (
	id_movimiento int primary key,
    reporte text not null,
    id_usuario int not null,
    
    constraint fk_perdida_mov 
		foreign key (id_movimiento)
	references movimientos(id_movimiento),
    
    constraint fk_usuario_perdida
		foreign key (id_usuario)
	references usuario(id_usuario)
    on delete cascade
);

create table if not exists obra (
	id_obra int primary key,
    presupuesto_inicial decimal(10,2) not null,
    estado_obra boolean not null,
    id_usuario int not null,
    
    constraint fk_usuario_obra
		foreign key (id_usuario)
	references usuario(id_usuario)
    on delete cascade
);

create table if not exists despacho (
	id_movimiento int primary key,
    id_usuario int not null,
    id_obra int not null,
    
    constraint fk_despacho_mov 
		foreign key (id_movimiento)
	references movimientos(id_movimiento),
    
    constraint fk_despacho_usuario 
		foreign key (id_usuario)
	references usuario(id_usuario),
    
    constraint fk_despacho_obra
		foreign key (id_obra)
	references obra(id_obra)
    
);

create table if not exists retorno (
	id_movimiento int primary key,
    id_usuario int not null,
    id_obra int not null,
    
    constraint fk_retorno_mov 
		foreign key (id_movimiento)
	references movimientos(id_movimiento),
    
    constraint fk_retorno_usuario 
		foreign key (id_usuario)
	references usuario(id_usuario),
    
    constraint fk_retorno_obra
		foreign key (id_obra)
	references obra(id_obra)
);


CREATE TABLE IF NOT EXISTS detalle_requerimiento  (
	id_detalle_requerimiento INT PRIMARY KEY AUTO_INCREMENT,
    id_obra INT NOT NULL,
    id_material INT NOT NULL,
    cantidad INT NOT NULL CONSTRAINT chk_cantidad CHECK (cantidad > 0),
    fecha_actualizacion  DATE NOT NULL,
    fecha_anterior_actualizacion DATE NOT NULL,
    cantidad_faltante INT NOT NULL  CONSTRAINT chk_cantidad_faltante CHECK (cantidad_faltante > 0),
    
    CONSTRAINT fk_material
		FOREIGN KEY (id_material) REFERENCES materiales(id_material),
	CONSTRAINT fk_obra
		FOREIGN KEY (id_obra) REFERENCES obra(id_obra),
	CONSTRAINT chk_cantidades
		CHECK (cantidad >= cantidad_faltante),
	CONSTRAINT chk_actualizaciones
		CHECK (fecha_actualizacion >= fecha_anterior_actualizacion)
);

CREATE TABLE IF NOT EXISTS unidad  (
	id_unidad INT PRIMARY KEY AUTO_INCREMENT,
    id_material INT NOT NULL,
    fecha_entrada  DATE NOT NULL,
    fecha_vencimiento DATE NULL,
    estado_unidad BOOLEAN DEFAULT true not null,
    
    CONSTRAINT fk_material_unidad
		FOREIGN KEY (id_material) REFERENCES materiales(id_material)
);

CREATE TABLE IF NOT EXISTS bodega  (
	id_bodega INT PRIMARY KEY AUTO_INCREMENT,
    direccion text 
);


CREATE TABLE IF NOT EXISTS r_unidad_bodega  (
	id_r_unidad_bodega INT PRIMARY KEY AUTO_INCREMENT,
    id_unidad INT NOT NULL,
    id_bodega INT NOT NULL,
    esta_en_bodega BOOLEAN NOT NULL,
    
    CONSTRAINT fk_unidad
		FOREIGN KEY (id_unidad) REFERENCES unidad( id_unidad),
	CONSTRAINT fk_bodega
		FOREIGN KEY (id_bodega) REFERENCES bodega( id_bodega)
);

CREATE TABLE IF NOT EXISTS detalle_mov (
	id_detalle_mov INT PRIMARY KEY AUTO_INCREMENT,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    fecha DATE NOT NULL,
    id_movimiento INT NOT NULL,
    CONSTRAINT fk_mov_detalle_mov
		FOREIGN KEY (id_movimiento) REFERENCES movimientos(id_movimiento)
);

CREATE TABLE IF NOT EXISTS r_unidad_detalle_mov (
	id_r_unidadD_detalle_mov INT PRIMARY KEY AUTO_INCREMENT,
    id_unidad INT NOT NULL,
    id_detalle_mov INT NOT NULL,
    
    CONSTRAINT fk_unidad_r_detalle_mov
		FOREIGN KEY (id_unidad) REFERENCES unidad( id_unidad),
	CONSTRAINT fk_detalle_mov_r_unidad
		FOREIGN KEY (id_detalle_mov) REFERENCES detalle_mov( id_detalle_mov)
);




