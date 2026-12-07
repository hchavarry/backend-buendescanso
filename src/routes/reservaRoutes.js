import { Router } from "express";
import { crearReserva } from "../controllers/reservaController.js";

const router = Router();

router.post("/", crearReserva);

export default router;