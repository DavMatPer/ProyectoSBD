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
