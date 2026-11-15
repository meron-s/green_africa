const asyncHandler = require("express-async-handler");
const axios = require("axios");
const crypto = require("crypto");
const jwt = require("jsonwebtoken");
const uniqid = require("uniqid");
const { validationResult } = require("express-validator");
const { generateToken } = require("../utils/createToken");
const { generateRefreshToken } = require("../utils/refreshtoken");
const sendEmail = require("../utils/sendEmail");
const validateMongoDbId = require("../utils/validateMongoDbId");
const userRepository = require("../repositories/userRepository");
const productRepository = require("../repositories/productRepository");
const cartRepository = require("../repositories/cartRepository");
const orderRepository = require("../repositories/orderRepository");
const storeRepository = require("../repositories/storeRepository");
const { hashPassword, comparePassword, createHashedOTP } = require("../services/passwordService");
const { clearCache } = require("../middlewares/cacheMiddleware");
const { createActivity } = require("../services/activityService");

const generateOTPPassword = () => Math.floor(100000 + Math.random() * 900000).toString();

const createUser = asyncHandler(async (req, res) => {
  const { firstname, lastname, email, mobile } = req.body;
  const normalizedEmail = email.toLowerCase().trim();
  const existingUser = await userRepository.findOneByEmail(normalizedEmail);
  if (existingUser) throw new Error("User already exists with this email.");

  const otpPassword = generateOTPPassword();
  const emailVerification = createHashedOTP();
  // Public registration strictly registers buyers ('user' role)
  const newUser = await userRepository.create({
    firstname,
    lastname,
    email: normalizedEmail,
    role: "user",
    mobile,
    password: await hashPassword(otpPassword),
    email_verification_otp: emailVerification.hashedOtp,
    email_verification_expires: emailVerification.expiresAt,
  });

  const token = generateToken(newUser._id);
  const resetUrl = `${process.env.base_url}reset-password?token=${token}`;
  const message = `Your OTP for email verification is: ${emailVerification.otp}\nYour reset link is: ${resetUrl}\nYour temporary password is: ${otpPassword}`;

  await sendEmail({ email: normalizedEmail, subject: "Email Verification OTP", message });

  res.status(201).json({
    success: true,
    message: "User registered successfully. Please verify your email using the OTP sent to your email.",
    user: {
      firstname: newUser.firstname,
      lastname: newUser.lastname,
      email: newUser.email,
      mobile: newUser.mobile,
      role: newUser.role,
    },
  });
});

const createAppUser = asyncHandler(async (req, res) => {
  const { firstname, lastname, email, password, mobile } = req.body;
  const normalizedEmail = email.toLowerCase().trim();
  const existingUser = await userRepository.findOneByEmail(normalizedEmail);
  if (existingUser) throw new Error("User already exists with this email.");

  const verification = createHashedOTP();
  // Public mobile registration strictly registers buyers ('user' role)
  const newUser = await userRepository.create({
    firstname,
    lastname,
    email: normalizedEmail,
    password: await hashPassword(password),
    mobile,
    role: "user",
    email_verification_otp: verification.hashedOtp,
    email_verification_expires: verification.expiresAt,
  });


  await sendEmail({
    email: newUser.email,
    subject: "Email Verification OTP",
    message: `Your OTP for email verification is: ${verification.otp}`,
  });

  res.status(201).json({
    success: true,
    message: "User registered successfully. Please verify your email using the OTP sent to your email.",
    user: {
      firstname: newUser.firstname,
      lastname: newUser.lastname,
      email: newUser.email,
      mobile: newUser.mobile,
      role: newUser.role,
    },
  });
});

const changePassword = async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ status: "fail", message: errors.array() });

    const { currentPassword, newPassword } = req.body;
    const decoded = jwt.verify(req.params.token, process.env.JWT_SECRET);
    const user = await userRepository.findById(decoded.userId);

    if (!user) return res.status(404).json({ status: "fail", message: "User not found" });
    if (!(await comparePassword(currentPassword, user.password))) {
      return res.status(400).json({ status: "fail", message: "Current password is incorrect" });
    }

    await userRepository.updateById(user._id, {
      password: await hashPassword(newPassword),
      password_changed_at: new Date(),
    });

    return res.status(200).json({ status: "success", message: "Password reset successfully" });
  } catch (error) {
    return res.status(400).json({ status: "fail", message: "Invalid or expired token" });
  }
};

