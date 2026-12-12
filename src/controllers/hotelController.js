
import pool from "../database.js";


//consulta para llamar del front a todos los hoteles
export const obtenerHoteles = async (req, res) => {
    try {
        const resultado = await pool.query(`
            SELECT *
            FROM hoteles
            ORDER BY id_hotel
        `);

        res.json(resultado.rows);

    } catch (error) {
        console.error(error);
        res.status(500).json({
            error: "Error al obtener los hoteles"
        });
    }
};

//es un consulta para obtener el hotel por id
export const obtenerHotelById = async (req, res) => {

	const { id } = req.params;
	
	try {
	    const resultado = await pool.query(
	      "SELECT * FROM hoteles WHERE id_hotel = $1",
	      [id]
	    );
	    
	    if (resultado.rows.length === 0) {
	          return res.status(404).json({ error: "Hotel no encontrado" });
	        }

	        res.json(resultado.rows[0]);
	      } catch (error) {
	        console.error(error);
	        res.status(500).json({ error: "Error al obtener el hotel" });
	      }
	    };
