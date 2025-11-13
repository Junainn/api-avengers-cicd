const http = require("http");

const server = http.createServer((req, res) => {
  console.log("Request received:", req.url);
  if (req.url === "/health") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ status: "OK", timestamp: new Date().toISOString() }));
  } else {
    res.writeHead(200, { "Content-Type": "text/html" });
    res.end("<h1>Hello, World! Demo App</h1><p>App is running successfully.</p>");
  }
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
