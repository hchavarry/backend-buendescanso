
import jwt from "jsonwebtoken";


//Para verificar el token del usuario para cada peticion que quiera hacer
export const verificarToken = (req, res, next) => {
    try {
        const authorization = req.headers.authorization;

        if (!authorization || !authorization.startsWith("Bearer ")) {
            return res.status(401).json({
                error: "No estás autenticado"
            });
        }

        const token = authorization.split(" ")[1];

        const datosUsuario = jwt.verify(
            token,
            process.env.JWT_SECRET
        );

        // Guardamos el ID del usuario autenticado
        req.id_usuario = datosUsuario.id_usuario;

        next();

    } catch (error) {
        return res.status(401).json({
            error: "Token inválido o vencido"
        });
    }
};
