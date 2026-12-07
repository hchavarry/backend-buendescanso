import app from "./app.js";
import hotelesRoutes from "./routes/hotelRoutes.js";
import reservasRoutes from "./routes/reservaRoutes.js";


const PORT = 3000;

app.listen(PORT, () => {
    console.log(`escuchando port: ${PORT}`);
});

app.use("/api/hoteles", hotelesRoutes);
app.use("/api/reservas", reservasRoutes);
