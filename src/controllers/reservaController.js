import pool from "../database.js";

//Funcion que consulta las reservas de un usuario en la base de datos
export const obtenerReservas = async (req, res) => {
    const usuarioId = Number(req.query.id_usuario);

    if (!Number.isInteger(usuarioId) || usuarioId <= 0) {
        return res.status(400).json({
            error: "El id_usuario no es válido"
        });
    }

    //Consulta las reservas con los datos del usuario
    try {
        const resultado = await pool.query(
            `SELECT
                id_reserva,
                id_usuario,
                id_habitacion,
                fecha_ingreso,
                fecha_salida,
                fecha_reservacion,
                cantidad_huespedes,
                precio_total,
                estado,
                created_at
             FROM reservas
             WHERE id_usuario = $1
             ORDER BY fecha_ingreso DESC, id_reserva DESC`,
            [usuarioId]
        );

        return res.json({
            reservas: resultado.rows
        });
    } catch (error) {
        console.error(error);
        return res.status(500).json({
            error: "error al obtener las reservas"
        });
    }
};

export const crearReserva = async (req, res) => {
    const {
        id_usuario,
        id_habitacion,
        fecha_ingreso,
        fecha_salida,
        cantidad_huespedes
    } = req.body;

    const usuarioId = Number(id_usuario);
    const habitacionId = Number(id_habitacion);
    const cantidadHuespedes = Number(cantidad_huespedes);

    //verifica que los datos sean validos
    if (
        !Number.isInteger(usuarioId) || usuarioId <= 0 ||
        !Number.isInteger(habitacionId) || habitacionId <= 0 ||
        !Number.isInteger(cantidadHuespedes) || cantidadHuespedes <= 0 ||
        !fecha_ingreso ||
        !fecha_salida ||
        fecha_salida <= fecha_ingreso
    ) {
        return res.status(400).json({
            error: "Los datos de la reserva no son válidos"
        });
    }

    try {
        const habitacion = await pool.query(
            `SELECT capacidad, precio_noche
             FROM habitaciones
             WHERE id_habitacion = $1`,
            [habitacionId]
        );

        if (habitacion.rows.length === 0) {
            return res.status(404).json({
                error: "La habitación no existe"
            });
        }

        if (cantidadHuespedes > habitacion.rows[0].capacidad) {
            return res.status(400).json({
                error: "La habitación no tiene capacidad suficiente"
            });
        }

        const reservaExistente = await pool.query(
            `SELECT 1
             FROM reservas
             WHERE id_habitacion = $1
               AND estado <> 'cancelada'
               AND fecha_ingreso < $3::date
               AND fecha_salida > $2::date
             LIMIT 1`,
            [habitacionId, fecha_ingreso, fecha_salida]
        );

        if (reservaExistente.rows.length > 0) {
            return res.status(409).json({
                error: "La habitación ya está reservada en esas fechas"
            });
        }

        const resultado = await pool.query(
            `INSERT INTO reservas (
                id_usuario,
                id_habitacion,
                fecha_ingreso,
                fecha_salida,
                cantidad_huespedes,
                precio_total,
                estado
            )
            VALUES (
                $1, $2, $3, $4, $5,
                $6::numeric * ($4::date - $3::date),
                'confirmada'
            )
            RETURNING *`,
            [
                usuarioId,
                habitacionId,
                fecha_ingreso,
                fecha_salida,
                cantidadHuespedes,
                habitacion.rows[0].precio_noche
            ]
        );

        return res.status(201).json({
            mensaje: "Reserva creada correctamente",
            reserva: resultado.rows[0]
        });
    } catch (error) {
        if (error.code === "23P01") {
            return res.status(409).json({
                error: "La habitación ya está reservada en esas fechas"
            });
        }

        console.error(error);
        return res.status(500).json({
            error: "Error al crear la reserva"
        });
    }
};
