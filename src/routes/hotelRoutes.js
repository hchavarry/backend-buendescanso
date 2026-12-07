
import { Router } from "express";
import { obtenerHoteles } from "../controllers/hotelController.js";

const router = Router();

router.get("/", obtenerHoteles);

export default router;
