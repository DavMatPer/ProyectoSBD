-- Crear triggers, procedures y views 
use proyecto_sbd;

-- ====================
-- Views
-- --------------------
	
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
