import app from "./app.js";
import express from "express";

import hotelesRoutes from "./routes/hotelRoutes.js";
import reservasRoutes from "./routes/reservaRoutes.js";
import usuariosRoutes from "./routes/usuarioRoutes.js";
import habitacionesRoutes from "./routes/habitacionRoutes.js";

const PORT = 3000;

app.use(express.json());


app.listen(PORT, () => {
    console.log(`escuchando port: ${PORT}`);
});

app.use((req, res, next) => {
    console.log("Petición recibida:", req.method, req.url);
    next();
});


app.use("/api/hoteles", hotelesRoutes);
app.use("/api/reservas", reservasRoutes);
app.use("/api/usuarios", usuariosRoutes);
app.use("/api/habitaciones", habitacionesRoutes);