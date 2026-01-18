USE proyecto_sbd;

-- Familias de materiales (RF 3.2)
INSERT INTO familia (material, uso) VALUES 
('PVC Presión', 'Agua Potable'), ('PVC Desagüe', 'Alcantarillado'),
('Cobre', 'Agua Caliente'), ('PPR', 'Termofusión'),
('Bronce', 'Válvulas'), ('Hierro Galv.', 'Estructural'),
('ABS', 'Ventilación'), ('PEAD', 'Riego'),
('Acero Inox', 'Grifería Lujo'), ('Caucho', 'Empaques');

-- Características (Medidas asociadas a familias)
INSERT INTO caracteristicas (id_familia, medida) VALUES 
(1, 20.00), (1, 25.00), (1, 32.00), -- PVC Presión
(2, 50.00), (2, 110.00),           -- PVC Desagüe
(3, 15.00), (3, 22.00),           -- Cobre
(4, 20.00), (4, 25.00),           -- PPR
(5, 0.50);                        -- Bronce (1/2 pulgada)

-- Usuarios (Administradores, Jefes de Obra) [cite: 11]
INSERT INTO usuario (nombre, telefono, correo, ocupacion) VALUES 
('Juan Pérez', '0991234567', 'juan.p@mphidros.com', 'Administrador de Almacén'),
('María García', '0997654321', 'm.garcia@mphidros.com', 'Jefe de Proyecto'),
('Carlos Ruiz', '0988887777', 'c.ruiz@mphidros.com', 'Jefe de Obra'),
('Ana Belén', '0991112222', 'a.belen@mphidros.com', 'Administrador del Sistema'),
('Luis Mora', '0973334444', 'l.mora@mphidros.com', 'Jefe de Obra'),
('Sofía Lara', '0965556666', 's.lara@mphidros.com', 'Logística'),
('Diego Sosa', '0954443333', 'd.sosa@mphidros.com', 'Jefe de Obra'),
('Elena Paz', '0942221111', 'e.paz@mphidros.com', 'Asistente Almacén'),
('Roberto Sol', '0930009999', 'r.sol@mphidros.com', 'Jefe de Proyecto'),
('Lucía Méndez', '0928887777', 'l.mendez@mphidros.com', 'Jefe de Obra');

-- Proveedores (RF 3.3)
INSERT INTO proveedor (ruc, nombre_empresa, numero_contacto) VALUES 
('1790001234001', 'MegaHierro S.A.', '022444555'),
('1790005678001', 'Ferretería El Especialista', '022111222'),
('1790009999001', 'HidroStock Ecuador', '042333444'),
('0992223334001', 'Suministros Hidráulicos S.A.', '042000111'),
('0102030405001', 'Importadora Cuenca', '072888999'),
('1212121212001', 'Plastigama Corp', '042555666'),
('1313131313001', 'Válvulas y Más', '052444333'),
('1414141414001', 'Tuberías del Pacífico', '042999000'),
('1515151515001', 'Constructor Center', '022666777'),
('1616161616001', 'Soluciones de Agua', '022333222');

-- Material Padre (materiales)
INSERT INTO materiales (cantidad_actual, cantidad_minima, unidad_medida, tipo_material) VALUES 
(100, 20, 'Metros', 'Tuberia'),    -- ID 1
(50, 10, 'Unidad', 'Griferia'),   -- ID 2
(200, 50, 'Unidad', 'Soporteria'),-- ID 3
(15, 5, 'Unidad', 'Consumible'),  -- ID 4
(80, 15, 'Metros', 'Tuberia'),    -- ID 5
(40, 10, 'Unidad', 'Griferia'),   -- ID 6
(150, 30, 'Unidad', 'Soporteria'),-- ID 7
(10, 2, 'Unidad', 'Consumible'),  -- ID 8
(120, 25, 'Metros', 'Tuberia'),   -- ID 9
(30, 5, 'Unidad', 'Griferia');    -- ID 10

-- Subtipos (Especialización)
INSERT INTO tuberias_accesorios (id_material, es_tuberia, id_caracteristica) VALUES 
(1, true, 1), (5, true, 4), (9, true, 6);

INSERT INTO griferia (id_material, medida, descripcion, tipo) VALUES 
(2, 0.50, 'Llave de paso esfera', 'Bola'),
(6, 0.75, 'Grifo lavamanos lujo', 'Monomando'),
(10, 0.50, 'Ducha eléctrica', 'Calentamiento');

INSERT INTO soporteria (id_material, material, medida, tipo) VALUES 
(3, 'Acero Galv.', 20.00, 'Abrazadera U'),
(7, 'PVC', 110.00, 'Soporte Colgante');

INSERT INTO consumibles (id_material, descripcion) VALUES 
(4, 'Pegamento PVC 1/4 Galón'),
(8, 'Teflón Industrial');

-- Compras (Global)
INSERT INTO compra (id_usuario, costo_total) VALUES 
(1, 550.00), (1, 1200.00), (8, 300.00), (1, 450.00), (8, 800.00),
(1, 150.00), (8, 95.00), (1, 1000.00), (8, 250.00), (1, 600.00);