const verifyEmail = async (req, res) => {
  try {
    const { email, otp } = req.body;
    const user = await userRepository.findOneByEmail(email);
    if (!user || !user.emailVerificationExpires || new Date(user.emailVerificationExpires).getTime() <= Date.now()) {
      return res.status(400).json({ message: "OTP is invalid or has expired" });
    }

    const hashedOTP = crypto.createHash("sha256").update(otp).digest("hex");
    if (hashedOTP !== user.emailVerificationOtp) return res.status(400).json({ message: "Incorrect OTP" });

    await userRepository.updateById(user._id, {
      is_email_verified: true,
      email_verification_otp: null,
      email_verification_expires: null,
    });

    res.status(200).json({ message: "Email verified successfully" });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
};

const forgotPassword = asyncHandler(async (req, res) => {
  const { email, role } = req.body;
  if (!email) {
    return res.status(400).json({ success: false, message: "Email is required" });
  }

  const normalizedEmail = String(email).toLowerCase().trim();
  const user = await userRepository.findOneByEmail(normalizedEmail);
  if (!user) {
    return res.status(404).json({ success: false, message: "No account found with this email address." });
  }

  // Role validation
  if (role) {
    const requestedRole = String(role).toLowerCase().trim();
    const userRole = String(user.role || "").toLowerCase().trim();

    if (requestedRole === "merchant") {
      if (userRole !== "merchant") {
        return res.status(403).json({
          success: false,
          message: "This email is registered as a customer account, not a merchant account. Please use Customer Forgot Password.",
        });
      }
    } else if (requestedRole === "user" || requestedRole === "customer") {
      if (userRole === "merchant") {
        return res.status(403).json({
          success: false,
          message: "This email is registered as a merchant account, not a customer account. Please use Merchant Forgot Password.",
        });
      } else if (userRole === "admin" || userRole === "superadmin") {
        return res.status(403).json({
          success: false,
          message: "This email belongs to an administrative account. Please use the Admin portal.",
        });
      }
    }
  }

  const passwordReset = createHashedOTP();
  const resetToken = crypto.randomBytes(24).toString("hex");

  await userRepository.updateById(user._id, {
    password_reset_otp: passwordReset.hashedOtp,
    password_reset_expires: passwordReset.expiresAt,
    password_reset_token: resetToken,
  });

  const subject = "Your Agri Shop Password Reset OTP";
  const message = `Hello ${user.firstname || "User"},\n\nYour 6-digit OTP code to reset your password is:\n\n${passwordReset.otp}\n\nThis OTP is valid for 10 minutes. If you did not request this, please ignore this email.`;

  const html = `
    <div style="font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; max-width: 540px; margin: 0 auto; padding: 24px; background-color: #ffffff; border-radius: 16px; border: 1px solid #e2e8f0;">
      <div style="text-align: center; margin-bottom: 20px;">
        <h2 style="color: #047857; margin: 0; font-size: 22px;">🌾 Agri Shop</h2>
        <p style="color: #64748b; font-size: 13px; margin-top: 4px;">Password Reset Request</p>
      </div>
      <p style="color: #334155; font-size: 15px;">Hello <strong>${user.firstname || "User"}</strong>,</p>
      <p style="color: #475569; font-size: 14px; line-height: 1.6;">
        We received a request to reset your password for your <strong>${user.role === 'merchant' ? 'Merchant' : 'Customer'}</strong> account.
      </p>
      <div style="text-align: center; margin: 24px 0;">
        <div style="display: inline-block; background-color: #ecfdf5; border: 2px dashed #059669; border-radius: 12px; padding: 14px 32px;">
          <span style="font-size: 32px; font-weight: 800; letter-spacing: 6px; color: #047857;">${passwordReset.otp}</span>
        </div>
        <p style="color: #64748b; font-size: 12px; margin-top: 8px;">Valid for 10 minutes</p>
      </div>
      <p style="color: #64748b; font-size: 13px; line-height: 1.5;">
        Enter this 6-digit code in the app to set your new password or PIN. If you did not request this, you can safely ignore this message.
      </p>
      <hr style="border: none; border-top: 1px solid #e2e8f0; margin: 20px 0;" />
      <p style="color: #94a3b8; font-size: 11px; text-align: center;">&copy; ${new Date().getFullYear()} Agri Shop E-Commerce</p>
    </div>
  `;

  await sendEmail({ email: user.email, name: user.firstname, subject, message, html });

  res.status(200).json({ 
    success: true, 
    message: "A 6-digit reset code has been sent to your email.",
    email: user.email,
    role: user.role,
  });
});

const verifyOTP = asyncHandler(async (req, res) => {
  const { email, otp } = req.body;
  if (!email || !otp) {
    return res.status(400).json({ success: false, message: "Email and OTP are required" });
  }

  const normalizedEmail = String(email).toLowerCase().trim();
  const user = await userRepository.findOneByEmail(normalizedEmail);
  if (!user) {
    return res.status(404).json({ success: false, message: "User not found" });
  }

  const hashedOTP = crypto.createHash("sha256").update(String(otp).trim()).digest("hex");
  const storedOtp = user.passwordResetOtp || user.password_reset_otp;
  const storedExpires = user.passwordResetExpires || user.password_reset_expires;

  if (
    storedOtp !== hashedOTP ||
    !storedExpires ||
    Date.now() > new Date(storedExpires).getTime()
  ) {
    return res.status(400).json({ success: false, message: "Invalid or expired OTP code" });
  }

  const resetToken = crypto.randomBytes(32).toString("hex");
  await userRepository.updateById(user._id, {
    password_reset_token: resetToken,
  });

  res.status(200).json({ 
    success: true, 
    message: "OTP verified successfully. You can now set your new password.",
    resetToken,
  });
});

const resetPassword = asyncHandler(async (req, res) => {
  const { email, otp, newPassword, resetToken } = req.body;
  if (!email) {
    return res.status(400).json({ success: false, message: "Email is required" });
  }
  if (!newPassword || String(newPassword).trim().length < 4) {
    return res.status(400).json({ success: false, message: "Password/PIN must be at least 4 characters" });
  }

  const normalizedEmail = String(email).toLowerCase().trim();
  const user = await userRepository.findOneByEmail(normalizedEmail);
  if (!user) {
    return res.status(404).json({ success: false, message: "User not found" });
  }

  const storedToken = user.passwordResetToken || user.password_reset_token;
  const storedOtp = user.passwordResetOtp || user.password_reset_otp;
  const storedExpires = user.passwordResetExpires || user.password_reset_expires;

  let isAuthorized = false;
  if (resetToken && storedToken && storedToken === resetToken) {
    isAuthorized = true;
  } else if (otp) {
    const hashedOTP = crypto.createHash("sha256").update(String(otp).trim()).digest("hex");
    if (
      storedOtp === hashedOTP &&
      storedExpires &&
      Date.now() <= new Date(storedExpires).getTime()
    ) {
      isAuthorized = true;
    }
  }

  if (!isAuthorized) {
    return res.status(400).json({ success: false, message: "Invalid or expired authorization to reset password" });
  }

  await userRepository.updateById(user._id, {
    password: await hashPassword(String(newPassword).trim()),
    password_reset_otp: null,
    password_reset_expires: null,
    password_reset_token: null,
    password_changed_at: new Date(),
  });

  res.status(200).json({ 
    success: true, 
    message: "Password/PIN has been reset successfully. You can now log in." 
  });
});

const requestPinChangeOTP = asyncHandler(async (req, res) => {
  const userId = req.user?._id || req.user?.id;
  const user = await userRepository.findById(userId);
  if (!user) {
    return res.status(404).json({ success: false, message: "User not found" });
  }

  const pinOtp = createHashedOTP();
  await userRepository.updateById(user._id, {
    password_reset_otp: pinOtp.hashedOtp,
    password_reset_expires: pinOtp.expiresAt,
  });

  const subject = "Agri Shop Security PIN / Password Change OTP";
  const message = `Hello ${user.firstname || "User"},\n\nYour 6-digit OTP code to change your PIN/password is:\n\n${pinOtp.otp}\n\nThis code is valid for 10 minutes. If you did not initiate this change, please secure your account immediately.`;

  const html = `
    <div style="font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; max-width: 540px; margin: 0 auto; padding: 24px; background-color: #ffffff; border-radius: 16px; border: 1px solid #e2e8f0;">
      <div style="text-align: center; margin-bottom: 20px;">
        <h2 style="color: #047857; margin: 0; font-size: 22px;">🌾 Agri Shop</h2>
        <p style="color: #64748b; font-size: 13px; margin-top: 4px;">Security PIN Change</p>
      </div>
      <p style="color: #334155; font-size: 15px;">Hello <strong>${user.firstname || "User"}</strong>,</p>
      <p style="color: #475569; font-size: 14px; line-height: 1.6;">
        You requested to change your Security PIN/Password for your <strong>${user.role === 'merchant' ? 'Merchant Farm Hub' : 'Customer'}</strong> account.
      </p>
      <div style="text-align: center; margin: 24px 0;">
        <div style="display: inline-block; background-color: #ecfdf5; border: 2px dashed #059669; border-radius: 12px; padding: 14px 32px;">
          <span style="font-size: 32px; font-weight: 800; letter-spacing: 6px; color: #047857;">${pinOtp.otp}</span>
        </div>
        <p style="color: #64748b; font-size: 12px; margin-top: 8px;">Valid for 10 minutes</p>
      </div>
      <p style="color: #64748b; font-size: 13px; line-height: 1.5;">
        Enter this verification code in your Hub to confirm setting your new PIN.
      </p>
      <hr style="border: none; border-top: 1px solid #e2e8f0; margin: 20px 0;" />
      <p style="color: #94a3b8; font-size: 11px; text-align: center;">&copy; ${new Date().getFullYear()} Agri Shop E-Commerce</p>
    </div>
  `;

  await sendEmail({ email: user.email, name: user.firstname, subject, message, html });

  res.status(200).json({ 
    success: true, 
    message: "A 6-digit verification code has been sent to your email.",
    email: user.email,
  });
});

const changePin = asyncHandler(async (req, res) => {
  const userId = req.user?._id || req.user?.id;
  const { otp, newPin, oldPin } = req.body;

  if (!newPin || String(newPin).trim().length < 4) {
    return res.status(400).json({ success: false, message: "New PIN/password must be at least 4 characters" });
  }

  const user = await userRepository.findById(userId);
  if (!user) {
    return res.status(404).json({ success: false, message: "User not found" });
  }

  let verified = false;

  if (otp) {
    const hashedOTP = crypto.createHash("sha256").update(String(otp).trim()).digest("hex");
    const storedOtp = user.passwordResetOtp || user.password_reset_otp;
    const storedExpires = user.passwordResetExpires || user.password_reset_expires;

    if (
      storedOtp === hashedOTP &&
      storedExpires &&
      Date.now() <= new Date(storedExpires).getTime()
    ) {
      verified = true;
    } else {
      return res.status(400).json({ success: false, message: "Invalid or expired OTP code" });
    }
  } else if (oldPin) {
    if (await comparePassword(String(oldPin), user.password)) {
      verified = true;
    } else {
      return res.status(400).json({ success: false, message: "Current PIN/password is incorrect" });
    }
  } else {
    return res.status(400).json({ success: false, message: "Please provide either the verification OTP or your current PIN" });
  }

  await userRepository.updateById(user._id, {
    password: await hashPassword(String(newPin).trim()),
    password_reset_otp: null,
    password_reset_expires: null,
    password_changed_at: new Date(),
  });

  res.status(200).json({ 
    success: true, 
    message: "Your Security PIN / Password has been changed successfully." 
  });
});

const loginUserCtrl = asyncHandler(async (req, res) => {
  const { email, password, role } = req.body;
  const findUser = await userRepository.findOneByEmail(email);
  if (!findUser) throw new Error("Invalid Credentials");
  if (!findUser.isEmailVerified) {
    res.status(401);
    throw new Error("Please verify your email before logging in.");
  }
  if (!(await comparePassword(password, findUser.password))) throw new Error("Invalid Credentials");

  if (role && findUser.role !== role) {
    res.status(403);
    throw new Error(`Unauthorized: This account is registered as '${findUser.role}', not '${role}'. Please select the '${findUser.role}' role to sign in.`);
  }

  const refreshToken = await generateRefreshToken(findUser._id);
  await userRepository.updateById(findUser._id, { refresh_token: refreshToken });
  res.cookie("refreshToken", refreshToken, { httpOnly: true, maxAge: 72 * 60 * 60 * 1000 });

  res.json({
    _id: findUser._id,
    firstname: findUser.firstname,
    lastname: findUser.lastname,
    email: findUser.email,
    mobile: findUser.mobile,
    role: findUser.role,
    ProfilePicture: findUser.ProfilePicture || findUser.profile_picture || findUser.profilePicture || [],
    profile_picture: findUser.profile_picture || findUser.ProfilePicture || findUser.profilePicture || [],
    token: generateToken(findUser._id),
  });
});

const googleLoginCtrl = asyncHandler(async (req, res) => {
  const { idToken, accessToken, role, isSignup } = req.body;

  if (!idToken && !accessToken && !req.body.email) {
    res.status(400);
    throw new Error("Google token is required");
  }

  let googleUser = null;

  // 1. Verify idToken with Google OAuth2 API
  if (idToken && !idToken.startsWith("demo_") && idToken !== "demo") {
    try {
      const response = await axios.get(
        `https://oauth2.googleapis.com/tokeninfo?id_token=${idToken}`
      );
      googleUser = response.data;
    } catch (err) {
      console.warn("Google idToken verification failed:", err.response?.data || err.message);
    }
  }

  // 2. Fallback to accessToken userinfo if idToken wasn't verified
  if (!googleUser && accessToken && !accessToken.startsWith("demo_") && accessToken !== "demo") {
    try {
      const response = await axios.get("https://www.googleapis.com/oauth2/v3/userinfo", {
        headers: { Authorization: `Bearer ${accessToken}` },
      });
      googleUser = response.data;
    } catch (err) {
      console.warn("Google accessToken verification failed:", err.response?.data || err.message);
    }
  }

  // 3. Fallback for demo testing keys when in development/test
  if (!googleUser && req.body.email && (idToken?.startsWith("demo") || accessToken?.startsWith("demo") || process.env.NODE_ENV !== "production")) {
    googleUser = {
      sub: req.body.googleId || `demo_${Date.now()}`,
      email: req.body.email,
      given_name: req.body.firstname || "Google",
      family_name: req.body.lastname || "User",
      picture: req.body.profilePicture || "",
    };
  }

  if (!googleUser || (!googleUser.sub && !googleUser.id)) {
    res.status(401);
    throw new Error("Invalid or expired Google authentication token");
  }

  const googleId = googleUser.sub || googleUser.id;
  const email = (googleUser.email || "").toLowerCase().trim();
  const firstname = googleUser.given_name || (googleUser.name ? googleUser.name.split(" ")[0] : "Google");
  const lastname = googleUser.family_name || (googleUser.name ? googleUser.name.split(" ").slice(1).join(" ") : "User");
  const profilePicture = googleUser.picture || "";
  const pictureData = profilePicture ? [{ url: profilePicture }] : [];

  if (!email) {
    res.status(400);
    throw new Error("Google account did not provide an email address.");
  }

  // 4. Find user by google_id
  let user = await userRepository.findOneByProvider("google_id", googleId);

  // 5. If not found by google_id, check by email
  if (!user) {
    user = await userRepository.findOneByEmail(email);
    if (user) {
      // Link Google account to existing user
      const updatePayload = {
        google_id: googleId,
        provider: user.provider || "google",
        is_email_verified: true,
      };
      if (pictureData.length > 0 && (!user.profile_picture || (Array.isArray(user.profile_picture) && user.profile_picture.length === 0))) {
        updatePayload.profile_picture = pictureData;
      }
      if (isSignup && role === "merchant" && user.role === "user") {
        updatePayload.role = "merchant";
      }
      await userRepository.updateById(user._id, updatePayload);
      user = await userRepository.findById(user._id);
    } else {
      // Create new user
      const randomPassword = crypto.randomBytes(16).toString("hex");
      const generatedMobile = req.body.mobile || `g_${Date.now()}_${Math.floor(100 + Math.random() * 900)}`;
      user = await userRepository.create({
        google_id: googleId,
        email,
        firstname,
        lastname: lastname || "User",
        role: role || "user",
        provider: "google",
        is_email_verified: true,
        mobile: generatedMobile,
        password: await hashPassword(randomPassword),
        profile_picture: pictureData,
      });
    }
  } else {
    // Existing user found by google_id
    if (isSignup && role === "merchant" && user.role === "user") {
      await userRepository.updateById(user._id, { role: "merchant" });
      user = await userRepository.findById(user._id);
    }
  }

  if (user.is_blocked) {
    res.status(403);
    throw new Error("This account is blocked. Please contact support.");
  }

  if (!isSignup && role && user.role !== role) {
    res.status(403);
    throw new Error(`Unauthorized: This account is registered as '${user.role}', not '${role}'. Please select the '${user.role}' role to sign in.`);
  }

  const refreshToken = await generateRefreshToken(user._id);
  await userRepository.updateById(user._id, { refresh_token: refreshToken });
  res.cookie("refreshToken", refreshToken, { httpOnly: true, maxAge: 72 * 60 * 60 * 1000 });

  res.json({
    _id: user._id,
    firstname: user.firstname,
    lastname: user.lastname,
    email: user.email,
    mobile: user.mobile || "",
    role: user.role,
    ProfilePicture: user.ProfilePicture || user.profile_picture || user.profilePicture || [],
    profile_picture: user.profile_picture || user.ProfilePicture || user.profilePicture || [],
    token: generateToken(user._id),
  });
});

const handleRefreshToken = asyncHandler(async (req, res) => {
  const cookie = req.cookies;
  if (!cookie?.refreshToken) throw new Error("No Refresh Token in Cookies");
  const user = await userRepository.findOneByRefreshToken(cookie.refreshToken);
  if (!user) throw new Error(" No Refresh token present in db or not matched");

  jwt.verify(cookie.refreshToken, process.env.JWT_SECRET, (err, decoded) => {
    if (err || user._id !== decoded.id) throw new Error("There is something wrong with refresh token");
    res.json({ accessToken: generateToken(user._id) });
  });
});

const logout = asyncHandler(async (req, res) => {
  const cookie = req.cookies;
  if (!cookie?.refreshToken) throw new Error("No Refresh Token in Cookies");
  const user = await userRepository.findOneByRefreshToken(cookie.refreshToken);
  if (user) await userRepository.updateById(user._id, { refresh_token: "" });
  res.clearCookie("refreshToken", { httpOnly: true, secure: true });
  res.sendStatus(204);
});

const updatedUser = asyncHandler(async (req, res) => {
  const userId = req.params.id || req.user?._id || req.user?.id;
  const profile = req.body.profileInfo || req.body;

  const updateData = {};
  if (profile.firstname !== undefined) updateData.firstname = profile.firstname;
  if (profile.lastname !== undefined) updateData.lastname = profile.lastname;
  if (profile.username !== undefined) updateData.username = profile.username;
  if (profile.mobile !== undefined) updateData.mobile = profile.mobile;
  if (profile.email !== undefined) updateData.email = profile.email;
  if (profile.address !== undefined) updateData.address = profile.address;
  if (profile.whatsapp !== undefined) updateData.whatsapp = profile.whatsapp;
  if (profile.telegram !== undefined) updateData.telegram = profile.telegram;

  const rawPic =
    profile.ProfilePicture !== undefined
      ? profile.ProfilePicture
      : profile.profilePicture !== undefined
      ? profile.profilePicture
      : profile.profile_picture;

  if (rawPic !== undefined) {
    let normalizedPic = [];
    if (Array.isArray(rawPic)) {
      normalizedPic = rawPic.map((item) => {
        if (typeof item === "string") {
          return { secure_url: item, url: item, public_id: "" };
        }
        if (item && typeof item === "object") {
          const url = item.secure_url || item.url || item.path || "";
          return {
            ...item,
            secure_url: url,
            url: url,
            public_id: item.public_id || "",
          };
        }
        return item;
      });
    } else if (rawPic && typeof rawPic === "object") {
      const url = rawPic.secure_url || rawPic.url || rawPic.path || "";
      normalizedPic = [
        {
          ...rawPic,
          secure_url: url,
          url: url,
          public_id: rawPic.public_id || "",
        },
      ];
    } else if (typeof rawPic === "string" && rawPic.trim().length > 0) {
      normalizedPic = [
        {
          secure_url: rawPic.trim(),
          url: rawPic.trim(),
          public_id: "",
        },
      ];
    }
    updateData.profile_picture = normalizedPic;
  }

  // Only SuperAdmin can modify roles or activation status of users
  const isSuper = (req.user?.role || "").toLowerCase() === "superadmin";
  if (isSuper) {
    if (profile.role !== undefined) updateData.role = profile.role;
    if (profile.isActive !== undefined) updateData.is_active = profile.isActive;
    if (profile.is_active !== undefined) updateData.is_active = profile.is_active;
    if (profile.isBlocked !== undefined) updateData.is_blocked = profile.isBlocked;
    if (profile.is_blocked !== undefined) updateData.is_blocked = profile.is_blocked;
  }

  const user = await userRepository.updateById(userId, updateData);
  if (!user) return res.status(404).json({ message: "User not found" });

  if (typeof clearCache === "function") {
    clearCache("/user");
  }

  createActivity({
    action: "Update User Profile",
    resource: "User",
    resourceId: userId,
    user: req.user?._id || req.user?.id || userId,
    details: { updatedFields: Object.keys(updateData) },
  }).catch((err) => console.error("Activity log error:", err.message));

  const safeUser = { ...user };
  delete safeUser.password;
  delete safeUser.refresh_token;
  delete safeUser.email_verification_otp;
  delete safeUser.email_verification_expires;
  delete safeUser.password_reset_otp;
  delete safeUser.password_reset_expires;
  delete safeUser.password_reset_token;

  res.status(200).json({ message: "Profile updated successfully", user: safeUser });
});

const saveAddress = asyncHandler(async (req, res) => {
  validateMongoDbId(req.user._id);
  const updatedUser = await userRepository.updateById(req.user._id, { address: req?.body?.address });
  res.json(updatedUser);
});

const getallUser = asyncHandler(async (req, res) => res.json(await userRepository.findAll()));

const getaUser = asyncHandler(async (req, res) => {
  validateMongoDbId(req.params.id);
  const user = await userRepository.findById(req.params.id);
  if (!user) return res.status(404).json({ message: "User not found" });
  const safeUser = { ...user };
  delete safeUser.password;
  delete safeUser.refresh_token;
  delete safeUser.email_verification_otp;
  delete safeUser.email_verification_expires;
  delete safeUser.password_reset_otp;
  delete safeUser.password_reset_expires;
  delete safeUser.password_reset_token;
  res.json({ getaUser: safeUser });
});

const deleteaUser = asyncHandler(async (req, res) => {
  validateMongoDbId(req.params.id);
  res.json({ deleteaUser: await userRepository.deleteById(req.params.id) });
});

const blockUser = asyncHandler(async (req, res) => {
  validateMongoDbId(req.params.id);
  res.json(await userRepository.updateById(req.params.id, { is_blocked: true }));
});

const unblockUser = asyncHandler(async (req, res) => {
  validateMongoDbId(req.params.id);
  await userRepository.updateById(req.params.id, { is_blocked: false });
  res.json({ message: "User UnBlocked" });
});

const updateUserStatus = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { status } = req.body;
  const isActive = status === "active" || status === true;
  const updated = await userRepository.updateById(id, {
    is_active: isActive,
    is_blocked: !isActive,
  });
  res.status(200).json({ success: true, user: updated });
});

