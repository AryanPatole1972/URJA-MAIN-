const express = require("express");
const router = express.Router();
const jwt = require("jsonwebtoken");
const Admin = require("../models/Admin");
const Sport = require("../models/Sport");
const Team = require("../models/Team");
const Match = require("../models/Match");

// Middleware to verify admin token
const verifyAdminToken = async (req, res, next) => {
  try {
    console.log("object");
    const token = req.header("Authorization")?.replace("Bearer ", "");

    if (!token) {
      return res
        .status(401)
        .json({ error: "Access denied. No token provided." });
    }

    const decoded = jwt.verify(
      token,
      process.env.JWT_SECRET || "your-secret-key"
    );
    const admin = await Admin.findById(decoded.id);

    if (!admin || !admin.isActive) {
      return res
        .status(401)
        .json({ error: "Invalid token or admin account disabled." });
    }

    req.admin = admin;
    next();
  } catch (error) {
    res.status(401).json({ error: "Invalid token." });
  }
};

// Check permissions middleware
const checkPermission = (resource, action) => {
  return (req, res, next) => {
    const admin = req.admin;
    if (admin.permissions[resource] && admin.permissions[resource][action]) {
      next();
    } else {
      res.status(403).json({ error: "Permission denied." });
    }
  };
};

// Admin Authentication Routes
// POST /api/admin/login
router.post("/login", async (req, res) => {
  try {
    const { email, password } = req.body;

    // Validate input
    if (!email || !password) {
      return res.status(400).json({ error: "Email and password are required" });
    }

    // Find admin
    const admin = await Admin.findOne({ email: email.toLowerCase() });
    if (!admin) {
      return res.status(401).json({ error: "Invalid credentials" });
    }

    // Check if admin is active
    if (!admin.isActive) {
      return res.status(401).json({ error: "Account is disabled" });
    }

    // Verify password
    const isMatch = await admin.comparePassword(password);
    if (!isMatch) {
      return res.status(401).json({ error: "Invalid credentials" });
    }

    // Update last login
    admin.lastLogin = new Date();
    await admin.save();

    // Generate token
    const token = jwt.sign(
      { id: admin._id, role: admin.role },
      process.env.JWT_SECRET || "your-secret-key",
      { expiresIn: "7d" }
    );

    res.json({
      success: true,
      token,
      admin: {
        id: admin._id.toString(),
        name: admin.name,
        email: admin.email,
        role: admin.role,
        permissions: admin.permissions || {},
        createdAt: admin.createdAt || new Date(),
      },
    });
  } catch (error) {
    console.error("Admin login error:", error);
    res.status(500).json({ error: "Server error" });
  }
});

// POST /api/admin/create (for creating first admin or by super admin)
router.post("/create", async (req, res) => {
  try {
    const { name, email, password, role = "admin" } = req.body;

    // Validate input
    if (!name || !email || !password) {
      return res
        .status(400)
        .json({ error: "Name, email, and password are required" });
    }

    // Check if admin already exists
    const existingAdmin = await Admin.findOne({ email: email.toLowerCase() });
    if (existingAdmin) {
      return res
        .status(400)
        .json({ error: "Admin already exists with this email" });
    }

    // Create admin
    const admin = new Admin({
      name,
      email: email.toLowerCase(),
      password,
      role,
    });

    await admin.save();

    res.status(201).json({
      success: true,
      message: "Admin created successfully",
      admin: admin.toJSON(),
    });
  } catch (error) {
    console.error("Admin creation error:", error);
    res.status(500).json({ error: "Server error" });
  }
});

// GET /api/admin/profile
router.get("/profile", verifyAdminToken, (req, res) => {
  res.json({
    success: true,
    admin: req.admin.toJSON(),
  });
});

// Dashboard Stats
// GET /api/admin/dashboard/stats
router.get("/dashboard/stats", verifyAdminToken, async (req, res) => {
  try {
    const [totalSports, totalTeams, totalMatches, activeMatches] =
      await Promise.all([
        Sport.countDocuments(),
        Team.countDocuments(),
        Match.countDocuments(),
        Match.countDocuments({ status: "live" }),
      ]);

    res.json({
      success: true,
      stats: {
        totalSports,
        totalTeams,
        totalEvents: totalMatches, // Using matches as events
        totalMatches,
        activeMatches,
      },
    });
  } catch (error) {
    console.error("Dashboard stats error:", error);
    res.status(500).json({ error: "Server error" });
  }
});

