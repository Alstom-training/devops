const express = require("express");

const app = express();

app.get("/", (req, res) => {
  res.json({ app: "inventory-app", language: "node", env: process.env.APP_ENV || "dev" });
});

app.listen(3000, () => console.log("inventory-app listening on port 3000"));
