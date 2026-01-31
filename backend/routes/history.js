const express = require("express");
const Match = require("../models/Match");
const router = express.Router();

// Get match history
router.get("/:id/history", async (req, res) => {
  try {
    const match = await Match.findById(req.params.id);
    if (!match) return res.status(404).json({ error: "Match not found" });
    res.json(match.history);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

// Add history event
router.post("/:id/history", async (req, res) => {
  try {
    const match = await Match.findById(req.params.id);
    if (!match) return res.status(404).json({ error: "Match not found" });
    match.history.push({ event: req.body.event, timestamp: new Date() });
    await match.save();
    res.status(201).json(match.history);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

module.exports = router;