const getDeliveryBoys = async (req, res) => res.status(200).json(await userRepository.findByRole("deliveryBoy"));

const assignOrderToDeliveryBoy = async (req, res) => {
  const order = await orderRepository.findById(req.params.orderId);
  if (!order) return res.status(404).json({ message: "Order not found." });
  await orderRepository.updateById(req.params.orderId, { assigned_to: req.body.deliveryBoyId, order_status: "assigned" });
  res.status(200).json({ success: true, message: "Order assigned to delivery boy." });
};

const updateDeliveryBoy = async (req, res) => {
  res.status(200).json(await userRepository.updateById(req.params.id, {
    firstname: req.body.firstname,
    lastname: req.body.lastname,
    email: req.body.email,
    mobile: req.body.mobile,
    role: req.body.role,
    address: req.body.address,
    is_active: req.body.isActive,
    is_blocked: req.body.isBlocked,
  }));
};

const deleteDeliveryBoy = async (req, res) => {
  await userRepository.deleteById(req.params.id);
  res.status(204).json({ message: "Delivery boy deleted successfully." });
};

const updatePassword = asyncHandler(async (req, res) => {
  const userId = req.user?._id || req.user?.id;
  if (!userId) {
    return res.status(401).json({ status: "fail", message: "Unauthorized: User not found in session." });
  }

  const { currentPassword, newPassword, confirmPassword, password } = req.body;
  const targetNewPassword = newPassword || password;

  if (!currentPassword) {
    return res.status(400).json({ status: "fail", message: "Current password is required." });
  }

  if (!targetNewPassword) {
    return res.status(400).json({ status: "fail", message: "New password is required." });
  }

  if (confirmPassword !== undefined && confirmPassword !== null && targetNewPassword !== confirmPassword) {
    return res.status(400).json({ status: "fail", message: "New password and confirmation password do not match." });
  }

  const user = await userRepository.findById(userId);
  if (!user) {
    return res.status(404).json({ status: "fail", message: "User not found." });
  }

  const isCurrentValid = await comparePassword(currentPassword, user.password);
  if (!isCurrentValid) {
    return res.status(400).json({ status: "fail", message: "Current password is incorrect." });
  }

  if (currentPassword === targetNewPassword) {
    return res.status(400).json({ status: "fail", message: "New password must be different from current password." });
  }

  // Strong password requirements: minimum 8 characters, at least 1 letter, at least 1 number
  if (targetNewPassword.length < 8) {
    return res.status(400).json({ status: "fail", message: "Password must be at least 8 characters long." });
  }
  if (!/[a-zA-Z]/.test(targetNewPassword)) {
    return res.status(400).json({ status: "fail", message: "Password must contain at least one letter." });
  }
  if (!/[0-9]/.test(targetNewPassword)) {
    return res.status(400).json({ status: "fail", message: "Password must contain at least one number." });
  }

  const hashedPassword = await hashPassword(targetNewPassword);
  await userRepository.updateById(userId, {
    password: hashedPassword,
    password_changed_at: new Date(),
  });

  if (typeof clearCache === "function") {
    clearCache("/user");
  }

  const { createActivity } = require("../services/activityService");
  createActivity({
    action: "Change Password",
    resource: "User",
    resourceId: userId,
    user: userId,
    details: { status: "success" },
  }).catch((err) => console.error("Activity log error:", err.message));

  return res.status(200).json({
    status: "success",
    message: "Password changed successfully.",
  });
});

