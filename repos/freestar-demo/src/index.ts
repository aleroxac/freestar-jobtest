import dotenv from "dotenv";
import express, { Request, Response } from "express";

dotenv.config();

const app = express();
const port = Number(process.env.PORT) || 8080;

app.get("/health", (_req: Request, res: Response) => {
  res.json({ status: "UP" });
});

app.listen(port, () => {
  console.log(`freestar-demo listening on port ${port}`);
});
