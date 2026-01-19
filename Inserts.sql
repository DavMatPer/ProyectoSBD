USE Proyecto_SBD;

-- 1. UNIDADES DE MEDIDA
INSERT INTO unidades_medida (nombre_unidad) VALUES 
('Metros'), ('Unidad'), ('Galon'), ('Pulgadas'), ('Milimetros'), 
('Litros'), ('Rollos'), ('Kilos'), ('Paquete'), ('Caja');

-- 2. FAMILIAS
INSERT INTO familia (material, uso) VALUES 
('PVC Presion', 'Agua Potable'), ('PVC Desague', 'Alcantarillado'),
('Cobre', 'Agua Caliente'), ('PPR', 'Termofusion'),
('Bronce', 'Valvulas'), ('Hierro Galv.', 'Estructural'),
('ABS', 'Ventilacion'), ('PEAD', 'Riego'),
('Acero Inox', 'Griferia Lujo'), ('Caucho', 'Empaques');

-- 3. CARACTERISTICAS
INSERT INTO caracteristicas (id_familia, medida) VALUES 
(1, 20.00), (1, 25.00), (1, 32.00), 
(2, 50.00), (2, 110.00), (3, 15.00), 
(3, 22.00), (4, 20.00), (4, 25.00), (5, 0.50);

-- 4. MATERIALES (10 elementos)
-- id_unidad_medida: 1=Metros, 2=Unidad, 3=Galon
INSERT INTO materiales (cantidad_actual, cantidad_minima, id_unidad_medida, tipo_material) VALUES 
(100, 20, 1, 'Tuberia'),    -- ID 1 (Para prueba de precios)
(50, 10, 2, 'Griferia'),    -- ID 2
(200, 50, 2, 'Soporteria'), -- ID 3
(15, 5, 3, 'Consumible'),   -- ID 4
(80, 15, 1, 'Tuberia'),     -- ID 5
(40, 10, 2, 'Griferia'),    -- ID 6
(150, 30, 2, 'Soporteria'), -- ID 7
(10, 2, 3, 'Consumible'),   -- ID 8
(120, 25, 1, 'Tuberia'),    -- ID 9
(30, 5, 2, 'Griferia');     -- ID 10

-- 5. ESPECIALIZACIONES (Sub-tablas)
INSERT INTO tuberias_accesorios (id_material, es_tuberia, id_caracteristica) VALUES 
(1, true, 1), (5, true, 4), (9, true, 6);

INSERT INTO griferia (id_material, medida, descripcion, tipo) VALUES 
(2, 0.50, 'Llave de paso esfera', 'Bola'), 
(6, 0.75, 'Grifo lavamanos lujo', 'Monomando'), 
(10, 0.50, 'Ducha electrica', 'Calentamiento');

INSERT INTO soporteria (id_material, material, medida, tipo) VALUES 
(3, 'Acero Galv.', 20.00, 'Abrazadera U'), 
(7, 'PVC', 110.00, 'Soporte Colgante');

INSERT INTO consumibles (id_material, descripcion, medida) VALUES 
(4, 'Pegamento PVC Azul', 0.25), 
(8, 'Teflon Industrial', 0.50);

-- 6. PROVEEDORES
INSERT INTO proveedor (ruc, nombre_empresa, numero_contacto) VALUES 
('1790000000001', 'MegaHierro S.A.', '099000001'), ('1790000000002', 'Ferreteria El Especialista', '099000002'),
('1790000000003', 'HidroStock S.A.', '099000003'), ('1790000000004', 'Suministros Hidraulicos', '099000004'),
('1790000000005', 'Importadora Cuenca', '099000005'), ('1790000000006', 'Plastigama Corp', '099000006'),
('1790000000007', 'Valvulas y Mas', '099000007'), ('1790000000008', 'Tuberias Pacifico', '099000008'),
('1790000000009', 'Constructor Center', '099000009'), ('1790000000010', 'Soluciones Agua', '099000010');

