import pool from "../database.js";

// Devuelve habitaciones disponibles según filtros.
// Filtros soportados: destino (ciudad/provincia/nombre hotel), fecha_ingreso, fecha_salida, camas (cantidad_camas), capacidad, servicios.
export const buscarDisponibles = async ({ destino, fecha_ingreso, fecha_salida, camas, capacidad, servicios }) => {
    const condiciones = [];
    const valores = [];
    let i = 1;

    if (destino) {
        // Normaliza las vocales acentuadas sin depender de una extensión de PostgreSQL.
        condiciones.push(`(
            translate(lower(h.nombre), 'áàäâãéèëêíìïîóòöôõúùüûñç', 'aaaaaeeeeiiiiooooouuuunc')
                ILIKE translate(lower($${i}), 'áàäâãéèëêíìïîóòöôõúùüûñç', 'aaaaaeeeeiiiiooooouuuunc')
            OR translate(lower(h.ciudad), 'áàäâãéèëêíìïîóòöôõúùüûñç', 'aaaaaeeeeiiiiooooouuuunc')
                ILIKE translate(lower($${i}), 'áàäâãéèëêíìïîóòöôõúùüûñç', 'aaaaaeeeeiiiiooooouuuunc')
            OR translate(lower(h.provincia), 'áàäâãéèëêíìïîóòöôõúùüûñç', 'aaaaaeeeeiiiiooooouuuunc')
                ILIKE translate(lower($${i}), 'áàäâãéèëêíìïîóòöôõúùüûñç', 'aaaaaeeeeiiiiooooouuuunc')
        )`);
        valores.push(`%${destino}%`);
        i++;
    }

    if (capacidad) {
        condiciones.push(`ha.capacidad >= $${i}`);
        valores.push(Number(capacidad));
        i++;
    }

    if (camas) {
        condiciones.push(`ha.cantidad_camas >= $${i}`);
        valores.push(Number(camas));
        i++;
    }

if (servicios?.length) {
    for (const servicio of servicios) {
        condiciones.push(`(
            translate(lower(COALESCE(ha.servicios, '')), 'áàäâãéèëêíìïîóòöôõúùüûñç', 'aaaaaeeeeiiiiooooouuuunc')
                LIKE '%' || $${i} || '%'
            OR
            translate(lower(COALESCE(h.servicios, '')), 'áàäâãéèëêíìïîóòöôõúùüûñç', 'aaaaaeeeeiiiiooooouuuunc')
                LIKE '%' || $${i} || '%'
            OR
            translate(lower(COALESCE(ha.descripcion, '')), 'áàäãéèëêíìïîóòöôõúùüûñç', 'aaaaaeeeeiiiiooooouuuunc')
                LIKE '%' || $${i} || '%'
            OR
            translate(lower(COALESCE(h.descripcion, '')), 'áàäãéèëêíìïîóòöôõúùûñç', 'aaaaaeeeeiiiiooooouuuunc')
                LIKE '%' || $${i} || '%'
        )`);

        valores.push(servicio);
        i++;
    }
}

    // Disponibilidad por fechas: no debe existir una reserva activa que se solape.
    // Solapamiento: reserva.fecha_ingreso < fecha_salida_buscada AND reserva.fecha_salida > fecha_ingreso_buscada
    if (fecha_ingreso && fecha_salida) {
        condiciones.push(`NOT EXISTS (
            SELECT 1 FROM reservas r
            WHERE r.id_habitacion = ha.id_habitacion
              AND r.estado <> 'cancelada'
              AND r.fecha_ingreso < $${i + 1}
              AND r.fecha_salida > $${i}
        )`);
        valores.push(fecha_ingreso, fecha_salida);
        i += 2;
    }

    const where = condiciones.length ? `WHERE ${condiciones.join(" AND ")}` : "";

    const consulta = `
        SELECT
            ha.id_habitacion,
            ha.id_hotel,
            ha.numero,
            ha.capacidad,
            ha.cantidad_camas,
            ha.tipo_cama,
            ha.desayuno_incluido,
            ha.precio_noche,
            ha.descripcion AS descripcion_habitacion,
            ha.servicios AS servicios_habitacion,
            h.nombre AS hotel,
            h.ciudad,
            h.provincia,
            h.direccion,
            h.categoria,
            h.foto_url,
            h.descripcion AS descripcion_hotel,
            h.servicios AS servicios_hotel
        FROM habitaciones ha
        JOIN hoteles h ON h.id_hotel = ha.id_hotel
        ${where}
        ORDER BY h.nombre, ha.numero
    `;

    const resultado = await pool.query(consulta, valores);
    return resultado.rows;
};
