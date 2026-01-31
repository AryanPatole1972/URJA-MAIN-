const express = require("express");
const mongoose = require("mongoose");
const cors = require("cors");
const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());

// MongoDB connection
mongoose.connect(
  "mongodb+srv://harshitdb:/urja26",
  {
    useNewUrlParser: true,
    useUnifiedTopology: true,
  }
);

const db = mongoose.connection;
db.on("error", console.error.bind(console, "MongoDB connection error:"));
db.once("open", () => {
  console.log("Connected to MongoDB");
});

// Routes

app.get("/", (req, res) => {
  res.send("Urja 2026 Backend Running");
});

app.use("/api/auth", require("./routes/auth"));
app.use("/api/sports", require("./routes/sports"));
app.use("/api/teams", require("./routes/teams"));
app.use("/api/matches", require("./routes/matches"));
app.use("/api/history", require("./routes/history"));
app.use("/api/admin", require("./routes/admin"));

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