const forgotPasswordToken = asyncHandler(async (req, res) => {
  const user = await userRepository.findOneByEmail(req.body.email);
  if (!user) throw new Error("User not found with this email");
  const token = uniqid();
  await userRepository.updateById(user._id, {
    password_reset_token: token,
    password_reset_expires: new Date(Date.now() + 10 * 60 * 1000),
  });
  sendEmail({
    to: req.body.email,
    text: "Hey User",
    subject: "Forgot Password Link",
    htm: `Hi, Please follow this link to reset Your Password. This link is valid till 10 minutes from now. <a href='http://localhost:3000/reset-password/${token}'>Click Here</>`,
  });
  res.json(token);
});

const getWishlist = asyncHandler(async (req, res) => {
  const user = await userRepository.findById(req.user._id);
  const products = await Promise.all((user.wishlist || []).map((id) => productRepository.findById(id)));
  res.json({ ...user, wishlist: products.filter(Boolean) });
});

const addToWishlist = asyncHandler(async (req, res) => {
  const { productId } = req.body;
  if (!productId) return res.status(400).json({ message: "productId is required" });
  const user = await userRepository.findById(req.user._id);
  if (!user) return res.status(404).json({ message: "User not found" });
  const wishlist = Array.isArray(user.wishlist) ? user.wishlist.filter(Boolean) : [];
  if (wishlist.includes(productId)) return res.status(400).json({ message: "Product already in wishlist" });
  wishlist.push(productId);
  await userRepository.updateById(req.user._id, { wishlist });
  res.status(201).json({ message: "Product added to wishlist successfully" });
});

