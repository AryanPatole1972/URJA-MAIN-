const mongoose = require("mongoose");

const SportSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, unique: true },
    description: { type: String },
    category: { type: String, default: "general" },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model("Sport", SportSchema);
