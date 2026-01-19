USE Proyecto_SBD;
DELIMITER //

CREATE PROCEDURE sp_actualizar_requerimiento_por_material(
    IN p_id_material INT,
    IN p_nueva_cantidad INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

        
        UPDATE detalle_requerimiento
        SET 
            fecha_anterior_actualizacion = fecha_actualizacion,
            fecha_actualizacion = CURDATE(),
            cantidad = p_nueva_cantidad,
            cantidad_faltante = p_nueva_cantidad
        WHERE id_material = p_id_material;

    COMMIT;
END //

DELIMITER ;
