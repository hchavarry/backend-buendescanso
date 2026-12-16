import { Router } from "express";
import {
    cancelarReserva,
    crearReserva,
    obtenerReservas
} from "../controllers/reservaController.js";
import { verificarToken } from "../middleware/authMiddleware.js";


const router = Router();

router.get("/", obtenerReservas);
router.post("/", crearReserva);
router.delete("/:id_reserva", verificarToken, cancelarReserva);

export default router;