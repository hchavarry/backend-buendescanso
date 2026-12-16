
import pool from "../database.js";
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import nodemailer from "nodemailer";

const transporter = nodemailer.createTransport({
    service: "gmail",
    auth: {
        user: process.env.SMTP_USER,
        pass: process.env.SMTP_PASS
    }
});

// REGISTRAR USUARIO
export const registrarUsuario = async (req, res) => {
        console.log("Entró al controlador de registro");
    console.log("Datos recibidos:", req.body);

    try {
        const { nombre, apellido, email, telefono, contrasena } = req.body;

        // Se validan campos obligatorios
        if (!nombre || !apellido || !email || !contrasena) {
            return res.status(400).json({
                error: "Nombre, apellido, email y contraseña son obligatorios"
            });
        }


        const emailNormalizado = email.trim().toLowerCase();

        //Comprobar si el email ya existe
        const usuarioExistente = await pool.query(
            "SELECT id_usuario FROM usuarios WHERE email = $1",
            [emailNormalizado]
        );
        console.log("Consulta de email ejecutada");

        if (usuarioExistente.rows.length > 0) {
            return res.status(409).json({
                error: "Ya alguien se registro con ese mail"
            });
        }

        // Encriptar contraseña
        const contrasenaHash = await bcrypt.hash(contrasena, 10);
        console.log("Contraseña encriptada correctamente");
        // Insertar usuario
        const resultado = await pool.query(
            `INSERT INTO usuarios
            (nombre, apellido, email, telefono, contrasena_hash)
            VALUES ($1, $2, $3, $4, $5)
            RETURNING id_usuario, nombre, apellido, email, telefono`,
            [
                nombre.trim(),
                apellido.trim(),
                emailNormalizado,
                telefono || null,
                contrasenaHash
            ]
        );
        console.log("usuario insertado:", resultado.rows[0]);

        await transporter.sendMail({
            from: process.env.SMTP_USER,
            to: emailNormalizado,
            subject: "Bienvenido a El Buen Descanso",
            text: `Hola ${nombre}, tu cuenta fue registrada correctamente.`
        });

        return res.status(201).json({
            mensaje: "usuario registrado correctamente",
        });

    } catch (error) {
        console.error("Error al registrar usuario:", error);

        return res.status(500).json({
            error: "Error al registrar usuario"
        });
    }
};


// INICIAR SESIÓN
export const iniciarSesion = async (req, res) => {
    try {
        const { email, contrasena } = req.body;

        if (!email || !contrasena) {
            return res.status(400).json({
                error: "Email y contraseña son obligatorios"
            });
        }

        const emailNormalizado = email.trim().toLowerCase();

        const resultado = await pool.query(
            `SELECT id_usuario, nombre, apellido, email, contrasena_hash
             FROM usuarios
             WHERE email = $1`,
            [emailNormalizado]
        );

        if (resultado.rows.length === 0) {
            return res.status(401).json({
                error: "Email o contraseña incorrectos"
            });
        }

        const usuario = resultado.rows[0];

        //Encriptacion de la constraseña con la libreria de bcrypt
        const contrasenaValida = await bcrypt.compare(
            contrasena,
            usuario.contrasena_hash
        );
        if (!contrasenaValida) {
            return res.status(401).json({
                error: "Email o contraseña incorrectos"
            });
        }

        if (!process.env.JWT_SECRET) {
            throw new Error("JWT_SECRET no está configurado");
        }
        //Creacion del token con los datos del usuario y el secret
        const token = jwt.sign(
            { id_usuario: usuario.id_usuario },
            process.env.JWT_SECRET,
            { expiresIn: "2h" }
        );

        return res.status(200).json({
            mensaje: "Inicio de sesión exitoso",
            token,
            usuario: {
                id_usuario: usuario.id_usuario,
                nombre: usuario.nombre,
                apellido: usuario.apellido,
                email: usuario.email
            }
        });

    } catch (error) {
        console.error("Error al iniciar sesión:", error);

        return res.status(500).json({
            error: "Error interno al iniciar sesión"
        });
    }
};
