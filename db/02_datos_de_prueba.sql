-- Datos mínimos para probar el catálogo y el flujo de reservas.

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'BuenDescanso Junin', 'Hotel de montana con vista al lago ubicado en Av. Civica 240, Junin, provincia de Buenos Aires. Concebido para ofrecer un entorno sereno y equilibrado, adecuado tanto para viajes de recreacion como para estadias en familia.',
       'Av. Civica 240', 'Junin', 'Buenos Aires', 4,
       'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
       'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800, https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800, https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=800',
       'WiFi; Pileta; Desayuno; Estacionamiento'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'BuenDescanso Junin');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'BuenDescanso Tandil', 'Establecimiento boutique situado en Independencia 845, Tandil, en las proximidades de la Sierra. Orientado a quienes buscan un ambiente reservado y funcional para el descanso y el contacto con el paisaje serrano.',
       'Independencia 845', 'Tandil', 'Buenos Aires', 3,
       'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=800',
       'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=800, https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800, https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800',
       'WiFi; Spa; Restaurante; Traslado al aeropuerto'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'BuenDescanso Tandil');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'BuenDescanso Mendoza', 'Complejo emplazado en Av. Belgrano 1120, Mendoza, en una zona vinculada a la tradicion vitivinicola de la provincia. Disenado para brindar amplitud y confort en estadias orientadas al descanso y al turismo regional.',
       'Av. Belgrano 1120', 'Mendoza', 'Mendoza', 5,
       'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=800',
       'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=800, https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800, https://images.unsplash.com/photo-1602002418082-a4443e081dd1?w=800',
       'WiFi; Pileta; Spa; Gimnasio; Bodega'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'BuenDescanso Mendoza');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama,
                          desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Queen', TRUE, 120.00, 'Habitación luminosa con vista al jardín.',
       'WiFi; TV; Aire acondicionado; Caja de seguridad'
FROM hoteles h
WHERE h.nombre = 'BuenDescanso Junin'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama,
                          desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 4, 2, 'Doble', TRUE, 175.50, 'Ideal para familias o dos parejas.',
       'WiFi; TV; Aire acondicionado; Cocina'
FROM hoteles h
WHERE h.nombre = 'BuenDescanso Junin'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama,
                          desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '201', 2, 1, 'King', FALSE, 95.00, 'Habitación interior tranquila.',
       'WiFi; TV; Calefacción'
FROM hoteles h
WHERE h.nombre = 'BuenDescanso Tandil'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '201');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama,
                          desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '301', 3, 2, 'Single', TRUE, 210.00, 'Suite con terraza y spa privado.',
       'WiFi; TV; Aire acondicionado; Jacuzzi; Terraza'
FROM hoteles h
WHERE h.nombre = 'BuenDescanso Mendoza'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '301');

INSERT INTO usuarios (nombre, apellido, email, telefono, contrasena_hash)
SELECT 'Ana', 'Gomez', 'ana@example.com', '2915551234', 'hash-de-ejemplo-no-usar-en-produccion'
WHERE NOT EXISTS (SELECT 1 FROM usuarios WHERE email = 'ana@example.com');

INSERT INTO usuarios (nombre, apellido, email, telefono, contrasena_hash)
SELECT 'Luis', 'Perez', 'luis@example.com', '2495556789', 'hash-de-ejemplo-no-usar-en-produccion'
WHERE NOT EXISTS (SELECT 1 FROM usuarios WHERE email = 'luis@example.com');

INSERT INTO reservas (id_usuario, id_habitacion, fecha_ingreso, fecha_salida,
                      cantidad_huespedes, precio_total, estado)
SELECT u.id_usuario, ha.id_habitacion, DATE '2026-12-10', DATE '2026-12-14', 2, 482.00, 'confirmada'
FROM usuarios u
CROSS JOIN habitaciones ha
JOIN hoteles h ON h.id_hotel = ha.id_hotel
WHERE u.email = 'ana@example.com'
  AND h.nombre = 'BuenDescanso Junin'
  AND ha.numero = '101'
  AND NOT EXISTS (
      SELECT 1 FROM reservas r
      WHERE r.id_usuario = u.id_usuario
        AND r.id_habitacion = ha.id_habitacion
        AND r.fecha_ingreso = DATE '2026-12-10'
  );

INSERT INTO reservas (id_usuario, id_habitacion, fecha_ingreso, fecha_salida,
                      cantidad_huespedes, precio_total, estado)
SELECT u.id_usuario, ha.id_habitacion, DATE '2026-12-20', DATE '2026-12-22', 2, 190.00, 'pendiente'
FROM usuarios u
CROSS JOIN habitaciones ha
JOIN hoteles h ON h.id_hotel = ha.id_hotel
WHERE u.email = 'luis@example.com'
  AND h.nombre = 'BuenDescanso Tandil'
  AND ha.numero = '201'
  AND NOT EXISTS (
      SELECT 1 FROM reservas r
      WHERE r.id_usuario = u.id_usuario
        AND r.id_habitacion = ha.id_habitacion
        AND r.fecha_ingreso = DATE '2026-12-20'
  );

