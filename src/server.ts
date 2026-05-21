import express from "express";
import fs from "fs";
import path from "path";
import { exec } from "child_process";
import { v4 as uuidv4 } from "uuid";

const app = express();

app.use(express.json());

app.post("/execute", async (req, res) => {

    const { language, code } = req.body;

    if (!language || !code) {
        return res.status(400).json({
            error: "language and code required"
        });
    }

    const id = uuidv4();

    let extension = "";
    let image = "";
    let command = "";

    if (language === "python") {

        extension = "py";
        image = "python-runner";
        command = `python /app/${id}.py`;

    } else if (language === "node") {

        extension = "js";
        image = "node-runner";
        command = `node /app/${id}.js`;

    } else {

        return res.status(400).json({
            error: "unsupported language"
        });
    }

    const filepath = path.join(
        __dirname,
        `../temp/${id}.${extension}`
    );

    fs.writeFileSync(filepath, code);

    const tempDir = path.resolve(__dirname, "../temp");

const dockerCommand = `
docker run --rm \
--memory=256m \
--cpus=0.5 \
-v ${tempDir}:/app \
${image} sh -c "${command}"
`;

    exec(dockerCommand, (error, stdout, stderr) => {

        fs.unlinkSync(filepath);

        if (error) {
            return res.status(500).json({
                error: stderr
            });
        }

        return res.json({
            output: stdout
        });
    });
});

app.listen(3000, () => {
    console.log("Server running on port 3000");
});