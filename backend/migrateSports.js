const mongoose = require("mongoose");
const Sport = require("./models/Sport");

// Connect to MongoDB
mongoose.connect("mongodb://localhost:27017/urja2026", {
  useNewUrlParser: true,
  useUnifiedTopology: true,
});

async function migrateSports() {
  try {
    console.log("🔄 Updating existing sports to add category field...");

    // Update all sports that don't have a category field
    const result = await Sport.updateMany(
      { category: { $exists: false } },
      { $set: { category: "general" } }
    );

    console.log(
      `✅ Updated ${result.modifiedCount} sports with default category 'general'`
    );

    // Show all sports after update
    const sports = await Sport.find();
    console.log("\n📋 All sports after migration:");
    sports.forEach((sport) => {
      console.log(`- ${sport.name} (${sport.category}): ${sport.description}`);
    });

    mongoose.connection.close();
    console.log("\n🎉 Migration completed successfully!");
  } catch (error) {
    console.error("❌ Migration failed:", error);
    mongoose.connection.close();
  }
}

migrateSports();