-- 7. USUARIOS
INSERT INTO usuario (nombre, telefono, correo, ocupacion) VALUES 
('Juan Perez', '099123450', 'jperez@mphidros.com', 'Admin Almacen'),
('Maria Garcia', '099123451', 'mgarcia@mphidros.com', 'Jefe de Proyecto'),
('Carlos Ruiz', '099123452', 'cruiz@mphidros.com', 'Jefe de Obra'),
('Ana Belen', '099123453', 'abelen@mphidros.com', 'Admin Sistema'),
('Luis Mora', '099123454', 'lmora@mphidros.com', 'Jefe de Obra'),
('Sofia Lara', '099123455', 'slara@mphidros.com', 'Jefe de Obra'),
('Diego Sosa', '099123456', 'dsosa@mphidros.com', 'Asistente'),
('Elena Paz', '099123457', 'epaz@mphidros.com', 'Admin Almacen'),
('Roberto Sol', '099123458', 'rsol@mphidros.com', 'Sistemas'),
('Lucia Mendez', '099123459', 'lmendez@mphidros.com', 'Jefe de Proyecto');

-- 8. COMPRAS (Cabecera Asociativa)
-- Se incluyen fechas pasadas para el Material 1
INSERT INTO compra (id_usuario, ruc, fecha_compra, costo_total) VALUES 
(1, '1790000000001', '2025-05-15', 250.00), -- Compra 1: MegaHierro
(1, '1790000000001', '2025-08-20', 300.00), -- Compra 2: MegaHierro (Mismo Prov)
(1, '1790000000002', '2025-11-10', 280.00), -- Compra 3: El Especialista (Otro Prov)
(8, '1790000000003', '2026-01-05', 450.00), (1, '1790000000004', '2026-01-08', 500.00),
(8, '1790000000005', '2026-01-10', 120.00), (1, '1790000000006', '2026-01-12', 1500.00),
(8, '1790000000007', '2026-01-14', 90.00),  (1, '1790000000008', '2026-01-15', 800.00),
(8, '1790000000009', '2026-01-16', 350.00);

-- 9. DETALLE COMPRA
-- Material ID 1 con 3 precios diferentes
INSERT INTO detalle_compra (precio_unitario, cantidad, id_compra, id_material) VALUES 
(2.50, 100, 1, 1), -- Mat 1 (Precio 2.50)
(2.75, 109, 2, 1), -- Mat 1 (Precio 2.75)
(2.60, 107, 3, 1), -- Mat 1 (Precio 2.60)
(12.00, 10, 4, 2), (0.45, 1000, 5, 3), (7.50, 5, 6, 4),
(3.20, 200, 7, 5), (25.00, 4, 8, 6), (1.15, 150, 9, 7), (4.80, 20, 10, 9);

-- 10. OBRAS
INSERT INTO obra (presupuesto_inicial, estado_obra, id_usuario) VALUES 
(5000.00, false, 2), (12000.00, false, 3), (3500.00, true, 5), 
(25000.00, false, 6), (8000.00, false, 10), (1500.00, true, 2),
(9000.00, false, 3), (4500.00, false, 5), (30000.00, false, 6), (2000.00, true, 10);

-- 11. DETALLE REQUERIMIENTO
INSERT INTO detalle_requerimiento (id_obra, id_material, cantidad, fecha_actualizacion, fecha_anterior_actualizacion, cantidad_faltante) VALUES 
(1, 1, 100, '2026-01-18', '2026-01-01', 50), (2, 5, 80, '2026-01-15', '2026-01-01', 20),
(4, 9, 200, '2026-01-17', '2026-01-05', 150), (5, 2, 15, '2026-01-18', '2026-01-10', 5),
(7, 7, 100, '2026-01-18', '2026-01-12', 30), (8, 10, 10, '2026-01-18', '2026-01-10', 0),
(9, 1, 500, '2026-01-18', '2026-01-01', 400), (10, 4, 5, '2026-01-18', '2026-01-15', 2),
(2, 6, 10, '2026-01-18', '2026-01-10', 1), (1, 3, 50, '2026-01-18', '2026-01-01', 0);

