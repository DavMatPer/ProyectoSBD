-- Crear triggers, procedures y views 
use proyecto_sbd;

-- Nuevo procedure
DELIMITER &

CREATE PROCEDURE sp_registrar_despacho(
    p_id_obra INT, 
    p_id_usuario INT, 
    p_id_material INT, 
    p_id_unidad INT, 
    p_cantidad INT
)
BEGIN
    -- Declaración de variables
    DECLARE v_id_movimiento INT; 
    DECLARE v_cantidad_actual INT;
    DECLARE v_estado_obra TINYINT(1);
    DECLARE v_id_detalle_mov INT;
    DECLARE v_contador INT DEFAULT 0;
    
    -- Obtener cantidad actual del material
    SELECT cantidad_actual INTO v_cantidad_actual
    FROM materiales
    WHERE id_material = p_id_material;
    
    -- Obtener estado de la obra
    SELECT estado_obra INTO v_estado_obra
    FROM obra
    WHERE id_obra = p_id_obra;
    
    -- Verificación 1: Obra activa
    IF v_estado_obra = 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'La obra está terminada, no se puede despachar';
    END IF;
    
    -- Verificación 2: Stock suficiente
    IF v_cantidad_actual < p_cantidad THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'No hay suficiente stock, no se puede despachar';
    END IF;
    
    -- Iniciar transacción
    START TRANSACTION;
    
    -- Registrar movimiento
    INSERT INTO movimientos (tipo_movimiento, fecha_movimiento) 
    VALUES ('Despacho', CURDATE());
    SELECT LAST_INSERT_ID() INTO v_id_movimiento;
    
    -- Registrar despacho
    INSERT INTO despacho (id_movimiento, id_usuario, id_obra) 
    VALUES (v_id_movimiento, p_id_usuario, p_id_obra);
    
    -- Registrar detalle del movimiento
    INSERT INTO detalle_mov (cantidad, fecha, id_movimiento) 
    VALUES (p_cantidad, CURDATE(), v_id_movimiento);
    SELECT LAST_INSERT_ID() INTO v_id_detalle_mov;
    
    -- Relacionar unidad con detalle (bucle para activar trigger p_cantidad veces)
    WHILE v_contador < p_cantidad DO
        INSERT INTO r_unidad_detalle_mov (id_unidad, id_detalle_mov) 
        VALUES (p_id_unidad, v_id_detalle_mov);
        SET v_contador = v_contador + 1;
    END WHILE;
    
    -- Actualizar requerimiento de la obra
    UPDATE detalle_requerimiento
    SET cantidad_faltante = cantidad_faltante - p_cantidad
    WHERE id_obra = p_id_obra AND id_material = p_id_material;
    
    -- Confirmar transacción
    COMMIT;
    
END &

DELIMITER ;

-- ====================
-- Views
-- --------------------

-- -----------------
-- vista comparativa de precios y proveedores:
-- Muestra todos los productos ordenados por fecha d comprados y sus precios
-- para indicar cuales son los proveedores más económicos en las ultimas compras realizadas
-- -----------------

CREATE OR REPLACE VIEW v_comparativa_precios AS
SELECT 
    m.id_material,
    -- Construcción del nombre según el tipo de material
    CASE 
        WHEN m.tipo_material = 'Tuberia' THEN 
            CONCAT(f.material, ' - Medida: ', caract.medida)
        WHEN m.tipo_material = 'Soporteria' THEN 
            CONCAT(s.tipo, ' ', s.medida, ' ', s.material)
        WHEN m.tipo_material = 'Griferia' THEN 
            CONCAT(g.tipo, ' ', g.descripcion, ' ', g.medida)
        WHEN m.tipo_material = 'Consumible' THEN 
            CONCAT(con.descripcion,' ',  con.medida,  ' ', um.nombre_unidad)
        ELSE 'Sin Nombre'
    END AS nombre_material,
    m.tipo_material,
    p.nombre_empresa AS proveedor,
    p.numero_contacto,
    dc.precio_unitario,
    c.fecha_compra
FROM materiales m
JOIN unidades_medida um ON m.id_unidad_medida = um.id_unidad_medida
JOIN detalle_compra dc ON m.id_material = dc.id_material
JOIN compra c ON dc.id_compra = c.id_compra
JOIN proveedor p ON c.ruc = p.ruc
-- Joins para obtener detalles específicos del nombre
LEFT JOIN tuberias_accesorios ta ON m.id_material = ta.id_material
LEFT JOIN caracteristicas caract ON ta.id_caracteristica = caract.id_caracteristica
LEFT JOIN familia f ON caract.id_familia = f.id_familia
LEFT JOIN soporteria s ON m.id_material = s.id_material
LEFT JOIN griferia g ON m.id_material = g.id_material
LEFT JOIN consumibles con ON m.id_material = con.id_material
ORDER BY 
    m.id_material ASC,        -- Organiza por material
    dc.precio_unitario ASC,   -- Del más barato al más caro
    c.fecha_compra DESC;      -- De la fecha más actual a la más antigua
    
