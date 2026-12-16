import pool from "../database.js";
import {
    enviarCorreoReservaCreada,
    enviarCorreoReservaCancelada
} from "../services/mailService.js";

const METODOS_PAGO_VALIDOS = new Set(["tarjeta", "transferencia", "alojamiento"]);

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
                metodo_pago,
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
        cantidad_huespedes,
        metodo_pago
    } = req.body;

    const usuarioId = Number(id_usuario);
    const habitacionId = Number(id_habitacion);
    const cantidadHuespedes = Number(cantidad_huespedes);
    const metodoPago = typeof metodo_pago === "string" ? metodo_pago.trim() : "";

    if (usuarioId !== Number(req.id_usuario)) {
        return res.status(403).json({
            error: "No puedes crear reservas para otro usuario"
        });
    }

    //verifica que los datos sean validos
    if (
        !Number.isInteger(usuarioId) || usuarioId <= 0 ||
        !Number.isInteger(habitacionId) || habitacionId <= 0 ||
        !Number.isInteger(cantidadHuespedes) || cantidadHuespedes <= 0 ||
        !METODOS_PAGO_VALIDOS.has(metodoPago) ||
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
                metodo_pago,
                estado
            )
            VALUES (
                $1, $2, $3, $4, $5,
                $6::numeric * ($4::date - $3::date),
                $7,
                'confirmada'
            )
            RETURNING *`,
            [
                usuarioId,
                habitacionId,
                fecha_ingreso,
                fecha_salida,
                cantidadHuespedes,
                habitacion.rows[0].precio_noche,
                metodoPago
            ]
        );

        const detalles = await pool.query(
            `SELECT
                u.nombre,
                u.email,
                h.numero,
                ho.nombre AS hotel
             FROM reservas r
             JOIN usuarios u ON u.id_usuario = r.id_usuario
             JOIN habitaciones h ON h.id_habitacion = r.id_habitacion
             JOIN hoteles ho ON ho.id_hotel = h.id_hotel
             WHERE r.id_reserva = $1`,
            [resultado.rows[0].id_reserva]
        );

        if (detalles.rows.length > 0) {
            const reserva = resultado.rows[0];
            const datoUsuario = detalles.rows[0];

            try {
                await enviarCorreoReservaCreada({
                    nombre: datoUsuario.nombre,
                    email: datoUsuario.email,
                    idReserva: reserva.id_reserva,
                    hotel: datoUsuario.hotel,
                    habitacion: datoUsuario.numero,
                    fechaIngreso: reserva.fecha_ingreso,
                    fechaSalida: reserva.fecha_salida,
                    cantidadHuespedes: reserva.cantidad_huespedes,
                    precioTotal: reserva.precio_total,
                    metodoPago: reserva.metodo_pago
                });
            } catch (mailError) {
                console.error("Reserva creada, pero no se pudo enviar el correo:", mailError);
            }
        }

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
export const cancelarReserva = async (req, res) => {
    const idReserva = Number(req.params.id_reserva);
    const usuarioId = Number(req.id_usuario);

    if (!Number.isInteger(idReserva) || idReserva <= 0) {
        return res.status(400).json({ error: "El id de reserva no es válido" });
    }

    if (!Number.isInteger(usuarioId) || usuarioId <= 0) {
        return res.status(401).json({ error: "El usuario no está autenticado" });
    }

    try {
        const resultado = await pool.query(
            `UPDATE reservas
             SET estado = 'cancelada'
             WHERE id_reserva = $1
               AND id_usuario = $2
               AND estado = 'confirmada'
               AND fecha_ingreso > CURRENT_DATE
             RETURNING id_reserva`,
            [idReserva, usuarioId]
        );

        if (resultado.rows.length === 0) {
            const existente = await pool.query(
                `SELECT id_reserva
                 FROM reservas
                 WHERE id_reserva = $1 AND id_usuario = $2`,
                [idReserva, usuarioId]
            );

            if (existente.rows.length === 0) {
                return res.status(404).json({ error: "No se encontró la reserva" });
            }

            return res.status(409).json({
                error: "Solo se pueden cancelar reservas confirmadas cuya fecha de ingreso aún no llegó"
            });
        }

        const detalles = await pool.query(
            `SELECT
                u.nombre,
                u.email,
                h.numero,
                ho.nombre AS hotel,
                r.fecha_ingreso,
                r.fecha_salida
             FROM reservas r
             JOIN usuarios u ON u.id_usuario = r.id_usuario
             JOIN habitaciones h ON h.id_habitacion = r.id_habitacion
             JOIN hoteles ho ON ho.id_hotel = h.id_hotel
             WHERE r.id_reserva = $1`,
            [idReserva]
        );

        if (detalles.rows.length > 0) {
            const reserva = detalles.rows[0];

            try {
                await enviarCorreoReservaCancelada({
                    nombre: reserva.nombre,
                    email: reserva.email,
                    idReserva,
                    hotel: reserva.hotel,
                    habitacion: reserva.numero,
                    fechaIngreso: reserva.fecha_ingreso,
                    fechaSalida: reserva.fecha_salida
                });
            } catch (mailError) {
                console.error("Reserva cancelada, pero no se pudo enviar el correo:", mailError);
            }
        }

        return res.json({ mensaje: "Reserva cancelada correctamente" });
    } catch (error) {
        console.error(error);
        return res.status(500).json({ error: "No se pudo cancelar la reserva" });
    }
};