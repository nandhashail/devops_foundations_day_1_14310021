import cluster from "node:cluster";
import os from "node:os";
import app from "./app.js";

const numCPUs = os.availableParallelism();
const port = process.env.PORT || 8080;

if (cluster.isPrimary) {
  console.log(`Primary process ${process.pid} is running`);
  console.log(`Starting ${numCPUs} workers`);

  // Create one worker per available CPU core
  for (let i = 0; i < numCPUs; i++) {
    cluster.fork();
  }

  // Restart workers if they exit unexpectedly
  cluster.on("exit", (worker, code, signal) => {
    console.log(`Worker ${worker.process.pid} exited`);

    if (!worker.exitedAfterDisconnect) {
      console.log("Starting a replacement worker...");
      cluster.fork();
    }
  });

} else {
  // Each worker runs the Express application
  app.listen(port, () => {
    console.log(`Worker ${process.pid} listening on port ${port}`);
  });
}
