import express from 'express';
import type { Express, Request, Response } from 'express';
import { GITHUB_CLIENT_SECRET, GITHUB_CLIENT_ID, PORT } from './config/env-config.ts'

const app: Express = express();

app.get('/', (req: Request, res: Response) => {
  console.log(GITHUB_CLIENT_ID, GITHUB_CLIENT_SECRET)
  res.send('hello from the server');
})

app.listen(Number(PORT), () => {
  console.log('Server started!!')
});