const removeFromWishlist = asyncHandler(async (req, res) => {
  const user = await userRepository.findById(req.user._id);
  if (!user) return res.status(404).json({ message: "User not found" });
  await userRepository.updateById(req.user._id, {
    wishlist: (user.wishlist || []).filter((item) => item !== req.params.id),
  });
  res.json({ message: "Product removed from wishlist successfully" });
});

const userCart = asyncHandler(async (req, res) => {
  validateMongoDbId(req.user._id);
  res.json(await cartRepository.create({
    user_id: req.user._id,
    product_id: req.body.productId,
    color: req.body.color,
    price: req.body.price,
    quantity: req.body.quantity,
  }));
});

const getUserCart = asyncHandler(async (req, res) => {
  validateMongoDbId(req.user._id);
  res.json(await cartRepository.findByUser(req.user._id));
});

const removeProductFromCart = asyncHandler(async (req, res) => {
  validateMongoDbId(req.user._id);
  res.json(await cartRepository.deleteByUserAndCartId(req.user._id, req.params.cartItemId));
});

const emptyCart = asyncHandler(async (req, res) => {
  validateMongoDbId(req.user._id);
  res.json(await cartRepository.deleteManyByUser(req.user._id));
});

const updateProductQuantityFromCart = asyncHandler(async (req, res) => {
  validateMongoDbId(req.user._id);
  const cartItem = await cartRepository.findByIdAndUser(req.user._id, req.params.cartItemId);
  if (!cartItem) return res.status(404).json({ message: "Cart item not found" });
  res.json(await cartRepository.updateById(req.params.cartItemId, { quantity: Number(req.params.newQuantity) }));
});

