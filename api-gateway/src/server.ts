import { Server } from "http";
import app from "./app";
import config from "./config";

let server: Server | undefined;
const port = process.env.PORT || config.port;

async function bootstrap() {
  try {
    console.log("🚀 Starting application...");
    server = app.listen(port, () => {
      console.log(`✅ Server is running on: http://localhost:${port}`);
    });
  } catch (err) {
    console.error("❌ Failed to start the application:", err);
    process.exit(1);
  }
}

const gracefulShutdown = (signal: string) => async () => {
  console.log(`\n${signal} received → Starting graceful shutdown...`);

  const shutdownTimeout = setTimeout(() => {
    console.error("Graceful shutdown timed out → Force exiting");
    process.exit(1);
  }, 10000);

  try {
    if (server) {
      console.log("Stopping HTTP server...");
      await new Promise<void>((resolve) => {
        server!.close(() => {
          console.log("HTTP server closed successfully.");
          resolve();
        });
      });
    }

    console.log("✅ All resources cleaned up.");
    clearTimeout(shutdownTimeout);
    process.exit(0);
  } catch (err) {
    console.error("Error during shutdown:", err);
    clearTimeout(shutdownTimeout);
    process.exit(1);
  }
};

process.on("SIGTERM", gracefulShutdown("SIGTERM"));
process.on("SIGINT", gracefulShutdown("SIGINT"));

process.on("unhandledRejection", (reason, promise) => {
  console.error("Unhandled Rejection at:", promise, "reason:", reason);
  gracefulShutdown("unhandledRejection")();
});

process.on("uncaughtException", (err) => {
  console.error("Uncaught Exception:", err);
  gracefulShutdown("uncaughtException")();
});

bootstrap();
