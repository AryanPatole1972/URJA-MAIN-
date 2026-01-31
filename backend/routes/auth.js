const express = require("express");
const jwt = require("jsonwebtoken");
const User = require("../models/User");
const router = express.Router();

const JWT_SECRET = "your_jwt_secret"; // Change to env variable in production

// Register
router.post("/register", async (req, res) => {
  try {
    const { email, password, name } = req.body;
    const user = new User({ email, password, name });
    await user.save();
    res.status(201).json({ message: "User registered successfully" });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

// Login
router.post("/login", async (req, res) => {
  try {
    const { email, password } = req.body;
    console.log("loging");
    const user = await User.findOne({ email });
    console.log(user);
    if (!user) return res.status(400).json({ error: "User not found" });
    const isMatch = await user.comparePassword(password);
    if (!isMatch) return res.status(400).json({ error: "Invalid credentials" });
    const token = jwt.sign({ id: user._id, email: user.email }, JWT_SECRET, {
      expiresIn: "1d",
    });
    console.log("lst");
    res.json({
      token,
      user: { email: user.email, name: user.name, role: user.role },
    });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

module.exports = router;