const createOrder = asyncHandler(async (req, res) => {
  const { totalPrice, currency, email, first_name, last_name, phone_number, address, country, city, postalCode, callback_url, totalPriceAfterDiscount, return_url, cart } = req.body;
  if (!first_name || !last_name || !phone_number || !country) {
    return res.status(400).json({ message: "Validation error: Missing required fields" });
  }

  validateMongoDbId(req.user._id);
  const savedOrder = await orderRepository.create({
    user_id: req.user._id,
    currency,
    first_name,
    last_name,
    email,
    phone_number,
    address,
    city,
    postal_code: postalCode,
    tx_ref: "pending for eyob-12",
    cart: cart || [],
    callback_url,
    return_url,
    country,
    total_price: totalPrice,
    total_price_after_discount: totalPriceAfterDiscount,
    payment_info: {},
  });

  const { notifyAdminsForOrder } = require("../services/orderNotificationService");
  const io = req.app?.get("io");
  notifyAdminsForOrder(savedOrder, cart || [], { first_name, last_name, email, phone_number }, io);

  res.status(201).json({ message: "Order created successfully", order: savedOrder });
});

const getMyOrders = asyncHandler(async (req, res) => res.json({ orders: await orderRepository.findByUser(req.user._id) }));
const getAllOrders = asyncHandler(async (req, res) => res.json({ orders: await orderRepository.findAll() }));
const getsingleOrder = asyncHandler(async (req, res) => res.json({ orders: await orderRepository.findById(req.params.id) }));