-- DETALLE COMPRA (Cumpliendo requerimiento específico)
-- Material 1: Tuberia PVC Presión 20mm
INSERT INTO detalle_compra (fecha_compra, precio_unitario, cantidad, id_compra, id_material) VALUES 
-- Mismo proveedor (1790001234001), fechas distintas pasadas, precios distintos
('2025-05-10', 2.50, 50, 1, 1), 
('2025-08-20', 2.75, 40, 2, 1), 
-- Distinto proveedor (1790009999001), precio distinto
('2025-11-15', 2.60, 30, 3, 1), 
-- Otros registros para completar 10
('2025-12-01', 15.00, 10, 4, 2),
('2025-12-05', 0.50, 100, 5, 3),
('2025-12-10', 8.00, 5, 6, 4),
('2026-01-05', 3.20, 60, 7, 5),
('2026-01-10', 25.00, 5, 8, 6),
('2026-01-12', 1.10, 50, 9, 7),
('2026-01-15', 4.50, 20, 10, 9);

-- Venta (Relación Proveedor - Compra)
INSERT INTO venta (ruc, id_compra) VALUES 
('1790001234001', 1), ('1790001234001', 2), ('1790009999001', 3),
('1790005678001', 4), ('0992223334001', 5), ('0102030405001', 6),
('1212121212001', 7), ('1313131313001', 8), ('1414141414001', 9),
('1515151515001', 10);

-- Obras (Proyectos) [cite: 20, 21]
INSERT INTO obra (id_obra, presupuesto_inicial, estado_obra, id_usuario) VALUES 
(101, 5000.00, true, 2),  (102, 12000.00, true, 3),
(103, 3500.00, false, 5), (104, 25000.00, true, 7),
(105, 8000.00, true, 9),  (106, 1500.00, false, 2),
(107, 9000.00, true, 3),  (108, 4500.00, true, 5),
(109, 30000.00, true, 7), (110, 2000.00, false, 9);

-- Bodegas
INSERT INTO bodega (direccion) VALUES 
('Av. Juan Tanca Marengo, Guayaquil'), ('Sector Calderón, Quito'),
('Parque Industrial, Cuenca'), ('Vía a la Costa, Guayaquil'),
('Sangolquí, Valle de los Chillos'), ('Manta, Zona Portuaria'),
('Ambato, Sector Centro'), ('Santo Domingo, Av. Quevedo'),
('Loja, Av. Universitaria'), ('Esmeraldas, Malecón');

-- Movimientos (RF 3.5)
INSERT INTO movimientos (id_movimiento, tipo_material) VALUES 
(1, 'Compra'), (2, 'Despacho'), (3, 'Retorno'), (4, 'Perdida'),
(5, 'Compra'), (6, 'Despacho'), (7, 'Compra'), (8, 'Perdida'),
(9, 'Despacho'), (10, 'Retorno');

-- Unidades (Lotes Stock - RF 3.5)
INSERT INTO unidad (id_material, fecha_entrada, fecha_vencimiento, estado_unidad) VALUES 
(1, '2025-05-15', NULL, true),         (1, '2025-08-25', NULL, true),
(4, '2025-12-15', '2026-12-15', true), (8, '2026-01-13', '2027-01-13', true),
(2, '2025-12-05', NULL, true),         (3, '2025-12-10', NULL, true),
(5, '2026-01-08', NULL, true),         (6, '2026-01-12', NULL, true),
(7, '2026-01-14', NULL, true),         (9, '2026-01-16', NULL, true);

-- Relación Unidad - Bodega
INSERT INTO r_unidad_bodega (id_unidad, id_bodega, esta_en_bodega) VALUES 
(1, 1, true), (2, 1, true), (3, 2, true), (4, 2, true), (5, 3, true),
(6, 4, true), (7, 1, true), (8, 5, true), (9, 6, true), (10, 1, true);

-- Detalles de Requerimiento (Materiales por Obra)
INSERT INTO detalle_requerimiento (id_obra, id_material, cantidad, fecha_actualizacion, fecha_anterior_actualizacion, cantidad_faltante) VALUES 
(101, 1, 100, '2026-01-15', '2026-01-01', 20),
(101, 3, 50, '2026-01-15', '2026-01-01', 10),
(102, 5, 80, '2026-01-10', '2026-01-01', 40),
(104, 9, 120, '2026-01-12', '2026-01-05', 100),
(105, 1, 30, '2026-01-18', '2026-01-10', 5),
(107, 7, 150, '2026-01-18', '2026-01-12', 20),
(108, 10, 20, '2026-01-17', '2026-01-10', 10),
(109, 1, 200, '2026-01-18', '2026-01-01', 150),
(102, 2, 15, '2026-01-15', '2026-01-10', 2),
(104, 6, 10, '2026-01-16', '2026-01-10', 1);

-- Detalles de Movimiento y su relación con unidades
INSERT INTO detalle_mov (cantidad, fecha, id_movimiento) VALUES 
(50, '2025-05-15', 1), (20, '2026-01-10', 2), (5, '2026-01-12', 3),
(2, '2026-01-14', 4), (30, '2025-11-20', 5), (15, '2026-01-16', 6),
(60, '2026-01-05', 7), (1, '2026-01-17', 8), (10, '2026-01-18', 9),
(3, '2026-01-18', 10);

INSERT INTO r_unidad_detalle_mov (id_unidad, id_detalle_mov) VALUES 
(1, 1), (1, 2), (1, 3), (3, 4), (2, 5), (5, 6), (7, 7), (8, 8), (9, 9), (10, 10);