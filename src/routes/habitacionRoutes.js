import { Router } from "express";
import { buscarHabitacionesDisponibles } from "../controllers/habitacionController.js";

const router = Router();

router.get("/disponibles", buscarHabitacionesDisponibles);

export default router;