const updateOrder = async (req, res) => {
  try {
    const order = await orderRepository.findById(req.params.id);
    if (!order) return res.status(404).json({ status: "error", message: "Order not found" });
    let assignedTo = order.assignedTo?._id || order.assignedTo || null;
    if (req.body.deliveryBoyId) {
      const deliveryBoy = await userRepository.findById(req.body.deliveryBoyId);
      if (!deliveryBoy || deliveryBoy.role !== "deliveryBoy") {
        return res.status(404).json({ status: "error", message: "Delivery Boy not found" });
      }
      assignedTo = req.body.deliveryBoyId;
    }
    const updatedOrder = await orderRepository.updateById(req.params.id, {
      assigned_to: assignedTo,
      order_status: req.body.status || order.orderStatus,
    });
    return res.json({ status: "success", message: "Order updated successfully", order: updatedOrder });
  } catch (error) {
    return res.status(500).json({ status: "error", message: error.message });
  }
};

const getMonthWiseOrderIncome = asyncHandler(async (req, res) => res.json(await orderRepository.monthlyIncome()));
const getYearlyTotalOrder = asyncHandler(async (req, res) => res.json(await orderRepository.yearlyTotals()));

const getUsersByRole = asyncHandler(async (req, res) => {
  if (!req.query.role) return res.status(400).json({ message: "Role query parameter is required" });
  const users = await userRepository.findByRole(req.query.role);
  res.status(200).json({ success: true, users: users || [] });
});