-- Hoteles y habitaciones adicionales (28 hoteles locales)
INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hotel Serrania del Sol', 'Alojamiento serrano ubicado en Av. de los Algarrobos 412, Villa General Belgrano, Córdoba. Pensado para quienes buscan descanso en contacto con la naturaleza, ofrece espacios luminosos, desayuno regional artesanal y vistas abiertas hacia las sierras. Su propuesta combina tranquilidad, atención personalizada y acceso rápido a paseos y senderos de la zona.', 'Av. de los Algarrobos 412', 'Villa General Belgrano', 'Cordoba', 4, 'img/Hotel_Serrania_del_Sol_1.jpeg', 'img/Hotel_Serrania_del_Sol_1.jpeg, img/Hotel_Serrania_del_Sol_2.jpeg, img/Hotel_Serrania_del_Sol_3.jpeg', 'WiFi; Desayuno regional; Pileta; Estacionamiento'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hotel Serrania del Sol');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Posada El Mirador de Punilla', 'Posada de estilo serrano situada en Camino del Tala 185, La Falda, Córdoba. Rodeada de vegetación autóctona y senderos peatonales, brinda un ambiente cálido e íntimo ideal para desconectar del ritmo urbano. Sus instalaciones priorizan el confort, los espacios comunes arbolados y una estadía relajada durante todo el año.', 'Camino del Tala 185', 'La Falda', 'Cordoba', 3, 'img/Posada_El_Mirador_de_Punilla_1.jpeg', 'img/Posada_El_Mirador_de_Punilla_1.jpeg, img/Posada_El_Mirador_de_Punilla_2.jpeg, img/Posada_El_Mirador_de_Punilla_3.jpeg', 'WiFi; Jardin; Desayuno; Parrilla'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Posada El Mirador de Punilla');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Gran Hotel Valle Encantado', 'Hotel de categoría emplazado en Bv. San Martin 930, Villa Carlos Paz, Córdoba. Concebido para ofrecer una experiencia integral de descanso y recreación, cuenta con piscina climatizada, área de spa y restaurante de cocina regional. Resulta una opción equilibrada tanto para escapadas en pareja como para estadías familiares con todos los servicios.', 'Bv. San Martin 930', 'Villa Carlos Paz', 'Cordoba', 5, 'img/Gran_Hotel_Valle_Encantado_1.jpeg', 'img/Gran_Hotel_Valle_Encantado_1.jpeg, img/Gran_Hotel_Valle_Encantado_2.jpeg, img/Gran_Hotel_Valle_Encantado_3.jpeg', 'WiFi; Pileta climatizada; Spa; Restaurante; Gimnasio'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Gran Hotel Valle Encantado');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hosteria Brisas del Rio', 'Hostería funcional ubicada en Calle Los Molles 74, Mina Clavero, Córdoba. A pocos pasos de la costanera y de los principales balnearios naturales del valle, propone habitaciones cómodas, ambientes sencillos y un trato cercano. Es una alternativa práctica para viajeros que priorizan una buena ubicación y tranquilidad para descansar.', 'Calle Los Molles 74', 'Mina Clavero', 'Cordoba', 2, 'img/Hosteria_Brisas_del_Rio_1.jpeg', 'img/Hosteria_Brisas_del_Rio_1.jpeg, img/Hosteria_Brisas_del_Rio_2.jpeg, img/Hosteria_Brisas_del_Rio_3.jpeg', 'WiFi; Desayuno; Patio'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hosteria Brisas del Rio');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hotel Portal del Bermejo', 'Hotel moderno localizado en Av. Juan Domingo Peron 1120, Formosa, provincia de Formosa. Diseñado para brindar amplitud y frescura, dispone de habitaciones climatizadas, galerías abiertas y sectores pensados para el relax. Su ubicación estratégica permite moverse con facilidad tanto por el centro urbano como hacia los atractivos naturales cercanos.', 'Av. Juan Domingo Peron 1120', 'Formosa', 'Formosa', 4, 'img/Hotel_Portal_del_Bermejo_1.jpeg', 'img/Hotel_Portal_del_Bermejo_1.jpeg, img/Hotel_Portal_del_Bermejo_2.jpeg, img/Hotel_Portal_del_Bermejo_3.jpeg', 'WiFi; Aire acondicionado; Pileta; Estacionamiento'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hotel Portal del Bermejo');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Posada Lapacho Blanco', 'Posada familiar situada en Calle Belgrano 508, Clorinda, Formosa. Enclavada en un entorno residencial tranquilo, ofrece un ambiente acogedor con atención personalizada y espacios diseñados para el descanso. Es una propuesta adecuada para estadías cortas, viajes de paso o recorridos por la región norte de la provincia.', 'Calle Belgrano 508', 'Clorinda', 'Formosa', 3, 'img/Posada_Lapacho_Blanco_1.jpeg', 'img/Posada_Lapacho_Blanco_1.jpeg, img/Posada_Lapacho_Blanco_2.jpeg, img/Posada_Lapacho_Blanco_3.jpeg', 'WiFi; Desayuno; Aire acondicionado'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Posada Lapacho Blanco');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hotel Brisa del Paraguay', 'Alojamiento ubicado en Costanera Sur 260, Formosa, frente al paseo ribereño. Con piscina exterior, estacionamiento propio y áreas de estar luminosas, está pensado para escapadas de fin de semana y viajes de descanso. Su entorno abierto y la cercanía al río aportan una atmósfera serena y funcional para todo tipo de huéspedes.', 'Costanera Sur 260', 'Formosa', 'Formosa', 4, 'img/Hotel_Brisa_del_Paraguay_1.jpeg', 'img/Hotel_Brisa_del_Paraguay_1.jpeg, img/Hotel_Brisa_del_Paraguay_2.jpeg, img/Hotel_Brisa_del_Paraguay_3.jpeg', 'WiFi; Pileta exterior; Estacionamiento; Restaurante'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hotel Brisa del Paraguay');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Apart Hotel Estrella del Norte', 'Apart hotel situado en Calle Fontana 789, Formosa, en una zona de fácil acceso comercial y administrativo. Sus unidades equipadas con kitchenette y áreas de trabajo ofrecen independencia, orden y comodidad. Resulta ideal tanto para viajeros corporativos como para quienes planean una estadía práctica en la ciudad.', 'Calle Fontana 789', 'Formosa', 'Formosa', 3, 'img/Apart_Hotel_Estrella_del_Norte_1.jpeg', 'img/Apart_Hotel_Estrella_del_Norte_1.jpeg, img/Apart_Hotel_Estrella_del_Norte_2.jpeg, img/Apart_Hotel_Estrella_del_Norte_3.jpeg', 'WiFi; Kitchenette; Aire acondicionado; Cochera'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Apart Hotel Estrella del Norte');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hotel Jardines del Aconquija', 'Hotel tradicional ubicado en Av. Mate de Luna 1540, San Miguel de Tucumán, Tucumán. Rodeado de amplios jardines y con vistas despejadas hacia los cerros, combina arquitectura clásica con servicios pensados para el confort. Ofrece un equilibrio ideal entre serenidad, amplitud de espacios y cercanía a los puntos históricos de la capital.', 'Av. Mate de Luna 1540', 'San Miguel de Tucuman', 'Tucuman', 5, 'img/Hotel_Jardines_del_Aconquija_1.jpeg', 'img/Hotel_Jardines_del_Aconquija_1.jpeg, img/Hotel_Jardines_del_Aconquija_2.jpeg, img/Hotel_Jardines_del_Aconquija_3.jpeg', 'WiFi; Jardines; Pileta; Spa; Restaurante'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hotel Jardines del Aconquija');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Posada del Naranjal', 'Posada boutique emplazada en Calle Crisostomo Alvarez 322, San Miguel de Tucumán, Tucumán. Con un patio interno perfumado por naranjos y desayuno casero con productos locales, propone una estadía cálida y descontracturada. Su ubicación céntrica permite disfrutar tanto de la tranquilidad residencial como de la oferta gastronómica cercana.', 'Calle Crisostomo Alvarez 322', 'San Miguel de Tucuman', 'Tucuman', 3, 'img/Posada_del_Naranjal_1.jpeg', 'img/Posada_del_Naranjal_1.jpeg, img/Posada_del_Naranjal_2.jpeg, img/Posada_del_Naranjal_3.jpeg', 'WiFi; Desayuno casero; Patio colonial'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Posada del Naranjal');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hotel Senderos de Taficillo', 'Alojamiento de montaña ubicado en Ruta de los Cerros 615, Tafí Viejo, Tucumán. Integrado al paisaje verde de las yungas tucumanas, brinda habitaciones confortables y espacios comunes con vista panorámica. Es una elección ideal para desconectar, recorrer senderos naturales y disfrutar del clima serrano.', 'Ruta de los Cerros 615', 'Tafi Viejo', 'Tucuman', 4, 'img/Hotel_Senderos_de_Taficillo_1.jpeg', 'img/Hotel_Senderos_de_Taficillo_1.jpeg, img/Hotel_Senderos_de_Taficillo_2.jpeg, img/Hotel_Senderos_de_Taficillo_3.jpeg', 'WiFi; Senderismo; Pileta; Desayuno regional'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hotel Senderos de Taficillo');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hostal Sol de la Plaza', 'Hostal céntrico situado en Calle 24 de Septiembre 445, San Miguel de Tucumán, Tucumán. Pensado para viajeros que buscan practicidad y buena conectividad, ofrece habitaciones funcionales a pocos minutos de plazas, museos y locales gastronómicos. Su ambiente cordial facilita recorrer la ciudad a pie con total comodidad.', 'Calle 24 de Septiembre 445', 'San Miguel de Tucuman', 'Tucuman', 2, 'img/Hostal_Sol_de_la_Plaza_1.jpeg', 'img/Hostal_Sol_de_la_Plaza_1.jpeg, img/Hostal_Sol_de_la_Plaza_2.jpeg, img/Hostal_Sol_de_la_Plaza_3.jpeg', 'WiFi; Recepcion 24hs; Desayuno'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hostal Sol de la Plaza');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hotel Costa y Medanos', 'Hotel contemporáneo ubicado en Av. del Libertador 2105, Pinamar, Buenos Aires. Concebido para combinar diseño moderno, habitaciones luminosas y cercanía tanto al centro comercial como a la playa, ofrece un entorno equilibrado y funcional. Resulta adecuado para escapadas de descanso o estadías en familia junto a la costa.', 'Av. del Libertador 2105', 'Pinamar', 'Buenos Aires', 4, 'img/Hotel_Costa_y_Medanos_1.jpeg', 'img/Hotel_Costa_y_Medanos_1.jpeg, img/Hotel_Costa_y_Medanos_2.jpeg, img/Hotel_Costa_y_Medanos_3.jpeg', 'WiFi; Desayuno; Estacionamiento; Solarium'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hotel Costa y Medanos');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Posada Quinta de los Robles', 'Posada de campo situada en Calle Las Heras 812, Tigre, Buenos Aires. Rodeada de arboledas y espacios verdes, propone un ambiente apacible lejos del ruido urbano, con desayuno artesanal y áreas de lectura. Es una opción pensada para quienes buscan aire libre, paseos ribereños y tranquilidad.', 'Calle Las Heras 812', 'Tigre', 'Buenos Aires', 3, 'img/Posada_Quinta_de_los_Robles_1.jpeg', 'img/Posada_Quinta_de_los_Robles_1.jpeg, img/Posada_Quinta_de_los_Robles_2.jpeg, img/Posada_Quinta_de_los_Robles_3.jpeg', 'WiFi; Parque arbolado; Pileta; Desayuno'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Posada Quinta de los Robles');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Gran Hotel Faro del Sur', 'Hotel de categoría emplazado en Rambla Atlantica 1090, Mar del Plata, Buenos Aires. Con vistas abiertas al mar, circuito de spa y salones de estar amplios, brinda una propuesta orientada al confort y el relax total. Su ubicación sobre la costa permite disfrutar del paseo marítimo y la gastronomía local sin necesidad de traslados.', 'Rambla Atlantica 1090', 'Mar del Plata', 'Buenos Aires', 5, 'img/Gran_Hotel_Faro_del_Sur_1.jpeg', 'img/Gran_Hotel_Faro_del_Sur_1.jpeg, img/Gran_Hotel_Faro_del_Sur_2.jpeg, img/Gran_Hotel_Faro_del_Sur_3.jpeg', 'WiFi; Vista al mar; Spa; Pileta climatizada; Restaurante'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Gran Hotel Faro del Sur');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hotel Urbano del Parque', 'Hotel urbano ubicado en Av. Colon 670, Bahía Blanca, Buenos Aires. Situado frente a áreas verdes y próximo al eje comercial de la ciudad, ofrece habitaciones cómodas, conectividad eficiente y atención ágil. Es una alternativa práctica tanto para viajes laborales como para estadías breves de paso hacia el sur.', 'Av. Colon 670', 'Ciudad Autonoma de Buenos Aires', 'Buenos Aires', 3, 'img/Hotel_Urbano_del_Parque_1.jpeg', 'img/Hotel_Urbano_del_Parque_1.jpeg, img/Hotel_Urbano_del_Parque_2.jpeg, img/Hotel_Urbano_del_Parque_3.jpeg', 'WiFi; Desayuno; Gimnasio; Recepcion 24hs'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hotel Urbano del Parque');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hotel Austral del Beagle', 'Hotel patagónico ubicado en Av. Maipu 945, Ushuaia, Tierra del Fuego. Construido en madera y piedra local con vistas panorámicas hacia el Canal Beagle, combina calidez arquitectónica con servicios de alto nivel. Su propuesta está pensada para brindar refugio y confort luego de jornadas de excursión en el fin del mundo.', 'Av. Maipu 945', 'Ushuaia', 'Tierra Del Fuego', 5, 'img/Hotel_Austral_del_Beagle_1.jpeg', 'img/Hotel_Austral_del_Beagle_1.jpeg, img/Hotel_Austral_del_Beagle_2.jpeg, img/Hotel_Austral_del_Beagle_3.jpeg', 'WiFi; Vista al canal; Spa; Restaurante patagonico; Calefaccion'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hotel Austral del Beagle');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hosteria Lenga y Nieve', 'Hostería de montaña situada en Calle Gob. Paz 318, Ushuaia, Tierra del Fuego. Con ambientes calefaccionados, decoración acogedora y atención cercana, ofrece un espacio tranquilo en el corazón de la ciudad fueguina. Resulta una base cómoda y funcional para organizar salidas al parque nacional y centros invernales.', 'Calle Gob. Paz 318', 'Ushuaia', 'Tierra Del Fuego', 3, 'img/Hosteria_Lenga_y_Nieve_1.jpeg', 'img/Hosteria_Lenga_y_Nieve_1.jpeg, img/Hosteria_Lenga_y_Nieve_2.jpeg, img/Hosteria_Lenga_y_Nieve_3.jpeg', 'WiFi; Calefaccion central; Desayuno; Guarda esquis'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hosteria Lenga y Nieve');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hotel Fin del Mundo Lodge', 'Lodge austral ubicado en Camino del Glaciar 120, Ushuaia, Tierra del Fuego. Rodeado de bosques subantárticos y senderos de montaña, propone una estadía serena en contacto directo con la naturaleza. Sus espacios amplios y luminosos están diseñados para viajeros que buscan privacidad, silencio y vistas abiertas.', 'Camino del Glaciar 120', 'Ushuaia', 'Tierra Del Fuego', 4, 'img/Hotel_Fin_del_Mundo_Lodge_1.jpeg', 'img/Hotel_Fin_del_Mundo_Lodge_1.jpeg, img/Hotel_Fin_del_Mundo_Lodge_2.jpeg, img/Hotel_Fin_del_Mundo_Lodge_3.jpeg', 'WiFi; Bosque privado; Restaurante; Traslados'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hotel Fin del Mundo Lodge');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Posada Bahia Blanca Austral', 'Posada costera situada en Calle San Martin 554, Río Grande, Tierra del Fuego. De estilo sobrio y ambientes bien calefaccionados, brinda habitaciones prácticas y un servicio cordial orientado al descanso. Es una opción conveniente para quienes recorren la estepa fueguina o realizan viajes de trabajo en la zona.', 'Calle San Martin 554', 'Rio Grande', 'Tierra Del Fuego', 2, 'img/Posada_Bahía_Blanca_Austral_1.jpeg', 'img/Posada_Bahía_Blanca_Austral_1.jpeg, img/Posada_Bahía_Blanca_Austral_2.jpeg, img/Posada_Bahía_Blanca_Austral_3.jpeg', 'WiFi; Calefaccion; Desayuno'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Posada Bahia Blanca Austral');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hotel Glaciar y Estepa', 'Hotel moderno ubicado en Av. del Libertador Gral. San Martin 1420, El Calafate, Santa Cruz. Pensado para reponer energías tras recorrer glaciares y lagos patagónicos, ofrece habitaciones espaciosas, excelente aislación térmica y desayuno completo. Su ubicación sobre la avenida principal facilita el acceso a comercios y agencias de excursiones.', 'Av. del Libertador Gral. San Martin 1420', 'El Calafate', 'Santa Cruz', 4, 'img/Hotel_Glaciar_y_Estepa_1.jpeg', 'img/Hotel_Glaciar_y_Estepa_1.jpeg, img/Hotel_Glaciar_y_Estepa_2.jpeg, img/Hotel_Glaciar_y_Estepa_3.jpeg', 'WiFi; Desayuno buffet; Estacionamiento; Calefaccion'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hotel Glaciar y Estepa');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Posada Viento Patagonico', 'Posada patagónica situada en Calle Roca 289, El Chaltén, Santa Cruz. Enmarcada por un entorno natural imponente y cerca del inicio de los principales senderos de trekking, brinda un ambiente cálido y prolijo. Sus instalaciones priorizan el descanso reparador, un desayuno abundante y una atención amable.', 'Calle Roca 289', 'El Chalten', 'Santa Cruz', 3, 'img/Posada_Viento_Patagonico_1.jpeg', 'img/Posada_Viento_Patagonico_1.jpeg, img/Posada_Viento_Patagonico_2.jpeg, img/Posada_Viento_Patagonico_3.jpeg', 'WiFi; Desayuno energetico; Viandas de trekking'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Posada Viento Patagonico');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Gran Hotel Cumbres del Lago', 'Hotel de primer nivel emplazado en Av. Costanera 730, El Calafate, Santa Cruz. Con vistas privilegiadas hacia el Lago Argentino, circuito de spa y gastronomía regional, ofrece una experiencia de estadía superior. Cada espacio está diseñado para contemplar el paisaje patagónico con máximo confort y tranquilidad.', 'Av. Costanera 730', 'El Calafate', 'Santa Cruz', 5, 'img/Gran_Hotel_Cumbres_del_Lago_1.jpeg', 'img/Gran_Hotel_Cumbres_del_Lago_1.jpeg, img/Gran_Hotel_Cumbres_del_Lago_2.jpeg, img/Gran_Hotel_Cumbres_del_Lago_3.jpeg', 'WiFi; Vista al lago; Spa; Pileta climatizada; Restaurante'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Gran Hotel Cumbres del Lago');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hosteria Piedra Negra', 'Hostería sencilla ubicada en Calle Sarmiento 198, Río Gallegos, Santa Cruz. Ofrece habitaciones limpias, calefacción eficiente y una distribución práctica para estadías cortas o escalas de viaje. Su cercanía al centro permite resolver traslados y compras de manera rápida y cómoda.', 'Calle Sarmiento 198', 'Rio Gallegos', 'Santa Cruz', 2, 'img/Hosteria_Piedra_Negra_1.jpeg', 'img/Hosteria_Piedra_Negra_1.jpeg, img/Hosteria_Piedra_Negra_2.jpeg, img/Hosteria_Piedra_Negra_3.jpeg', 'WiFi; Calefaccion; Estacionamiento'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hosteria Piedra Negra');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hotel Termas y Quebracho', 'Hotel termal situado en Av. Alsina 875, Termas de Río Hondo, Santiago del Estero. Enfocado en el descanso y el bienestar, dispone de piscina de aguas termales, jardines amplios y sectores de relax. Es una opción ideal para escapadas revitalizantes en un entorno sereno y bien equipado.', 'Av. Alsina 875', 'Termas de Rio Hondo', 'Santiago Del Estero', 4, 'img/Hotel_Termas_y_Quebracho_1.jpeg', 'img/Hotel_Termas_y_Quebracho_1.jpeg, img/Hotel-Termas-y-Quebracho_2.jpeg, img/Hotel-Termas-y-Quebracho_3.jpeg', 'WiFi; Aguas termales; Pileta; Spa; Estacionamiento'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hotel Termas y Quebracho');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Posada del Sol Santiagueno', 'Posada tradicional ubicada en Calle Independencia 410, Santiago del Estero. Con un patio interno fresco, galería sombreada y trato cordial, ofrece un ambiente cálido pensado para resguardarse del calor y descansar. Su ubicación céntrica facilita el acceso a plazas históricas y propuestas gastronómicas locales.', 'Calle Independencia 410', 'Santiago del Estero', 'Santiago Del Estero', 3, 'img/Posada_del_Sol_Santiagueno_1.jpeg', 'img/Posada_del_Sol_Santiagueno_1.jpeg, img/Posada_del_Sol_Santiagueno_2.jpeg, img/Posada_del_Sol_Santiagueno_3.jpeg', 'WiFi; Patio; Desayuno; Aire acondicionado'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Posada del Sol Santiagueno');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Gran Hotel Dulce Amanecer', 'Hotel elegante emplazado en Av. Moreno 1260, Santiago del Estero. Combina habitaciones amplias, piscina exterior y restaurante de cocina regional en una propuesta completa para viajeros exigentes. Su diseño prioriza la comodidad, el silencio y la funcionalidad tanto para turismo como para viajes corporativos.', 'Av. Moreno 1260', 'Santiago del Estero', 'Santiago Del Estero', 5, 'img/Gran_Hotel_Dulce_Amanecer_1.jpeg', 'img/Gran_Hotel_Dulce_Amanecer_1.jpeg, img/Gran_Hotel_Dulce_Amanecer_2.jpeg, img/Gran_Hotel_Dulce_Amanecer_3.jpeg', 'WiFi; Pileta; Restaurante regional; Gimnasio; Cochera'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Gran Hotel Dulce Amanecer');

