import { buscarDisponibles } from "../models/habitacionModel.js";

export const buscarHabitacionesDisponibles = async (req, res) => {
    try {
        const { destino, fecha_ingreso, fecha_salida, camas, capacidad, servicios } = req.query;

        if ((fecha_ingreso && !fecha_salida) || (!fecha_ingreso && fecha_salida)) {
            return res.status(400).json({ error: "Debés indicar fecha_ingreso y fecha_salida juntas." });
        }

        if (fecha_ingreso && fecha_salida && fecha_salida <= fecha_ingreso) {
            return res.status(400).json({ error: "La fecha de salida debe ser posterior a la de ingreso." });
        }

        let listaServicios = [];
        if (Array.isArray(servicios)) {
            listaServicios = servicios;
        } else if (typeof servicios === "string" && servicios.trim()) {
            listaServicios = servicios.split(",");
        }

        const habitaciones = await buscarDisponibles({
            destino,
            fecha_ingreso,
            fecha_salida,
            camas,
            capacidad,
            servicios: listaServicios,
        });

        res.json(habitaciones);
    } catch (error) {
        console.error("Error al buscar habitaciones disponibles:", error);
        res.status(500).json({ error: "Error al buscar habitaciones disponibles" });
    }
};
