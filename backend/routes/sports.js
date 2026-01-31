const express = require("express");
const Sport = require("../models/Sport");
const router = express.Router();

// Get all sports
router.get("/", async (req, res) => {
  try {
    const sports = await Sport.find().sort({ createdAt: -1 });
    res.json(sports);
  } catch (error) {
    console.error("Get sports error:", error);
    res.status(500).json({ error: "Server error" });
  }
});

// Add a sport
router.post("/", async (req, res) => {
  try {
    const sport = new Sport({
      name: req.body.name,
      description: req.body.description,
    });
    console.log(req.body);
    await sport.save();
    res.status(201).json(sport);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

module.exports = router;
