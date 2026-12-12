import { buscarDisponibles } from "../models/habitacionModel.js";

export const buscarHabitacionesDisponibles = async (req, res) => {
    try {
        const { destino, fecha_ingreso, fecha_salida, camas, capacidad } = req.query;

        if ((fecha_ingreso && !fecha_salida) || (!fecha_ingreso && fecha_salida)) {
            return res.status(400).json({ error: "Debés indicar fecha_ingreso y fecha_salida juntas." });
        }

        if (fecha_ingreso && fecha_salida && fecha_salida <= fecha_ingreso) {
            return res.status(400).json({ error: "La fecha de salida debe ser posterior a la de ingreso." });
        }

        const habitaciones = await buscarDisponibles({
            destino,
            fecha_ingreso,
            fecha_salida,
            camas,
            capacidad,
        });

        res.json(habitaciones);
    } catch (error) {
        console.error("Error al buscar habitaciones disponibles:", error);
        res.status(500).json({ error: "Error al buscar habitaciones disponibles" });
    }
};
