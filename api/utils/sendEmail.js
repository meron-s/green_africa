const nodemailer = require("nodemailer");
const axios = require("axios");

const sendEmail = async (options) => {
  const brevoApiKey = process.env.BREVO_API_KEY;
  const isDemoKey = !brevoApiKey || brevoApiKey.includes("demo-api-key");

  // Always log in development for instant visibility
  console.log(`\n================== [OUTGOING EMAIL] ==================`);
  console.log(`To: ${options.email}`);
  console.log(`Subject: ${options.subject}`);
  console.log(`Message Preview:\n${options.message}`);
  console.log(`=====================================================\n`);

  // 1. Try Brevo REST API if valid key is supplied
  if (!isDemoKey) {
    try {
      const brevoPayload = {
        sender: {
          name: process.env.BREVO_SENDER_NAME || "Agri E-Commerce",
          email: process.env.BREVO_SENDER_EMAIL || process.env.EMAIL_USER || "netsanettsegaye808@gmail.com",
        },
        to: [
          {
            email: options.email,
            name: options.name || "Customer/Merchant",
          },
        ],
        subject: options.subject,
        htmlContent: options.html || `<div style="font-family:sans-serif;line-height:1.5;">${(options.message || "").replace(/\n/g, "<br/>")}</div>`,
        textContent: options.message || "",
      };

      const response = await axios.post("https://api.brevo.com/v3/smtp/email", brevoPayload, {
        headers: {
          "api-key": brevoApiKey.trim(),
          "Content-Type": "application/json",
          accept: "application/json",
        },
        timeout: 10000,
      });

      console.log(`✅ [Brevo API] Email successfully sent to ${options.email}. MessageId: ${response.data?.messageId || "ok"}`);
      return { success: true, provider: "brevo", messageId: response.data?.messageId };
    } catch (brevoErr) {
      console.error(`⚠️ [Brevo API Error]:`, brevoErr.response?.data || brevoErr.message);
      // Fall through to nodemailer fallback
    }
  }

  // 2. Fallback to Nodemailer / Gmail if Brevo is not configured or fails
  if (process.env.EMAIL_USER && process.env.EMAIL_PASS) {
    try {
      const transporter = nodemailer.createTransport({
        service: "Gmail",
        auth: {
          user: process.env.EMAIL_USER,
          pass: process.env.EMAIL_PASS,
        },
      });

      const mailOptions = {
        from: process.env.EMAIL_USER,
        to: options.email,
        subject: options.subject,
        text: options.message,
        html: options.html || null,
      };

      await transporter.sendMail(mailOptions);
      console.log(`✅ [Nodemailer] Fallback email sent to ${options.email}`);
      return { success: true, provider: "nodemailer" };
    } catch (mailErr) {
      console.error(`⚠️ [Nodemailer Error]:`, mailErr.message);
    }
  }

  return { success: true, provider: "dev-console" };
};

module.exports = sendEmail;