INSERT INTO hoteles (nombre, descripcion, direccion, ciudad, provincia, categoria, foto_url, fotos, servicios)
SELECT 'Hotel Brisas del Salado', 'Hotel económico ubicado en Calle Rivadavia 530, La Banda, Santiago del Estero. Brinda habitaciones funcionales, aire acondicionado y acceso directo a las principales vías de comunicación de la zona. Es una alternativa práctica y accesible para quienes buscan comodidad sin complicaciones.', 'Calle Rivadavia 530', 'La Banda', 'Santiago Del Estero', 2, 'img/Hotel_Brisas_del_Salado_1.jpeg', 'img/Hotel_Brisas_del_Salado_1.jpeg, img/Hotel_Brisas_del_Salado_2.jpeg, img/Hotel_Brisas_del_Salado_3.jpeg', 'WiFi; Aire acondicionado; Desayuno'
WHERE NOT EXISTS (SELECT 1 FROM hoteles WHERE nombre = 'Hotel Brisas del Salado');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Queen', TRUE, 78000.00, 'Habitacion doble con balcon y vista a las sierras.', 'WiFi; TV; Aire acondicionado; Frigo bar'
FROM hoteles h WHERE h.nombre = 'Hotel Serrania del Sol'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 4, 2, 'Doble', TRUE, 112000.00, 'Suite familiar amplia con vista panoramica.', 'WiFi; TV; Aire acondicionado; Balcon'
FROM hoteles h WHERE h.nombre = 'Hotel Serrania del Sol'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', TRUE, 54000.00, 'Habitacion luminosa con salida al patio arbolado.', 'WiFi; TV; Ventilador; Calefaccion'
FROM hoteles h WHERE h.nombre = 'Posada El Mirador de Punilla'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 3, 2, 'Single', TRUE, 74000.00, 'Habitacion triple comoda para escapadas serranas.', 'WiFi; TV; Calefaccion'
FROM hoteles h WHERE h.nombre = 'Posada El Mirador de Punilla'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '201', 2, 1, 'King', TRUE, 125000.00, 'Suite ejecutiva con acceso libre al spa y piscina.', 'WiFi; Smart TV; Aire acondicionado; Hidromasaje'
FROM hoteles h WHERE h.nombre = 'Gran Hotel Valle Encantado'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '201');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '202', 4, 2, 'Queen', TRUE, 178000.00, 'Suite superior familiar de dos ambientes.', 'WiFi; Smart TV; Aire acondicionado; Sala de estar'
FROM hoteles h WHERE h.nombre = 'Gran Hotel Valle Encantado'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '202');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', FALSE, 36000.00, 'Habitacion funcional a metros del rio.', 'WiFi; TV; Ventilador'
FROM hoteles h WHERE h.nombre = 'Hosteria Brisas del Rio'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 3, 2, 'Single', FALSE, 49000.00, 'Habitacion triple sencilla y luminosa.', 'WiFi; TV; Ventilador'
FROM hoteles h WHERE h.nombre = 'Hosteria Brisas del Rio'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Queen', TRUE, 72000.00, 'Habitacion climatizada con vista a la galeria.', 'WiFi; TV; Aire acondicionado; Caja fuerte'
FROM hoteles h WHERE h.nombre = 'Hotel Portal del Bermejo'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 4, 2, 'Doble', TRUE, 98000.00, 'Habitacion cuadruple ideal para familias.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Hotel Portal del Bermejo'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', TRUE, 49000.00, 'Habitacion tranquila en planta baja.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Posada Lapacho Blanco'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 3, 2, 'Single', TRUE, 65000.00, 'Habitacion triple con patio interno.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Posada Lapacho Blanco'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Queen', TRUE, 75000.00, 'Habitacion moderna cerca de la costanera.', 'WiFi; Smart TV; Aire acondicionado; Minibar'
FROM hoteles h WHERE h.nombre = 'Hotel Brisa del Paraguay'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 4, 2, 'Doble', TRUE, 105000.00, 'Suite familiar con vista a la pileta.', 'WiFi; Smart TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Hotel Brisa del Paraguay'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', FALSE, 52000.00, 'Departamento monoambiente equipado.', 'WiFi; TV; Aire acondicionado; Kitchenette'
FROM hoteles h WHERE h.nombre = 'Apart Hotel Estrella del Norte'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 4, 2, 'Doble', FALSE, 76000.00, 'Apart de dos ambientes para estadias prolongadas.', 'WiFi; TV; Aire acondicionado; Cocina completa'
FROM hoteles h WHERE h.nombre = 'Apart Hotel Estrella del Norte'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '301', 2, 1, 'King', TRUE, 118000.00, 'Habitacion de lujo con vista a los jardines y cerros.', 'WiFi; Smart TV; Aire acondicionado; Balcon'
FROM hoteles h WHERE h.nombre = 'Hotel Jardines del Aconquija'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '301');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '302', 4, 2, 'Queen', TRUE, 165000.00, 'Suite familiar de categoria superior.', 'WiFi; Smart TV; Aire acondicionado; Vestidor'
FROM hoteles h WHERE h.nombre = 'Hotel Jardines del Aconquija'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '302');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', TRUE, 51000.00, 'Habitacion colonial con vista al patio de naranjos.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Posada del Naranjal'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 3, 2, 'Single', TRUE, 69000.00, 'Habitacion triple tradicional con desayuno casero.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Posada del Naranjal'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Queen', TRUE, 81000.00, 'Habitacion rodeada de vegetacion de yungas.', 'WiFi; TV; Aire acondicionado; Terraza'
FROM hoteles h WHERE h.nombre = 'Hotel Senderos de Taficillo'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 4, 2, 'Doble', TRUE, 115000.00, 'Cabana integrada al hotel para 4 personas.', 'WiFi; TV; Aire acondicionado; Galeria'
FROM hoteles h WHERE h.nombre = 'Hotel Senderos de Taficillo'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', FALSE, 34000.00, 'Habitacion centrica practica y comoda.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Hostal Sol de la Plaza'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 3, 3, 'Single', FALSE, 46000.00, 'Habitacion triple economica en pleno centro.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Hostal Sol de la Plaza'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Queen', TRUE, 89000.00, 'Habitacion luminosa a pocas cuadras de la playa.', 'WiFi; Smart TV; Aire acondicionado; Caja fuerte'
FROM hoteles h WHERE h.nombre = 'Hotel Costa y Medanos'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 4, 2, 'Doble', TRUE, 126000.00, 'Suite familiar con balcon deck.', 'WiFi; Smart TV; Aire acondicionado; Balcon'
FROM hoteles h WHERE h.nombre = 'Hotel Costa y Medanos'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', TRUE, 59000.00, 'Habitacion con vista al parque arbolado.', 'WiFi; TV; Aire acondicionado; Calefaccion'
FROM hoteles h WHERE h.nombre = 'Posada Quinta de los Robles'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 4, 2, 'Doble', TRUE, 84000.00, 'Habitacion amplia para escapada en familia.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Posada Quinta de los Robles'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '401', 2, 1, 'King', TRUE, 140000.00, 'Suite frente al mar con acceso al circuito de spa.', 'WiFi; Smart TV; Aire acondicionado; Vista al mar'
FROM hoteles h WHERE h.nombre = 'Gran Hotel Faro del Sur'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '401');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '402', 4, 2, 'Queen', TRUE, 195000.00, 'Suite presidencial familiar con terraza privada.', 'WiFi; Smart TV; Aire acondicionado; Jacuzzi'
FROM hoteles h WHERE h.nombre = 'Gran Hotel Faro del Sur'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '402');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', TRUE, 62000.00, 'Habitacion ejecutiva moderna cerca del parque.', 'WiFi; Smart TV; Aire acondicionado; Escritorio'
FROM hoteles h WHERE h.nombre = 'Hotel Urbano del Parque'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 3, 2, 'Single', TRUE, 85000.00, 'Habitacion triple comoda para turismo urbano.', 'WiFi; Smart TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Hotel Urbano del Parque'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '201', 2, 1, 'King', TRUE, 165000.00, 'Suite panoramica en madera con vista al Canal Beagle.', 'WiFi; Smart TV; Calefaccion radiante; Minibar'
FROM hoteles h WHERE h.nombre = 'Hotel Austral del Beagle'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '201');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '202', 4, 2, 'Queen', TRUE, 225000.00, 'Suite austral familiar con ventanales al canal.', 'WiFi; Smart TV; Calefaccion radiante; Sala de estar'
FROM hoteles h WHERE h.nombre = 'Hotel Austral del Beagle'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '202');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', TRUE, 74000.00, 'Habitacion calida estilo refugio de montana.', 'WiFi; TV; Calefaccion central'
FROM hoteles h WHERE h.nombre = 'Hosteria Lenga y Nieve'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 3, 2, 'Single', TRUE, 99000.00, 'Habitacion triple ideal para temporada invernal.', 'WiFi; TV; Calefaccion central'
FROM hoteles h WHERE h.nombre = 'Hosteria Lenga y Nieve'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Queen', TRUE, 112000.00, 'Habitacion superior inmersa en el bosque fueguino.', 'WiFi; Smart TV; Calefaccion; Vista al bosque'
FROM hoteles h WHERE h.nombre = 'Hotel Fin del Mundo Lodge'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 4, 2, 'Doble', TRUE, 154000.00, 'Lodge familiar con estar privado.', 'WiFi; Smart TV; Calefaccion'
FROM hoteles h WHERE h.nombre = 'Hotel Fin del Mundo Lodge'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', FALSE, 48000.00, 'Habitacion sobria y calefaccionada.', 'WiFi; TV; Calefaccion'
FROM hoteles h WHERE h.nombre = 'Posada Bahia Blanca Austral'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 3, 2, 'Single', FALSE, 64000.00, 'Habitacion triple funcional para viajeros.', 'WiFi; TV; Calefaccion'
FROM hoteles h WHERE h.nombre = 'Posada Bahia Blanca Austral'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Queen', TRUE, 105000.00, 'Habitacion espaciosa con vista a la estepa patagonica.', 'WiFi; Smart TV; Calefaccion; Caja fuerte'
FROM hoteles h WHERE h.nombre = 'Hotel Glaciar y Estepa'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 4, 2, 'Doble', TRUE, 148000.00, 'Habitacion cuadruple confortable para familias.', 'WiFi; Smart TV; Calefaccion'
FROM hoteles h WHERE h.nombre = 'Hotel Glaciar y Estepa'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', TRUE, 68000.00, 'Habitacion acogedora ideal para descansar tras el trekking.', 'WiFi; TV; Calefaccion'
FROM hoteles h WHERE h.nombre = 'Posada Viento Patagonico'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 3, 2, 'Single', TRUE, 92000.00, 'Habitacion triple con vista a los cerros.', 'WiFi; TV; Calefaccion'
FROM hoteles h WHERE h.nombre = 'Posada Viento Patagonico'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '301', 2, 1, 'King', TRUE, 155000.00, 'Suite de categoria con vista al Lago Argentino.', 'WiFi; Smart TV; Calefaccion; Spa incluido'
FROM hoteles h WHERE h.nombre = 'Gran Hotel Cumbres del Lago'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '301');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '302', 4, 2, 'Queen', TRUE, 215000.00, 'Suite familiar premium con terraza panoramica.', 'WiFi; Smart TV; Calefaccion; Hidromasaje'
FROM hoteles h WHERE h.nombre = 'Gran Hotel Cumbres del Lago'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '302');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', FALSE, 45000.00, 'Habitacion practica para estadias cortas.', 'WiFi; TV; Calefaccion'
FROM hoteles h WHERE h.nombre = 'Hosteria Piedra Negra'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 3, 2, 'Single', FALSE, 61000.00, 'Habitacion triple sencilla y limpia.', 'WiFi; TV; Calefaccion'
FROM hoteles h WHERE h.nombre = 'Hosteria Piedra Negra'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Queen', TRUE, 76000.00, 'Habitacion con acceso directo a piscinas termales.', 'WiFi; TV; Aire acondicionado; Batas'
FROM hoteles h WHERE h.nombre = 'Hotel Termas y Quebracho'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 4, 2, 'Doble', TRUE, 108000.00, 'Suite familiar de descanso termal.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Hotel Termas y Quebracho'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', TRUE, 48000.00, 'Habitacion fresca con salida al patio interno.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Posada del Sol Santiagueno'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 3, 2, 'Single', TRUE, 66000.00, 'Habitacion triple tradicional.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Posada del Sol Santiagueno'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '201', 2, 1, 'King', TRUE, 115000.00, 'Habitacion ejecutiva de lujo en el centro.', 'WiFi; Smart TV; Aire acondicionado; Minibar'
FROM hoteles h WHERE h.nombre = 'Gran Hotel Dulce Amanecer'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '201');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '202', 4, 2, 'Queen', TRUE, 158000.00, 'Suite familiar amplia con servicios completos.', 'WiFi; Smart TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Gran Hotel Dulce Amanecer'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '202');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '101', 2, 1, 'Doble', FALSE, 33000.00, 'Habitacion economica con aire acondicionado.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Hotel Brisas del Salado'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '101');