-- Para revisar ese reporte. Se utiliza la vista y condicionandola para un material en especifico
Select * from v_comparativa_precios where id_material = 1;

-- ----------------
-- vista para realizar reporte detallado de obra. 
-- muestra los materiales que requiere la obra y si faltan o no.
-- tambien dice si la obra ya está terminada o no
-- ----------------
CREATE OR REPLACE VIEW v_reporte_requerimiento_obra AS
SELECT 
    o.id_obra AS obra_destino,
    m.id_material,
    -- Lógica de construcción de nombre por tipo de material
    CASE 
        WHEN m.tipo_material = 'Tuberia' THEN 
            CONCAT(f.material, ' - Medida: ', caract.medida)
        WHEN m.tipo_material = 'Soporteria' THEN 
            CONCAT(s.tipo, ' ', s.medida, ' ', s.material)
        WHEN m.tipo_material = 'Griferia' THEN 
            CONCAT(g.tipo, ' ', g.descripcion, ' ', g.medida)
        WHEN m.tipo_material = 'Consumible' THEN 
            CONCAT(con.descripcion,' ',  con.medida,  ' ', um.nombre_unidad) 
        ELSE 'Material sin clasificar'
    END AS nombre_especifico,
    m.tipo_material,
    dr.cantidad AS cantidad_pedida,
    dr.cantidad_faltante,
    CASE 
        WHEN o.estado_obra = 1 THEN 'Terminada' 
        ELSE 'En Curso' 
    END AS estado_obra
FROM detalle_requerimiento dr
JOIN obra o ON dr.id_obra = o.id_obra
JOIN materiales m ON dr.id_material = m.id_material
JOIN unidades_medida um ON um.id_unidad_medida = m.id_unidad_medida 
-- Joins con las especializaciones para obtener los atributos específicos
LEFT JOIN tuberias_accesorios ta ON m.id_material = ta.id_material
LEFT JOIN caracteristicas caract ON ta.id_caracteristica = caract.id_caracteristica
LEFT JOIN familia f ON caract.id_familia = f.id_familia
LEFT JOIN soporteria s ON m.id_material = s.id_material
LEFT JOIN griferia g ON m.id_material = g.id_material
LEFT JOIN consumibles con ON m.id_material = con.id_material;

-- para realizar el reporte se  puede hacer desde obra
select * from v_reporte_requerimiento_obra where obra_destino = 1;

-- también se puede buscar todos las obras en curso que necesitan cierto material
select * from v_reporte_requerimiento_obra where (id_material = 1 OR id_material = 3) AND estado_obra like 'En Curso';
    -- reporte uno 
-- ====================

-- ==========================================================
-- TRIGGER: Actualización automática de stock (en materiales)
-- Descripción: Actualiza cantidad_actual en materiales
--              según el tipo de movimiento registrado
-- ==========================================================

DELIMITER &
CREATE TRIGGER tg_movimiento_almacen 
AFTER INSERT 
ON r_unidad_detalle_mov
FOR EACH ROW
BEGIN
    -- Declaración de variables
    DECLARE v_id_material INT;
    DECLARE v_tipo_movimiento VARCHAR(10);
    
    -- Obtener el id_material desde la unidad
    SELECT id_material INTO v_id_material
    FROM unidad 
    WHERE id_unidad = NEW.id_unidad;
    
    -- Obtener el tipo de movimiento
    SELECT tipo_movimiento INTO v_tipo_movimiento
    FROM movimientos
    JOIN detalle_mov ON movimientos.id_movimiento = detalle_mov.id_movimiento
    WHERE id_detalle_mov = NEW.id_detalle_mov;
    
    -- Lógica de actualización de stock
    IF v_tipo_movimiento = 'Recepcion' OR v_tipo_movimiento = 'Retorno' THEN
        UPDATE materiales
        SET cantidad_actual = cantidad_actual + 1
        WHERE id_material = v_id_material;
    ELSEIF v_tipo_movimiento = 'Perdida' OR v_tipo_movimiento = 'Despacho' THEN
        UPDATE materiales
        SET cantidad_actual = cantidad_actual - 1
        WHERE id_material = v_id_material;
    END IF;
    
END &

DELIMITER ;


-- ======================================================
-- PROCEDURE: Registro de despacho de materiales
-- Descripción: Registra un despacho completo con validaciones
--              y actualiza el stock e inventario
-- ======================================================

DELIMITER &

