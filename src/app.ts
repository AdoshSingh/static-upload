import express from 'express';
import type { Express, Request, Response } from 'express';
import { PORT } from './config/env-config.ts'
import path from 'path';
import { fileURLToPath } from 'url';

const app: Express = express();

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename)

app.use(express.static(path.join(__dirname, "..", "public", "dist")));

app.get('/*any', (req: Request, res: Response) => {
  console.log('reaching here');
  res.sendFile(path.join(__dirname, "..", "public", "dist", "index.html"));
});

app.listen(Number(PORT), () => {
  console.log(`Server started on ${PORT}`);
});