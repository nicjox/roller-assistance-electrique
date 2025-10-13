import express from "express";
import cors from "cors";

const app = express();
app.use(cors());
app.use(express.json());

//exemple d'un calcul simple
app.post("/calcul", (req, res) => {
    const { a, b} = req.body;
    const somme = a + b;
    res.json({ resultat: somme});
});

app.listen(3000, () => console.log("Serveur Node lancé sur http://localhost:3000"));