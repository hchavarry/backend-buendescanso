import nodemailer from "nodemailer";

const transporter = nodemailer.createTransport({
    service: "gmail",
    auth: {
        user: process.env.SMTP_USER,
        pass: process.env.SMTP_PASS
    }
});
//Basicamente para evitar que se inyecte codigo html en los correos, ya que el correo es un campo de texto y no deberia contener etiquetas html.
const escapeHtml = (value) =>
    String(value ?? "")
        .replaceAll("&", "&amp;")
        .replaceAll("<", "&lt;")
        .replaceAll(">", "&gt;")
        .replaceAll('"', "&quot;");

const formatearFecha = (fecha) => {
    if (typeof fecha === "string") {
        return fecha.slice(0, 10);
    }

    if (fecha instanceof Date) {
        return fecha.toISOString().slice(0, 10);
    }

    return String(fecha ?? "");
};

export const enviarCorreo = async ({ to, subject, text, html }) => {
    if (!process.env.SMTP_USER || !process.env.SMTP_PASS) {
        console.warn("Correo no enviado: SMTP_USER o SMTP_PASS no están configurados");
        return;
    }

    await transporter.sendMail({
        from: `"El Buen Descanso" <${process.env.SMTP_USER}>`,
        to,
        subject,
        text,
        html
    });
};

export const enviarCorreoBienvenida = async ({ nombre, email }) => {
    await enviarCorreo({
        to: email,
        subject: "Bienvenido/a a El Buen Descanso",
        text:
            `Hola ${nombre},\n\n` +
            "Tu cuenta fue creada correctamente en El Buen Descanso.\n" +
            "Ya puedes iniciar sesión y comenzar a reservar tu próxima estadía.\n\n" +
            "¡Gracias por elegirnos!",
        html: `
            <div style="font-family: Arial, sans-serif; color: #333;">
                <h2>¡Bienvenido/a a El Buen Descanso!</h2>
                <p>Hola <strong>${escapeHtml(nombre)}</strong>,</p>
                <p>Tu cuenta fue creada correctamente.</p>
                <p>Ya puedes iniciar sesión y comenzar a reservar tu próxima estadía.</p>
                <p>¡Gracias por elegirnos!</p>
            </div>
        `
    });
};

export const enviarCorreoReservaCreada = async ({
    nombre,
    email,
    idReserva,
    hotel,
    habitacion,
    fechaIngreso,
    fechaSalida,
    cantidadHuespedes,
    precioTotal,
    metodoPago
}) => {
    fechaIngreso = formatearFecha(fechaIngreso);
    fechaSalida = formatearFecha(fechaSalida);

    await enviarCorreo({
        to: email,
        subject: `Reserva confirmada #${idReserva} - El Buen Descanso`,
        text:
            `Hola ${nombre},\n\n` +
            `Tu reserva #${idReserva} fue creada correctamente.\n` +
            `Hotel: ${hotel}\n` +
            `Habitación: ${habitacion}\n` +
            `Ingreso: ${fechaIngreso}\n` +
            `Salida: ${fechaSalida}\n` +
            `Huéspedes: ${cantidadHuespedes}\n` +
            `Precio total: $${precioTotal}\n` +
            `Método de pago: ${metodoPago}\n\n` +
            "¡Gracias por reservar con El Buen Descanso!",
        html: `
            <div style="font-family: Arial, sans-serif; color: #333;">
                <h2>Reserva confirmada</h2>
                <p>Hola <strong>${escapeHtml(nombre)}</strong>, tu reserva fue creada correctamente.</p>
                <ul>
                    <li><strong>Reserva:</strong> #${idReserva}</li>
                    <li><strong>Hotel:</strong> ${escapeHtml(hotel)}</li>
                    <li><strong>Habitación:</strong> ${escapeHtml(habitacion)}</li>
                    <li><strong>Ingreso:</strong> ${fechaIngreso}</li>
                    <li><strong>Salida:</strong> ${fechaSalida}</li>
                    <li><strong>Huéspedes:</strong> ${cantidadHuespedes}</li>
                    <li><strong>Precio total:</strong> $${precioTotal}</li>
                    <li><strong>Método de pago:</strong> ${escapeHtml(metodoPago)}</li>
                </ul>
                <p>¡Gracias por reservar con El Buen Descanso!</p>
            </div>
        `
    });
};

export const enviarCorreoReservaCancelada = async ({
    nombre,
    email,
    idReserva,
    hotel,
    habitacion,
    fechaIngreso,
    fechaSalida
}) => {
    fechaIngreso = formatearFecha(fechaIngreso);
    fechaSalida = formatearFecha(fechaSalida);

    await enviarCorreo({
        to: email,
        subject: `Reserva cancelada #${idReserva} - El Buen Descanso`,
        text:
            `Hola ${nombre},\n\n` +
            `La reserva #${idReserva} fue cancelada correctamente.\n` +
            `Hotel: ${hotel}\n` +
            `Habitación: ${habitacion}\n` +
            `Ingreso: ${fechaIngreso}\n` +
            `Salida: ${fechaSalida}\n\n` +
            "Si necesitas reservar nuevamente, podrás hacerlo desde tu cuenta.",
        html: `
            <div style="font-family: Arial, sans-serif; color: #333;">
                <h2>Reserva cancelada</h2>
                <p>Hola <strong>${escapeHtml(nombre)}</strong>, la reserva <strong>#${idReserva}</strong> fue cancelada correctamente.</p>
                <ul>
                    <li><strong>Hotel:</strong> ${escapeHtml(hotel)}</li>
                    <li><strong>Habitación:</strong> ${escapeHtml(habitacion)}</li>
                    <li><strong>Ingreso:</strong> ${fechaIngreso}</li>
                    <li><strong>Salida:</strong> ${fechaSalida}</li>
                </ul>
                <p>Si necesitas reservar nuevamente, podrás hacerlo desde tu cuenta.</p>
            </div>
        `
    });
};
