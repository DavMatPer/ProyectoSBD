CREATE DATABASE IF NOT EXISTS Proyecto_SBD;
USE Proyecto_SBD;
-- drop database proyecto_sbd

-- ======================================================
-- 1. TABLAS DE CONFIGURACIÓN Y CLASIFICACIÓN
-- ======================================================

-- Nueva tabla para predefinir medidas (Normalización)
CREATE TABLE IF NOT EXISTS unidades_medida (
    id_unidad_medida INT PRIMARY KEY AUTO_INCREMENT,
    nombre_unidad VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS familia (
    id_familia INT PRIMARY KEY AUTO_INCREMENT,
    material VARCHAR(50) NOT NULL,
    uso VARCHAR(50) NOT NULL,
    CONSTRAINT uq_nombre_familia UNIQUE (material, uso)
); 

CREATE TABLE IF NOT EXISTS caracteristicas (
    id_caracteristica INT PRIMARY KEY AUTO_INCREMENT,
    id_familia INT NOT NULL,
    medida FLOAT(7,2) NOT NULL CHECK (medida >= 0),
    CONSTRAINT fk_familia FOREIGN KEY (id_familia) REFERENCES familia(id_familia) ON DELETE CASCADE,
    CONSTRAINT uq_caracteristica UNIQUE (id_familia, medida)
);

CREATE TABLE IF NOT EXISTS materiales (
    id_material INT PRIMARY KEY AUTO_INCREMENT,
    cantidad_actual INT NOT NULL CHECK (cantidad_actual >= 0),
    cantidad_minima INT NOT NULL CHECK (cantidad_minima >= 0),
    id_unidad_medida INT NOT NULL, -- Relación a la nueva tabla
    tipo_material ENUM('Griferia', 'Soporteria', 'Tuberia', 'Consumible') NOT NULL,
    CONSTRAINT fk_material_unidad_medida 
        FOREIGN KEY (id_unidad_medida) REFERENCES unidades_medida(id_unidad_medida)
);

-- Especializaciones de materiales (RF 3.2)
CREATE TABLE IF NOT EXISTS griferia (
    id_material INT PRIMARY KEY,
    medida FLOAT(7,2) NOT NULL CHECK (medida >= 0),
    descripcion VARCHAR(50) NOT NULL,
    tipo VARCHAR(30) NOT NULL,
    CONSTRAINT fk_griferia_material FOREIGN KEY (id_material) REFERENCES materiales(id_material) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS soporteria (
    id_material INT PRIMARY KEY,
    material VARCHAR(50) NOT NULL,
    medida FLOAT(7,2) NOT NULL CHECK (medida >= 0),
    tipo VARCHAR(30) NOT NULL,
    CONSTRAINT fk_soporteria_material FOREIGN KEY (id_material) REFERENCES materiales(id_material) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS tuberias_accesorios (
    id_material INT PRIMARY KEY,
    es_tuberia BOOLEAN NOT NULL,
    id_caracteristica INT NOT NULL,
    CONSTRAINT fk_tuberia_material FOREIGN KEY (id_material) REFERENCES materiales(id_material) ON DELETE CASCADE,
    CONSTRAINT fk_tuberia_caracteristica FOREIGN KEY (id_caracteristica) REFERENCES caracteristicas(id_caracteristica)
);

CREATE TABLE IF NOT EXISTS consumibles (
    id_material INT PRIMARY KEY,
    descripcion VARCHAR(30) NOT NULL,
    medida float(5,2) not null check (medida >= 0),
    CONSTRAINT fk_consumible_material FOREIGN KEY (id_material) REFERENCES materiales(id_material) ON DELETE CASCADE
);

-- ======================================================
-- 2. ACTORES Y GESTIÓN DE COMPRAS (Cabecera Asociativa)
-- ======================================================

CREATE TABLE IF NOT EXISTS proveedor (
    ruc CHAR(13) PRIMARY KEY,
    nombre_empresa VARCHAR(120) NOT NULL UNIQUE,
    numero_contacto VARCHAR(20) NOT NULL
);

CREATE TABLE IF NOT EXISTS usuario (
    id_usuario INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    correo VARCHAR(250) NOT NULL UNIQUE,
    ocupacion VARCHAR(50) NOT NULL
);

-- Compra como Entidad Asociativa (Usuario <-> Proveedor)
CREATE TABLE IF NOT EXISTS compra (
    id_compra INT PRIMARY KEY AUTO_INCREMENT,
    id_usuario INT NOT NULL,
    ruc CHAR(13) NOT NULL,
    fecha_compra DATE NOT NULL,
    costo_total DECIMAL(10,2) NOT NULL CONSTRAINT chk_costo CHECK (costo_total >= 0),
    CONSTRAINT fk_compra_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
    CONSTRAINT fk_compra_proveedor FOREIGN KEY (ruc) REFERENCES proveedor(ruc)
);

CREATE TABLE IF NOT EXISTS detalle_compra (
    id_detalle_compra INT AUTO_INCREMENT PRIMARY KEY,
    precio_unitario DECIMAL(10,2) NOT NULL CONSTRAINT chk_precio CHECK (precio_unitario > 0),
    cantidad INT NOT NULL CONSTRAINT chk_cantidad_detalle CHECK (cantidad > 0),
    id_compra INT NOT NULL,
    id_material INT NOT NULL,
    CONSTRAINT fk_detalle_compra_cabecera FOREIGN KEY (id_compra) REFERENCES compra(id_compra) ON DELETE CASCADE,
    CONSTRAINT fk_material_detalle FOREIGN KEY (id_material) REFERENCES materiales(id_material) ON DELETE CASCADE
);

-- ======================================================
-- 3. MOVIMIENTOS E INVENTARIO
-- ======================================================

CREATE TABLE IF NOT EXISTS movimientos (
    id_movimiento INT PRIMARY KEY AUTO_INCREMENT,
    tipo_movimiento ENUM('Recepcion', 'Retorno', 'Despacho', 'Perdida') NOT NULL,
    fecha_movimiento DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS recepcion (
    id_movimiento INT PRIMARY KEY,
    id_compra INT NOT NULL,
    id_usuario INT NOT NULL,
    CONSTRAINT fk_recepcion_mov FOREIGN KEY (id_movimiento) REFERENCES movimientos(id_movimiento),
    CONSTRAINT fk_usuario_recepcion FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
    CONSTRAINT fk_compra_recepcion FOREIGN KEY (id_compra) REFERENCES compra(id_compra)
);

CREATE TABLE IF NOT EXISTS perdida (
    id_movimiento INT PRIMARY KEY,
    reporte TEXT NOT NULL,
    id_usuario INT NOT NULL,
    CONSTRAINT fk_perdida_mov FOREIGN KEY (id_movimiento) REFERENCES movimientos(id_movimiento),
    CONSTRAINT fk_usuario_perdida FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS obra (
    id_obra INT PRIMARY KEY AUTO_INCREMENT,
    presupuesto_inicial DECIMAL(10,2) NOT NULL CONSTRAINT chk_presupuesto CHECK (presupuesto_inicial >= 0),
    estado_obra BOOLEAN NOT NULL, 
    id_usuario INT NOT NULL,
    CONSTRAINT fk_usuario_obra FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS despacho (
    id_movimiento INT PRIMARY KEY,
    id_usuario INT NOT NULL,
    id_obra INT NOT NULL,
    CONSTRAINT fk_despacho_mov FOREIGN KEY (id_movimiento) REFERENCES movimientos(id_movimiento),
    CONSTRAINT fk_despacho_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario),
    CONSTRAINT fk_despacho_obra FOREIGN KEY (id_obra) REFERENCES obra(id_obra)
);

CREATE TABLE IF NOT EXISTS retorno (
    id_movimiento INT PRIMARY KEY,
    id_usuario INT NOT NULL,
    id_obra INT NOT NULL,
    CONSTRAINT fk_retorno_mov FOREIGN KEY (id_movimiento) REFERENCES movimientos(id_movimiento),
    CONSTRAINT fk_retorno_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario),
    CONSTRAINT fk_retorno_obra FOREIGN KEY (id_obra) REFERENCES obra(id_obra)
);

-- ======================================================
-- 4. REQUERIMIENTOS Y CONTROL DE LOTES
-- ======================================================

CREATE TABLE IF NOT EXISTS detalle_requerimiento (
    id_detalle_requerimiento INT PRIMARY KEY AUTO_INCREMENT,
    id_obra INT NOT NULL,
    id_material INT NOT NULL,
    cantidad INT NOT NULL CONSTRAINT chk_cantidad CHECK (cantidad > 0),
    fecha_actualizacion DATE NOT NULL,
    fecha_anterior_actualizacion DATE NOT NULL,
    cantidad_faltante INT NOT NULL CONSTRAINT chk_cantidad_faltante CHECK (cantidad_faltante >= 0),
    CONSTRAINT fk_material_req FOREIGN KEY (id_material) REFERENCES materiales(id_material),
    CONSTRAINT fk_obra_req FOREIGN KEY (id_obra) REFERENCES obra(id_obra),
    CONSTRAINT chk_cantidades CHECK (cantidad >= cantidad_faltante),
    CONSTRAINT chk_actualizaciones CHECK (fecha_actualizacion >= fecha_anterior_actualizacion)
);

CREATE TABLE IF NOT EXISTS unidad (
    id_unidad INT PRIMARY KEY AUTO_INCREMENT,
    id_material INT NOT NULL,
    fecha_entrada DATE NOT NULL,
    fecha_vencimiento DATE NULL,
    estado_unidad BOOLEAN DEFAULT TRUE NOT NULL,
    CONSTRAINT fk_material_unidad FOREIGN KEY (id_material) REFERENCES materiales(id_material)
);

CREATE TABLE IF NOT EXISTS bodega (
    id_bodega INT PRIMARY KEY AUTO_INCREMENT,
    direccion VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS r_unidad_bodega (
    id_r_unidad_bodega INT PRIMARY KEY AUTO_INCREMENT,
    id_unidad INT NOT NULL,
    id_bodega INT NOT NULL,
    esta_en_bodega BOOLEAN NOT NULL,
    CONSTRAINT fk_unidad_bod FOREIGN KEY (id_unidad) REFERENCES unidad(id_unidad),
    CONSTRAINT fk_bodega_rel FOREIGN KEY (id_bodega) REFERENCES bodega(id_bodega)
);

CREATE TABLE IF NOT EXISTS detalle_mov (
    id_detalle_mov INT PRIMARY KEY AUTO_INCREMENT,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    fecha DATE NOT NULL,
    id_movimiento INT NOT NULL,
    CONSTRAINT fk_mov_detalle_mov FOREIGN KEY (id_movimiento) REFERENCES movimientos(id_movimiento)
);

CREATE TABLE IF NOT EXISTS r_unidad_detalle_mov (
    id_r_unidadD_detalle_mov INT PRIMARY KEY AUTO_INCREMENT,
    id_unidad INT NOT NULL,
    id_detalle_mov INT NOT NULL,
    CONSTRAINT fk_unidad_r_detalle FOREIGN KEY (id_unidad) REFERENCES unidad(id_unidad),
    CONSTRAINT fk_detalle_mov_r_unid FOREIGN KEY (id_detalle_mov) REFERENCES detalle_mov(id_detalle_mov)
);