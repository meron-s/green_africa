const { generateToken } = require("../utils/createToken");
const sendVerificationEmail = require("../utils/emailSend");
const userRepository = require("../repositories/userRepository");
const { hashPassword } = require("../services/passwordService");
const { createActivity } = require("../services/activityService");

const registerUser = async (req, res) => {
  try {
    const { firstName, lastName, firstname, lastname, email, role, mobile, whatsapp, telegram } = req.body;
    const resolvedFirst = firstName || firstname;
    const resolvedLast = lastName || lastname;
    const targetRole = (role || "").toLowerCase() === "admin" ? "admin" : "admin"; // strictly Admin creation

    const existingUser = await userRepository.findOneByEmail(email);
    if (existingUser) {
      return res.status(400).json({ error: "User already exists." });
    }

    const newUser = await userRepository.create({
      firstname: resolvedFirst,
      lastname: resolvedLast,
      email,
      role: targetRole,
      mobile: mobile || `${Date.now()}`,
      whatsapp: whatsapp || mobile || "",
      telegram: telegram || "",
      password: await hashPassword(`${Date.now()}`),
      is_email_verified: false,
      email_verification_expires: new Date(Date.now() + 24 * 60 * 60 * 1000),
    });

    createActivity({
      action: "Create Admin Account",
      resource: "User",
      resourceId: newUser._id,
      user: req.user?._id || req.user?.id,
      details: { email: newUser.email, name: `${newUser.firstname} ${newUser.lastname}` },
    }).catch((err) => console.error("Activity log error:", err.message));

    const resetUrl = `${process.env.BASE_URL}/reset-password?token=${generateToken(newUser._id)}`;
    await sendVerificationEmail(newUser.email, resetUrl);

    res.status(201).json({ message: "Admin registered. Verification email has been sent.", user: newUser });
  } catch (error) {
    res.status(500).json({ error: "Error registering user." });
  }
};

module.exports = { registerUser };
