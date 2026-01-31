const express = require("express");
const Match = require("../models/Match");
const router = express.Router();

// Get all matches
router.get("/", async (req, res) => {
  try {
    const matches = await Match.find()
      .populate("team1 team2 sport")
      .sort({ startTime: -1 });
    res.json(matches);
  } catch (error) {
    console.error("Get matches error:", error);
    res.status(500).json({ error: "Server error" });
  }
});

// Get live/active matches
router.get("/live", async (req, res) => {
  try {
    const liveMatches = await Match.find({
      status: { $in: ["live", "scheduled"] },
    })
      .populate("team1 team2 sport")
      .sort({ startTime: 1 });
    res.json(liveMatches);
  } catch (error) {
    console.error("Get live matches error:", error);
    res.status(500).json({ error: "Server error" });
  }
});

// Add a match
router.post("/", async (req, res) => {
  try {
    const match = new Match(req.body);
    await match.save();
    res.status(201).json(match);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

// Update score (for real-time updates, use Firestore in Flutter)
router.put("/:id/score", async (req, res) => {
  try {
    const match = await Match.findByIdAndUpdate(
      req.params.id,
      { score: req.body.score },
      { new: true }
    );
    res.json(match);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

module.exports = router;