CREATE PROCEDURE sp_registrar_despacho(
    p_id_obra INT, 
    p_id_usuario INT, 
    p_id_material INT, 
    p_id_unidad INT, 
    p_cantidad INT
)
BEGIN
    -- Declaración de variables
    DECLARE v_id_movimiento INT; 
    DECLARE v_cantidad_actual INT;
    DECLARE v_estado_obra TINYINT(1);
    DECLARE v_id_detalle_mov INT;
    
    -- Obtener cantidad actual del material
    SELECT cantidad_actual INTO v_cantidad_actual
    FROM materiales
    WHERE id_material = p_id_material;
    
    -- Obtener estado de la obra
    SELECT estado_obra INTO v_estado_obra
    FROM obra
    WHERE id_obra = p_id_obra;
    
    -- Verificación 1: Obra activa
    IF v_estado_obra = 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'La obra está terminada, no se puede despachar';
    END IF;
    
    -- Verificación 2: Stock suficiente
    IF v_cantidad_actual < p_cantidad THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'No hay suficiente stock, no se puede despachar';
    END IF;
    
    -- Iniciar transacción
    START TRANSACTION;
    
    -- Registrar movimiento
    INSERT INTO movimientos (tipo_movimiento, fecha_movimiento) 
    VALUES ('Despacho', CURDATE());
    SELECT LAST_INSERT_ID() INTO v_id_movimiento;
    
    -- Registrar despacho
    INSERT INTO despacho (id_movimiento, id_usuario, id_obra) 
    VALUES (v_id_movimiento, p_id_usuario, p_id_obra);
    
    -- Registrar detalle del movimiento
    INSERT INTO detalle_mov (cantidad, fecha, id_movimiento) 
    VALUES (p_cantidad, CURDATE(), v_id_movimiento);
    SELECT LAST_INSERT_ID() INTO v_id_detalle_mov;
    
    -- Relacionar unidad con detalle (activa el trigger)
    INSERT INTO r_unidad_detalle_mov (id_unidad, id_detalle_mov) 
    VALUES (p_id_unidad, v_id_detalle_mov);
    
    -- Actualizar requerimiento de la obra
    UPDATE detalle_requerimiento
    SET cantidad_faltante = cantidad_faltante - p_cantidad
    WHERE id_obra = p_id_obra AND id_material = p_id_material;
    
    -- Confirmar transacción
    COMMIT;
    
END &

DELIMITER ;


-- ===========================
-- Consultas significativas
-- ===========================

-- Costo Total  de la obra:
-- Muestra la obra y el costo de la obra actual. También indica si la obra esta finalizada.
-- Es util para verificar si la obra dio ganancias o pérdidad

SELECT 
    o.id_obra,
    u.nombre AS jefe_obra,
    o.presupuesto_inicial,
    -- COALESCE convierte el NULL en 0 para obras sin despachos
    COALESCE(SUM(dm.cantidad * dc.precio_unitario), 0) AS total_invertido,
    CASE 
        WHEN o.estado_obra = 1 THEN 'Terminada'
        ELSE 'En Curso'
    END AS estado_actual
FROM obra o
JOIN usuario u ON o.id_usuario = u.id_usuario
LEFT JOIN despacho d ON o.id_obra = d.id_obra
LEFT JOIN movimientos m ON d.id_movimiento = m.id_movimiento
LEFT JOIN detalle_mov dm ON m.id_movimiento = dm.id_movimiento
LEFT JOIN r_unidad_detalle_mov rudm ON dm.id_detalle_mov = rudm.id_detalle_mov
LEFT JOIN unidad un ON rudm.id_unidad = un.id_unidad
LEFT JOIN materiales mat ON un.id_material = mat.id_material
LEFT JOIN (
    SELECT id_material, precio_unitario 
    FROM detalle_compra 
    WHERE id_detalle_compra IN (
        SELECT MAX(id_detalle_compra) 
        FROM detalle_compra 
        GROUP BY id_material
    )
) dc ON mat.id_material = dc.id_material
GROUP BY o.id_obra, u.nombre, o.presupuesto_inicial, o.estado_obra;

-- NIvel de utilización del presupuesto:
-- Ayuda a que el jefe de obra visualice cuanto dinero queda 
SELECT 
    o.id_obra,
    o.presupuesto_inicial,
    ROUND(IFNULL(SUM(dm.cantidad * dc.precio_unitario), 0), 2) AS gasto_actual,
    ROUND((IFNULL(SUM(dm.cantidad * dc.precio_unitario), 0) / o.presupuesto_inicial) * 100, 2) AS porcentaje_utilizacion
FROM obra o
LEFT JOIN despacho d ON o.id_obra = d.id_obra
LEFT JOIN movimientos m ON d.id_movimiento = m.id_movimiento
LEFT JOIN detalle_mov dm ON m.id_movimiento = dm.id_movimiento
LEFT JOIN r_unidad_detalle_mov rudm ON dm.id_detalle_mov = rudm.id_detalle_mov
LEFT JOIN unidad un ON rudm.id_unidad = un.id_unidad
LEFT JOIN (
    SELECT id_material, AVG(precio_unitario) as precio_unitario 
    FROM detalle_compra 
    GROUP BY id_material
) dc ON un.id_material = dc.id_material
GROUP BY o.id_obra;

