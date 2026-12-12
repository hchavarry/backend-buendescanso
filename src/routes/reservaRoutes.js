import { Router } from "express";
import {
    crearReserva,
    obtenerReservas
} from "../controllers/reservaController.js";

const router = Router();

router.get("/", obtenerReservas);
router.post("/", crearReserva);

export default router;