import { Router } from "express";
import { obtenerProvincias } from "../controllers/provinciaController.js";

const router = Router();

router.get("/", obtenerProvincias);

export default router;
