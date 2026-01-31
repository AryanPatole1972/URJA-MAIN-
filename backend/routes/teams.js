const express = require("express");
const Team = require("../models/Team");
const router = express.Router();

// Get all teams
router.get("/", async (req, res) => {
  try {
    const teams = await Team.find().populate("sport").sort({ createdAt: -1 });
    res.json(teams);
  } catch (error) {
    console.error("Get teams error:", error);
    res.status(500).json({ error: "Server error" });
  }
});

// Add a team
router.post("/", async (req, res) => {
  try {
    const team = new Team(req.body);
    await team.save();
    res.status(201).json(team);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

module.exports = router;
