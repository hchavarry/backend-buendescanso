import { Router } from "express";
import {
    cancelarReserva,
    crearReserva,
    obtenerReservas
} from "../controllers/reservaController.js";
import { verificarToken } from "../middleware/authMiddleware.js";


const router = Router();

router.get("/", verificarToken, obtenerReservas);
router.post("/", verificarToken, crearReserva);
router.delete("/:id_reserva", verificarToken, cancelarReserva);

export default router;
