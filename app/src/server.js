/*
==============================================================================
DEVSECOPS SUPPLY CHAIN LAB SERVICE
==============================================================================
*/

import http from "node:http";

/*
==============================================================================
RUNTIME CONFIGURATION
==============================================================================
*/

const port = Number.parseInt(process.env.PORT || "8080", 10);
const startedAt = new Date().toISOString();

/*
==============================================================================
HTTP HELPERS
==============================================================================
*/

function sendJson(response, statusCode, payload) {
  response.writeHead(statusCode, { "content-type": "application/json" });
  response.end(JSON.stringify(payload));
}

/*
==============================================================================
REQUEST HANDLER
==============================================================================
*/

function handleRequest(request, response) {
  const url = new URL(request.url || "/", `http://${request.headers.host || "localhost"}`);

  if (url.pathname === "/health") {
    sendJson(response, 200, { ok: true, startedAt });
    return;
  }

  if (url.pathname === "/ready") {
    sendJson(response, 200, { ok: true });
    return;
  }

  sendJson(response, 200, {
    service: "devsecops-supply-chain-lab-app",
    purpose: "secure delivery validation",
    routes: ["/health", "/ready"],
  });
}

/*
==============================================================================
SERVER STARTUP
==============================================================================
*/

const server = http.createServer(handleRequest);

server.listen(port, () => {
  process.stdout.write(JSON.stringify({
    level: "info",
    message: "service_started",
    port,
  }));
  process.stdout.write("\n");
});