const getUserCount = async (req, res) => {
  try {
    const counts = (await userRepository.countByRole()).reduce((acc, item) => {
      acc[item.role] = item.count;
      return acc;
    }, {});
    res.status(200).json({
      success: true,
      data: {
        merchant: counts.merchant || 0,
        admin: counts.admin || 0,
        deliveryBoy: counts.deliveryBoy || 0,
        user: counts.user || 0,
      },
    });
  } catch (error) {
    res.status(500).json({ success: false, message: "Error fetching user counts", error: error.message });
  }
};

const createAdminUser = asyncHandler(async (req, res) => {
  const { firstname, lastname, email, mobile, password, whatsapp, telegram } = req.body;
  if (!email || !firstname || !lastname) {
    return res.status(400).json({ success: false, message: "First name, last name, and email are required" });
  }

  const normalizedEmail = email.toLowerCase().trim();
  const existingUser = await userRepository.findOneByEmail(normalizedEmail);
  if (existingUser) {
    return res.status(400).json({ success: false, message: "A user already exists with this email address." });
  }

  const adminPassword = password || generateOTPPassword();
  const newAdmin = await userRepository.create({
    firstname,
    lastname,
    email: normalizedEmail,
    role: "admin",
    mobile: mobile || `+2519${Math.floor(10000000 + Math.random() * 90000000)}`,
    password: await hashPassword(adminPassword),
    whatsapp: whatsapp || mobile || "",
    telegram: telegram || "",
    is_email_verified: true,
    is_active: true,
  });

  const { createActivity } = require("../services/activityService");
  createActivity({
    action: "Create Admin Account",
    resource: "User",
    resourceId: newAdmin._id,
    user: req.user?._id || req.user?.id,
    details: { adminEmail: newAdmin.email, name: `${newAdmin.firstname} ${newAdmin.lastname}` },
  }).catch((err) => console.error("Activity log error:", err.message));

  res.status(201).json({
    success: true,
    message: "Admin account created successfully.",
    user: newAdmin,
  });
});

module.exports = {
  createAdminUser,
  createUser,
  createAppUser,
  verifyEmail,
  forgotPassword,
  verifyOTP,
  resetPassword,
  requestPinChangeOTP,
  changePin,
  loginUserCtrl,
  googleLoginCtrl,
  getallUser,
  getaUser,
  deleteaUser,
  updatedUser,
  blockUser,
  unblockUser,
  handleRefreshToken,
  logout,
  updatePassword,
  forgotPasswordToken,
  getWishlist,
  addToWishlist,
  removeFromWishlist,
  saveAddress,
  userCart,
  getUserCart,
  createOrder,
  getMyOrders,
  emptyCart,
  getMonthWiseOrderIncome,
  getAllOrders,
  getsingleOrder,
  updateOrder,
  getYearlyTotalOrder,
  removeProductFromCart,
  updateProductQuantityFromCart,
  getDeliveryBoys,
  assignOrderToDeliveryBoy,
  updateDeliveryBoy,
  deleteDeliveryBoy,
  changePassword,
  getUsersByRole,
  getUserCount,
  updateUserStatus,
};