INSERT INTO habitaciones (id_hotel, numero, capacidad, cantidad_camas, tipo_cama, desayuno_incluido, precio_noche, descripcion, servicios)
SELECT h.id_hotel, '102', 3, 2, 'Single', FALSE, 45000.00, 'Habitacion triple accesible y comoda.', 'WiFi; TV; Aire acondicionado'
FROM hoteles h WHERE h.nombre = 'Hotel Brisas del Salado'
  AND NOT EXISTS (SELECT 1 FROM habitaciones ha WHERE ha.id_hotel = h.id_hotel AND ha.numero = '102');
  
INSERT INTO hoteles (
  nombre,
  descripcion,
  direccion,
  ciudad,
  provincia,
  categoria,
  foto_url,
  fotos,
  servicios
) VALUES
  ('Hotel Serrania del Sol', 'Alojamiento tranquilo con vistas a las sierras y desayuno regional incluido.', 'Av. de los Algarrobos 412', 'Cordoba', 'Cordoba', 4, 'Hotel_Serrania_del_Sol_1.jpeg', '{"1":"Hotel_Serrania_del_Sol_1.jpeg","2":"Hotel_Serrania_del_Sol_2.jpeg","3":"Hotel_Serrania_del_Sol_3.jpeg"}', '["desayuno","vistas","wifi"]'),
  ('Posada El Mirador de Punilla', 'Posada acogedora con patio arbolado y acceso rápido a senderos serranos.', 'Camino del Tala 185', 'Cordoba', 'Cordoba', 3, 'Posada_El_Mirador_de_Punilla_1.jpeg', '{"1":"Posada_El_Mirador_de_Punilla_1.jpeg","2":"Posada_El_Mirador_de_Punilla_2.jpeg","3":"Posada_El_Mirador_de_Punilla_3.jpeg"}', '["wifi","vistas"]'),
  ('Gran Hotel Valle Encantado', 'Hotel de categoría con piscina climatizada, spa y restaurante de cocina local.', 'Bv. San Martin 930', 'Cordoba', 'Cordoba', 5, 'Gran_Hotel_Valle_Encantado_1.jpeg', '{"1":"Gran_Hotel_Valle_Encantado_1.jpeg","2":"Gran_Hotel_Valle_Encantado_2.jpeg","3":"Gran_Hotel_Valle_Encantado_3.jpeg"}', '["pileta","desayuno","wifi","vistas"]'),
  ('Hosteria Brisas del Rio', 'Opción sencilla y funcional a pocos pasos de la costanera para descansar.', 'Calle Los Molles 74', 'Cordoba', 'Cordoba', 2, 'Hosteria_Brisas_del_Rio_1.jpeg', '{"1":"Hosteria_Brisas_del_Rio_1.jpeg","2":"Hosteria_Brisas_del_Rio_2.jpeg","3":"Hosteria_Brisas_del_Rio_3.jpeg"}', '[]'),
  ('Hotel Portal del Bermejo', 'Habitaciones amplias con aire acondicionado y galería fresca para el descanso.', 'Av. Juan Domingo Peron 1120', 'Formosa', 'Formosa', 4, 'Hotel_Portal_del_Bermejo_1.jpeg', '{"1":"Hotel_Portal_del_Bermejo_1.jpeg","2":"Hotel_Portal_del_Bermejo_2.jpeg","3":"Hotel_Portal_del_Bermejo_3.jpeg"}', '["desayuno","wifi"]'),
  ('Posada Lapacho Blanco', 'Ambiente familiar y atención cercana en una zona residencial tranquila.', 'Calle Belgrano 508', 'Formosa', 'Formosa', 3, 'Posada_Lapacho_Blanco_1.jpeg', '{"1":"Posada_Lapacho_Blanco_1.jpeg","2":"Posada_Lapacho_Blanco_2.jpeg","3":"Posada_Lapacho_Blanco_3.jpeg"}', '["desayuno"]'),
  ('Hotel Brisa del Paraguay', 'Ideal para escapadas de fin de semana con pileta exterior y estacionamiento.', 'Costanera Sur 260', 'Formosa', 'Formosa', 4, 'Hotel_Brisa_del_Paraguay_1.jpeg', '{"1":"Hotel_Brisa_del_Paraguay_1.jpeg","2":"Hotel_Brisa_del_Paraguay_2.jpeg","3":"Hotel_Brisa_del_Paraguay_3.jpeg"}', '["pileta","wifi","desayuno"]'),
  ('Apart Hotel Estrella del Norte', 'Unidades equipadas pensadas para estadías cortas o viajes de trabajo.', 'Calle Fontana 789', 'Formosa', 'Formosa', 3, 'Apart_Hotel_Estrella_del_Norte_1.jpeg', '{"1":"Apart_Hotel_Estrella_del_Norte_1.jpeg","2":"Apart_Hotel_Estrella_del_Norte_2.jpeg","3":"Apart_Hotel_Estrella_del_Norte_3.jpeg"}', '["wifi"]'),
  ('Hotel Jardines del Aconquija', 'Elegancia clásica con amplios jardines y vistas despejadas hacia los cerros.', 'Av. Mate de Luna 1540', 'Tucuman', 'Tucuman', 5, 'Hotel_Jardines_del_Aconquija_1.jpeg', '{"1":"Hotel_Jardines_del_Aconquija_1.jpeg","2":"Hotel_Jardines_del_Aconquija_2.jpeg","3":"Hotel_Jardines_del_Aconquija_3.jpeg"}', '["pileta","desayuno","wifi","vistas"]'),
  ('Posada del Naranjal', 'Pequeña posada de estilo tradicional con aroma a azahar y desayuno casero.', 'Calle Crisostomo Alvarez 322', 'Tucuman', 'Tucuman', 3, 'Posada_del_Naranjal_1.jpeg', '{"1":"Posada_del_Naranjal_1.jpeg","2":"Posada_del_Naranjal_2.jpeg","3":"Posada_del_Naranjal_3.jpeg"}', '["desayuno","wifi"]'),
  ('Hotel Senderos de Taficillo', 'Entorno verde y sereno, perfecto para desconectar y recorrer la naturaleza.', 'Ruta de los Cerros 615', 'Tucuman', 'Tucuman', 4, 'Hotel_Senderos_de_Taficillo_1.jpeg', '{"1":"Hotel_Senderos_de_Taficillo_1.jpeg","2":"Hotel_Senderos_de_Taficillo_2.jpeg","3":"Hotel_Senderos_de_Taficillo_3.jpeg"}', '["vistas","desayuno"]'),
  ('Hostal Sol de la Plaza', 'Ubicación práctica y habitaciones cómodas para recorrer la ciudad a pie.', 'Calle 24 de Septiembre 445', 'Tucuman', 'Tucuman', 2, 'Hostal_Sol_de_la_Plaza_1.jpeg', '{"1":"Hostal_Sol_de_la_Plaza_1.jpeg","2":"Hostal_Sol_de_la_Plaza_2.jpeg","3":"Hostal_Sol_de_la_Plaza_3.jpeg"}', '["wifi"]'),
  ('Hotel Costa y Medanos', 'Hotel moderno con habitaciones luminosas y excelente conectividad urbana.', 'Av. del Libertador 2105', 'Buenos Aires', 'Buenos Aires', 4, 'Hotel_Costa_y_Medanos_1.jpeg', '{"1":"Hotel_Costa_y_Medanos_1.jpeg","2":"Hotel_Costa_y_Medanos_2.jpeg","3":"Hotel_Costa_y_Medanos_3.jpeg"}', '["wifi","desayuno","pileta"]'),
  ('Posada Quinta de los Robles', 'Espacio apacible rodeado de árboles, ideal para descansar lejos del ruido.', 'Calle Las Heras 812', 'Buenos Aires', 'Buenos Aires', 3, 'Posada_Quinta_de_los_Robles_1.jpeg', '{"1":"Posada_Quinta_de_los_Robles_1.jpeg","2":"Posada_Quinta_de_los_Robles_2.jpeg","3":"Posada_Quinta_de_los_Robles_3.jpeg"}', '[]'),
  ('Gran Hotel Faro del Sur', 'Servicios completos, spa y salón de estar con vista al mar y relax total.', 'Rambla Atlantica 1090', 'Buenos Aires', 'Buenos Aires', 5, 'Gran_Hotel_Faro_del_Sur_1.jpeg', '{"1":"Gran_Hotel_Faro_del_Sur_1.jpeg","2":"Gran_Hotel_Faro_del_Sur_2.jpeg","3":"Gran_Hotel_Faro_del_Sur_3.jpeg"}', '["pileta","desayuno","wifi","vistas"]'),
  ('Hotel Urbano del Parque', 'Propuesta práctica y confortable cerca de áreas verdes y comercios.', 'Av. Colon 670', 'Buenos Aires', 'Buenos Aires', 3, 'Hotel_Urbano_del_Parque_1.jpeg', '{"1":"Hotel_Urbano_del_Parque_1.jpeg","2":"Hotel_Urbano_del_Parque_2.jpeg","3":"Hotel_Urbano_del_Parque_3.jpeg"}', '["wifi","desayuno"]'),
  ('Hotel Austral del Beagle', 'Diseño cálido en madera y piedra con vistas panorámicas al canal.', 'Av. Maipu 945', 'Tierra Del Fuego', 'Tierra Del Fuego', 5, 'Hotel_Austral_del_Beagle_1.jpeg', '{"1":"Hotel_Austral_del_Beagle_1.jpeg","2":"Hotel_Austral_del_Beagle_2.jpeg","3":"Hotel_Austral_del_Beagle_3.jpeg"}', '["vistas","desayuno","wifi"]'),
  ('Hosteria Lenga y Nieve', 'Refugio acogedor con calefacción impecable y ambiente de montaña.', 'Calle Gob. Paz 318', 'Tierra Del Fuego', 'Tierra Del Fuego', 3, 'Hosteria_Lenga_y_Nieve_1.jpeg', '{"1":"Hosteria_Lenga_y_Nieve_1.jpeg","2":"Hosteria_Lenga_y_Nieve_2.jpeg","3":"Hosteria_Lenga_y_Nieve_3.jpeg"}', '["desayuno","wifi"]'),
  ('Hotel Fin del Mundo Lodge', 'Lodge tranquilo rodeado de bosques australes para viajeros aventureros.', 'Camino del Glaciar 120', 'Tierra Del Fuego', 'Tierra Del Fuego', 4, 'Hotel_Fin_del_Mundo_Lodge_1.jpeg', '{"1":"Hotel_Fin_del_Mundo_Lodge_1.jpeg","2":"Hotel_Fin_del_Mundo_Lodge_2.jpeg","3":"Hotel_Fin_del_Mundo_Lodge_3.jpeg"}', '["vistas","wifi"]'),
  ('Posada Bahía Blanca Austral', 'Alojamiento sobrio y cálido, práctico para excursiones por la zona.', 'Calle San Martin 554', 'Tierra Del Fuego', 'Tierra Del Fuego', 2, 'Posada_Bahía_Blanca_Austral_1.jpeg', '{"1":"Posada_Bahía_Blanca_Austral_1.jpeg","2":"Posada_Bahía_Blanca_Austral_2.jpeg","3":"Posada_Bahía_Blanca_Austral_3.jpeg"}', '[]'),
  ('Hotel Glaciar y Estepa', 'Confort moderno y espacios amplios para reponer energías en la Patagonia.', 'Av. del Libertador Gral. San Martin 1420', 'Santa Cruz', 'Santa Cruz', 4, 'Hotel_Glaciar_y_Estepa_1.jpeg', '{"1":"Hotel_Glaciar_y_Estepa_1.jpeg","2":"Hotel_Glaciar_y_Estepa_2.jpeg","3":"Hotel_Glaciar_y_Estepa_3.jpeg"}', '["desayuno","wifi","vistas"]'),
  ('Posada Viento Patagonico', 'Atención amable y desayuno abundante en un entorno sereno y prolijo.', 'Calle Roca 289', 'Santa Cruz', 'Santa Cruz', 3, 'Posada_Viento_Patagonico_1.jpeg', '{"1":"Posada_Viento_Patagonico_1.jpeg","2":"Posada_Viento_Patagonico_2.jpeg","3":"Posada_Viento_Patagonico_3.jpeg"}', '["desayuno","wifi"]'),
  ('Gran Hotel Cumbres del Lago', 'Hotel de primer nivel con vistas privilegiadas y spa para relajarse.', 'Av. Costanera 730', 'Santa Cruz', 'Santa Cruz', 5, 'Gran_Hotel_Cumbres_del_Lago_1.jpeg', '{"1":"Gran_Hotel_Cumbres_del_Lago_1.jpeg","2":"Gran_Hotel_Cumbres_del_Lago_2.jpeg","3":"Gran_Hotel_Cumbres_del_Lago_3.jpeg"}', '["pileta","desayuno","wifi","vistas"]'),
  ('Hosteria Piedra Negra', 'Habitaciones limpias y funcionales, ideales para estadías breves.', 'Calle Sarmiento 198', 'Santa Cruz', 'Santa Cruz', 2, 'Hosteria_Piedra_Negra_1.jpeg', '{"1":"Hosteria_Piedra_Negra_1.jpeg","2":"Hosteria_Piedra_Negra_2.jpeg","3":"Hosteria_Piedra_Negra_3.jpeg"}', '["wifi"]'),
  ('Hotel Termas y Quebracho', 'Enfoque en el descanso y el bienestar con piscina y áreas de relax.', 'Av. Alsina 875', 'Santiago Del Estero', 'Santiago Del Estero', 4, 'Hotel_Termas_y_Quebracho_1.jpeg', '{"1":"Hotel_Termas_y_Quebracho_1.jpeg","2":"Hotel-Termas-y-Quebracho_2.jpeg","3":"Hotel-Termas-y-Quebracho_3.jpeg"}', '["pileta","desayuno","wifi"]'),
  ('Posada del Sol Santiagueno', 'Ambiente cálido y tradicional con patio fresco y trato cordial.', 'Calle Independencia 410', 'Santiago Del Estero', 'Santiago Del Estero', 3, 'Posada_del_Sol_Santiagueno_1.jpeg', '{"1":"Posada_del_Sol_Santiagueno_1.jpeg","2":"Posada_del_Sol_Santiagueno_2.jpeg","3":"Posada_del_Sol_Santiagueno_3.jpeg"}', '["desayuno"]'),
  ('Gran Hotel Dulce Amanecer', 'Hotel elegante con servicios completos, piscina y gastronomía regional.', 'Av. Moreno 1260', 'Santiago Del Estero', 'Santiago Del Estero', 5, 'Gran_Hotel_Dulce_Amanecer_1.jpeg', '{"1":"Gran_Hotel_Dulce_Amanecer_1.jpeg","2":"Gran_Hotel_Dulce_Amanecer_2.jpeg","3":"Gran_Hotel_Dulce_Amanecer_3.jpeg"}', '["pileta","desayuno","wifi"]'),
  ('Hotel Brisas del Salado', 'Alternativa económica y cómoda para moverse con facilidad por la ciudad.', 'Calle Rivadavia 530', 'Santiago Del Estero', 'Santiago Del Estero', 2, 'Hotel_Brisas_del_Salado_1.jpeg', '{"1":"Hotel_Brisas_del_Salado_1.jpeg","2":"Hotel_Brisas_del_Salado_2.jpeg","3":"Hotel_Brisas_del_Salado_3.jpeg"}', '[]');


