const http = require("node:http");
const fs = require("node:fs");
const path = require("node:path");
const { total } = require("./lib/price");

http.createServer((req, res) => {
  const url = new URL(req.url, "http://localhost");
  if (url.pathname === "/total") {
    res.setHeader("content-type", "application/json; charset=utf-8");
    return res.end(JSON.stringify({ total: total(url.searchParams.get("item"), Number(url.searchParams.get("qty"))) }));
  }
  res.setHeader("content-type", "text/html; charset=utf-8");
  res.end(fs.readFileSync(path.join(__dirname, "public", "index.html")));
}).listen(process.env.PORT || 3000);
