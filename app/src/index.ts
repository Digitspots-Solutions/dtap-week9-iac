import express, { Request, Response } from "express";

const app = express();
const port = process.env.PORT ? Number(process.env.PORT) : 3000;

// DEPLOY_COLOR is set by the deploy workflow (blue|green) — this is the
// "which environment am I hitting" signal used in the Blue/Green demo.
const deployColor = process.env.DEPLOY_COLOR ?? "blue";
const appVersion = process.env.APP_VERSION ?? "dev";

app.get("/health", (_req: Request, res: Response) => {
  res.status(200).json({ status: "ok" });
});

app.get("/", (_req: Request, res: Response) => {
  res.status(200).json({
    message: "Hello from the Digitspots Week 9 CI/CD demo app",
    color: deployColor,
    version: appVersion,
  });
});

// Only bind a port when run directly — importing this module in tests
// (via supertest) must not leave an open server handle behind.
if (require.main === module) {
  app.listen(port, () => {
    // eslint-disable-next-line no-console
    console.log(`[${deployColor}] app listening on port ${port} (version ${appVersion})`);
  });
}

export default app;
