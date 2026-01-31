const mongoose = require("mongoose");
const Admin = require("./models/Admin");

// Connect to MongoDB
mongoose.connect(
  "mongodb+srv://<username>:<password>@cluster0.wfol5.mongodb.net/urja26",
  {
    useNewUrlParser: true,
    useUnifiedTopology: true,
  }
);

async function createFirstAdmin() {
  try {
    // Check if any admin already exists
    const existingAdmin = await Admin.findOne();

    if (existingAdmin) {
      console.log("Admin already exists. Current admins:");
      const admins = await Admin.find().select("name email role");
      console.table(
        admins.map((admin) => ({
          Name: admin.name,
          Email: admin.email,
          Role: admin.role,
        }))
      );
      return;
    }

    // Create first super admin
    const admin = new Admin({
      name: "Super Admin",
      email: "admin@urja2026.com",
      password: "admin123",
      role: "super_admin",
    });

    await admin.save();

    console.log("✅ First admin created successfully!");
    console.log("📧 Email: admin@urja2026.com");
    console.log("🔑 Password: admin123");
    console.log("⚠️  Please change the password after first login!");

    // Create a regular admin as well
    const regularAdmin = new Admin({
      name: "Event Admin",
      email: "events@urja2026.com",
      password: "events123",
      role: "admin",
    });

    await regularAdmin.save();

    console.log("\n✅ Event admin created successfully!");
    console.log("📧 Email: events@urja2026.com");
    console.log("🔑 Password: events123");
  } catch (error) {
    console.error("❌ Error creating admin:", error.message);
  } finally {
    mongoose.connection.close();
  }
}

createFirstAdmin();