// Sports Management Routes
// GET /api/admin/sports
router.get(
  "/sports",
  verifyAdminToken,
  checkPermission("sports", "read"),
  async (req, res) => {
    try {
      const sports = await Sport.find().sort({ createdAt: -1 });
      console.log("Sports fetched:", sports);
      res.json(sports); // Return array directly
    } catch (error) {
      console.error("Get sports error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// POST /api/admin/sports
router.post(
  "/sports",
  verifyAdminToken,
  checkPermission("sports", "create"),
  async (req, res) => {
    try {
      const { name, category, description } = req.body;
      console.log(req.body);
      if (!name || !category) {
        return res
          .status(400)
          .json({ error: "Name and category are required" });
      }

      const sport = new Sport({
        name,
        category,
        description,
      });

      await sport.save();
      res.status(201).json({ success: true, sport });
    } catch (error) {
      console.error("Create sport error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// PUT /api/admin/sports/:id
router.put(
  "/sports/:id",
  verifyAdminToken,
  checkPermission("sports", "update"),
  async (req, res) => {
    try {
      const { name, category, description } = req.body;

      const sport = await Sport.findByIdAndUpdate(
        req.params.id,
        { name, category, description },
        { new: true, runValidators: true }
      );

      if (!sport) {
        return res.status(404).json({ error: "Sport not found" });
      }

      res.json({ success: true, sport });
    } catch (error) {
      console.error("Update sport error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// DELETE /api/admin/sports/:id
router.delete(
  "/sports/:id",
  verifyAdminToken,
  checkPermission("sports", "delete"),
  async (req, res) => {
    try {
      const sport = await Sport.findByIdAndDelete(req.params.id);

      if (!sport) {
        return res.status(404).json({ error: "Sport not found" });
      }

      res.json({ success: true, message: "Sport deleted successfully" });
    } catch (error) {
      console.error("Delete sport error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// Teams Management Routes
// GET /api/admin/teams
router.get(
  "/teams",
  verifyAdminToken,
  checkPermission("teams", "read"),
  async (req, res) => {
    try {
      const teams = await Team.find().populate("sport").sort({ createdAt: -1 });
      console.log("Teams fetched with sport population:", teams);
      res.json(teams); // Return array directly
    } catch (error) {
      console.error("Get teams error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// POST /api/admin/teams
router.post(
  "/teams",
  verifyAdminToken,
  checkPermission("teams", "create"),
  async (req, res) => {
    try {
      const { name, sport, captain, description } = req.body;
      console.log("Create team request:", req.body);

      if (!name || !sport) {
        return res.status(400).json({ error: "Name and sport are required" });
      }

      const team = new Team({
        name,
        sport, // This should be the ObjectId
        captain,
        description,
      });

      await team.save();
      await team.populate("sport");

      res.status(201).json(team); // Return team directly
    } catch (error) {
      console.error("Create team error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// PUT /api/admin/teams/:id
router.put(
  "/teams/:id",
  verifyAdminToken,
  checkPermission("teams", "update"),
  async (req, res) => {
    try {
      const { name, sport, captain, description } = req.body;

      const team = await Team.findByIdAndUpdate(
        req.params.id,
        { name, sport, captain, description },
        { new: true, runValidators: true }
      ).populate("sport");

      if (!team) {
        return res.status(404).json({ error: "Team not found" });
      }

      res.json({ success: true, team });
    } catch (error) {
      console.error("Update team error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// DELETE /api/admin/teams/:id
router.delete(
  "/teams/:id",
  verifyAdminToken,
  checkPermission("teams", "delete"),
  async (req, res) => {
    try {
      const team = await Team.findByIdAndDelete(req.params.id);

      if (!team) {
        return res.status(404).json({ error: "Team not found" });
      }

      res.json({ success: true, message: "Team deleted successfully" });
    } catch (error) {
      console.error("Delete team error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// Matches Management Routes
// GET /api/admin/matches
router.get(
  "/matches",
  verifyAdminToken,
  checkPermission("matches", "read"),
  async (req, res) => {
    try {
      console.log("finding matches");
      const matches = await Match.find()
        .populate("team1 team2 sport")
        .sort({ startTime: -1 });
      console.log(matches);
      res.json({ success: true, matches });
    } catch (error) {
      console.error("Get matches error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// GET /api/admin/matches/active
router.get("/matches/active", verifyAdminToken, async (req, res) => {
  try {
    const activeMatches = await Match.find({
      status: { $in: ["live", "scheduled"] },
    })
      .populate("team1 team2 sport")
      .sort({ startTime: 1 });

    res.json({ success: true, matches: activeMatches });
  } catch (error) {
    console.error("Get active matches error:", error);
    res.status(500).json({ error: "Server error" });
  }
});

// POST /api/admin/matches
router.post(
  "/matches",
  verifyAdminToken,
  checkPermission("matches", "create"),
  async (req, res) => {
    try {
      const { team1Id, team2Id, sportId, startTime, venue, description } =
        req.body;

      console.log(req.body);

      if (!team1Id || !team2Id || !sportId || !startTime) {
        console.log("object hererere");
        return res
          .status(400)
          .json({ error: "Team1, Team2, sport, and start time are required" });
      }

      if (team1Id === team2Id) {
        console.log(" 2object");
        return res.status(400).json({ error: "Teams must be different" });
      }

      const match = new Match({
        team1: team1Id,
        team2: team2Id,
        sport: sportId,
        startTime: new Date(startTime),
        venue,
        description,
        status: "scheduled",
      });

      await match.save();
      await match.populate("team1 team2 sport");
      console.log("succes");
      res.status(201).json({ success: true, match });
    } catch (error) {
      console.error("Create match error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// PUT /api/admin/matches/:id/score
router.put(
  "/matches/:id/score",
  verifyAdminToken,
  checkPermission("liveScores", "update"),
  async (req, res) => {
    try {
      const { team1Score, team2Score } = req.body;

      if (team1Score === undefined || team2Score === undefined) {
        return res.status(400).json({ error: "Both team scores are required" });
      }

      const match = await Match.findByIdAndUpdate(
        req.params.id,
        {
          team1Score: parseInt(team1Score),
          team2Score: parseInt(team2Score),
          lastUpdated: new Date(),
        },
        { new: true, runValidators: true }
      ).populate("team1 team2 sport");

      if (!match) {
        return res.status(404).json({ error: "Match not found" });
      }

      res.json({ success: true, match });
    } catch (error) {
      console.error("Update score error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// PUT /api/admin/matches/:id/status
router.put(
  "/matches/:id/status",
  verifyAdminToken,
  checkPermission("matches", "update"),
  async (req, res) => {
    try {
      const { status } = req.body;

      if (!["scheduled", "live", "finished", "cancelled"].includes(status)) {
        return res.status(400).json({ error: "Invalid status" });
      }

      const match = await Match.findByIdAndUpdate(
        req.params.id,
        { status, lastUpdated: new Date() },
        { new: true, runValidators: true }
      ).populate("team1 team2 sport");

      if (!match) {
        return res.status(404).json({ error: "Match not found" });
      }

      res.json({ success: true, match });
    } catch (error) {
      console.error("Update match status error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// PUT /api/admin/matches/:id
router.put(
  "/matches/:id",
  verifyAdminToken,
  checkPermission("matches", "update"),
  async (req, res) => {
    try {
      const {
        team1Id,
        team2Id,
        sportId,
        startTime,
        venue,
        description,
        status,
      } = req.body;

      if (!team1Id || !team2Id || !sportId || !startTime) {
        return res
          .status(400)
          .json({ error: "Team1, Team2, sport, and start time are required" });
      }

      if (team1Id === team2Id) {
        return res.status(400).json({ error: "Teams must be different" });
      }

      if (!["scheduled", "live", "finished", "cancelled"].includes(status)) {
        return res.status(400).json({ error: "Invalid status" });
      }

      const match = await Match.findByIdAndUpdate(
        req.params.id,
        {
          team1: team1Id,
          team2: team2Id,
          sport: sportId,
          startTime: new Date(startTime),
          venue,
          description,
          status,
        },
        { new: true, runValidators: true }
      ).populate("team1 team2 sport");

      if (!match) {
        return res.status(404).json({ error: "Match not found" });
      }

      res.json({ success: true, match });
    } catch (error) {
      console.error("Update match error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

// DELETE /api/admin/matches/:id
router.delete(
  "/matches/:id",
  verifyAdminToken,
  checkPermission("matches", "delete"),
  async (req, res) => {
    try {
      const match = await Match.findByIdAndDelete(req.params.id);

      if (!match) {
        return res.status(404).json({ error: "Match not found" });
      }

      res.json({ success: true, message: "Match deleted successfully" });
    } catch (error) {
      console.error("Delete match error:", error);
      res.status(500).json({ error: "Server error" });
    }
  }
);

module.exports = router;