INSERT INTO provincias (provincia, descripcion, imagen) VALUES
  (
    'Tucumán',
    'Tucumán es el destino ideal para una escapada corta porque al ser la provincia más chica del país tenés todo a mano: podés disfrutar de una gastronomía única con las mejores empanadas y sándwiches de milanesa, pasar de la selva de San Javier a los cerros de Tafí del Valle en pocas horas, y recorrer puntos históricos clave como la Casa de la Independencia y las Ruinas de Quilmes en un mismo viaje.',
    '["tucuman_1.jpeg","tucuman_2.jpeg","tucuman_3.jpeg"]'
  ),
  (
    'Buenos Aires',
    'Buenos Aires es el destino ideal para una escapada o viaje lleno de contrastes porque combina una oferta cultural y nocturna inagotable con rincones históricos y naturales: podés recorrer barrios icónicos con arquitecturas únicas como San Telmo, La Boca o Palermo, disfrutar de su famosa gastronomía (desde parrillas clásicas y bodegones hasta pizzerías tradicionales), asistir a obras de teatro en la calle Corrientes y escapar rápidamente a la tranquilidad del Delta del Tigre o a pueblos de campo tradicionales a pocos kilómetros de la ciudad.',
    '["buenos_aires_1.jpeg","buenos_aires_2.jpeg","buenos_aires_3.jpeg"]'
  ),
  (
    'Tierra del Fuego',
    'Tierra del Fuego es el destino ideal para una aventura inolvidable en el "Fin del Mundo" porque combina paisajes imponentes y actividades únicas en distancias cortas: podés navegar por el Canal Beagle, recorrer los bosques y lagos del Parque Nacional Tierra del Fuego, viajar en el histórico Tren del Fin del Mundo, practicar deportes de nieve en el Cerro Castor y disfrutar de una gastronomía patagónica incomparable con centolla fresca y cordero fueguino.',
    '["tierra_fuego_1.jpeg","tierra_fuego_2.jpeg","tierra_fuego_3.jpeg"]'
  ),
  (
    'Formosa',
    'Formosa es el destino ideal para los amantes de la naturaleza virgen y el ecoturismo porque ofrece paisajes salvajes poco explorados y una biodiversidad única: podés recorrer el Bañado La Estrella (una de las siete maravillas naturales de Argentina) para avistar yacarés, carpinchos y cientos de aves, explorar los senderos del Parque Nacional Río Pilcomayo, disfrutar de su costanera frente al río Paraguay y probar platos regionales auténticos a base de pescado de río, mandioca y chipá.',
    '["formosa_1.jpeg","formosa_2.jpeg","formosa_3.jpeg"]'
  );