-- 12. MOVIMIENTOS
INSERT INTO movimientos (tipo_movimiento, fecha_movimiento) VALUES 
('Recepcion', '2025-05-16'), ('Despacho', '2026-01-10'), ('Retorno', '2026-01-12'),
('Perdida', '2026-01-14'), ('Recepcion', '2025-08-22'), ('Despacho', '2026-01-15'),
('Retorno', '2026-01-16'), ('Perdida', '2026-01-17'), ('Recepcion', '2026-01-18'), ('Despacho', '2026-01-18');

-- 13. RECEPCIÓN, DESPACHO, PERDIDA, RETORNO
INSERT INTO recepcion (id_movimiento, id_compra, id_usuario) VALUES (1, 1, 1), (5, 2, 1), (9, 10, 8);
INSERT INTO despacho (id_movimiento, id_usuario, id_obra) VALUES (2, 3, 1), (6, 5, 2), (10, 6, 4);
INSERT INTO perdida (id_movimiento, reporte, id_usuario) VALUES (4, 'Tubo roto por impacto', 3), (8, 'Codo extraviado', 5);
INSERT INTO retorno (id_movimiento, id_usuario, id_obra) VALUES (3, 3, 1), (7, 5, 2);

-- 14. BODEGAS
INSERT INTO bodega (direccion) VALUES 
('Almacen Central - Av. Tanca Marengo'), ('Bodega Sur - Sector Guasmo'),
('Sucursal Quito - Pifo'), ('Sucursal Cuenca - Parque Industrial'),
('Bodega Temporal - Obra Samborondon'), ('Almacen 02 - Daule'),
('Bodega Materiales Pesados - Duran'), ('Sucursal Manta'),
('Bodega Norte - Pascuales'), ('Almacen 03 - Via a la Costa');

-- 15. UNIDAD (Lotes de Stock)
INSERT INTO unidad (id_material, fecha_entrada, fecha_vencimiento, estado_unidad) VALUES 
(1, '2025-05-16', NULL, true), (1, '2025-08-22', NULL, true), (4, '2026-01-10', '2027-01-10', true),
(8, '2026-01-12', '2027-01-12', true), (2, '2026-01-05', NULL, true), (3, '2026-01-08', NULL, true),
(5, '2026-01-12', NULL, true), (6, '2026-01-14', NULL, true), (7, '2026-01-15', NULL, true), (9, '2026-01-18', NULL, true);

-- 16. R_UNIDAD_BODEGA
INSERT INTO r_unidad_bodega (id_unidad, id_bodega, esta_en_bodega) VALUES 
(1, 1, true), (2, 1, true), (3, 2, true), (4, 3, true), (5, 4, true),
(6, 5, true), (7, 1, true), (8, 6, true), (9, 7, true), (10, 8, true);

-- 17. DETALLE_MOV
INSERT INTO detalle_mov (cantidad, fecha, id_movimiento) VALUES 
(100, '2025-05-16', 1), (50, '2026-01-10', 2), (10, '2026-01-12', 3),
(2, '2026-01-14', 4), (109, '2025-08-22', 5), (60, '2026-01-15', 6),
(5, '2026-01-16', 7), (1, '2026-01-17', 8), (20, '2026-01-18', 9), (15, '2026-01-18', 10);

-- 18. R_UNIDAD_DETALLE_MOV
INSERT INTO r_unidad_detalle_mov (id_unidad, id_detalle_mov) VALUES 
(1, 1), (1, 2), (2, 3), (3, 4), (2, 5), (5, 6), (7, 7), (8, 8), (9, 9), (10, 10);