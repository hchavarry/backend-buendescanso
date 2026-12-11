
import { Router } from "express";
import { obtenerHoteles, obtenerHotelById } from "../controllers/hotelController.js";

const router = Router();

router.get("/", obtenerHoteles);
router.get("/:id", obtenerHotelById);

export default router;
