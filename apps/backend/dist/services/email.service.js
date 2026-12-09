"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.EmailService = void 0;
const dns_1 = __importDefault(require("dns"));
const nodemailer_1 = __importDefault(require("nodemailer"));
// Prefer IPv4 to avoid ENETUNREACH on networks without outbound IPv6 SMTP routing
dns_1.default.setDefaultResultOrder('ipv4first');
class EmailService {
    /**
     * Send an email via Nodemailer SMTP, trying the configured port and falling back
     * between SMTPS (465) and STARTTLS (587) if a port is blocked by the network.
     */
    static async sendViaSmtp(senderEmail, to, subject, html, text) {
        const emailPass = (process.env.EMAIL_PASS || '').replace(/^["']|["']$/g, '').trim();
        if (!senderEmail || !emailPass) {
            throw new Error('EMAIL_USER or EMAIL_PASS is not configured');
        }
        const host = (process.env.EMAIL_HOST || 'smtp.gmail.com').replace(/^["']|["']$/g, '').trim();
        const configuredPort = parseInt(process.env.EMAIL_PORT || '465', 10);
        const candidatePorts = Array.from(new Set([configuredPort, 465, 587].filter((p) => Number.isFinite(p) && p > 0)));
        const smtpErrors = [];
        for (const port of candidatePorts) {
            try {
                console.log(`[Email] Attempting Nodemailer SMTP (${host}:${port}, secure=${port === 465}) → ${to}`);
                const transporter = nodemailer_1.default.createTransport({
                    host,
                    port,
                    secure: port === 465,
                    auth: { user: senderEmail, pass: emailPass },
                    tls: { rejectUnauthorized: false },
                    connectionTimeout: 6000,
                    greetingTimeout: 6000,
                    socketTimeout: 8000,
                });
                await transporter.sendMail({
                    from: `"FreshCart Grocery" <${senderEmail}>`,
                    to,
                    subject,
                    html,
                    text,
                });
                console.log(`[Email] ✅ Nodemailer SMTP sent to ${to} via ${host}:${port}`);
                return;
            }
            catch (err) {
                const msg = `${host}:${port} failed: ${err.message}`;
                console.error(`[Email] ⚠️ ${msg}`);
                smtpErrors.push(msg);
            }
        }
        throw new Error(smtpErrors.join(' ; '));
    }
    /**
     * Send an OTP verification code to the given email address.
     */
    static async sendOtp(email, otp) {
        const year = new Date().getFullYear();
        const html = `
      <div style="font-family:'Segoe UI',Arial,sans-serif;max-width:480px;margin:auto;padding:32px;border:1px solid #e0e0e0;border-radius:12px;">
        <h2 style="color:#1a1a2e;margin-bottom:8px;">🛒 FreshCart</h2>
        <p style="color:#555;font-size:15px;">Your one-time verification code:</p>
        <div style="background:linear-gradient(135deg,#16a34a,#22c55e);color:#fff;font-size:36px;font-weight:700;letter-spacing:10px;text-align:center;padding:20px;border-radius:10px;margin:24px 0;">${otp}</div>
        <p style="color:#888;font-size:13px;">Expires in <strong>10 minutes</strong>. If you did not request this, ignore this email.</p>
        <hr style="border:none;border-top:1px solid #eee;margin:24px 0;"/>
        <p style="color:#aaa;font-size:11px;text-align:center;">&copy; ${year} FreshCart Grocery</p>
      </div>`;
        const senderEmail = (process.env.EMAIL_USER || 'sai17042004@gmail.com').replace(/^["']|["']$/g, '').trim();
        const brevoKey = process.env.BREVO_API_KEY?.replace(/^["']|["']$/g, '').trim();
        const sendgridKey = process.env.SENDGRID_API_KEY?.replace(/^["']|["']$/g, '').trim();
        const resendKey = process.env.RESEND_API_KEY?.replace(/^["']|["']$/g, '').trim();
        const errors = [];
        // ── Helper: 5s timeout fetch ──
        const fetchWithTimeout = async (url, options) => {
            const controller = new AbortController();
            const id = setTimeout(() => controller.abort(), 5000);
            try {
                const response = await fetch(url, { ...options, signal: controller.signal });
                clearTimeout(id);
                return response;
            }
            catch (err) {
                clearTimeout(id);
                throw err;
            }
        };
        // ── 1. Brevo HTTP API ────────────
        if (brevoKey) {
            const candidateSenders = Array.from(new Set([
                process.env.BREVO_SENDER_EMAIL?.replace(/^["']|["']$/g, '').trim(),
                senderEmail,
                'karnati.saisomasekharreddy@gmail.com',
                'sai17042004@gmail.com',
            ].filter(Boolean)));
            for (const sEmail of candidateSenders) {
                try {
                    console.log(`[Email] Attempting Brevo HTTP API (sender: ${sEmail}) → ${email}`);
                    const r = await fetchWithTimeout('https://api.brevo.com/v3/smtp/email', {
                        method: 'POST',
                        headers: { 'api-key': brevoKey, 'Content-Type': 'application/json' },
                        body: JSON.stringify({
                            sender: { name: 'FreshCart Grocery', email: sEmail },
                            to: [{ email }],
                            subject: 'Your FreshCart Verification Code',
                            htmlContent: html,
                        }),
                    });
                    if (r.ok) {
                        console.log(`[Email] ✅ Brevo successfully sent OTP email to ${email} via ${sEmail}`);
                        return;
                    }
                    const errTxt = await r.text();
                    const msg = `Brevo (${sEmail}) returned ${r.status}: ${errTxt}`;
                    console.error(`[Email] ⚠️ ${msg}`);
                    errors.push(msg);
                }
                catch (err) {
                    const msg = `Brevo exception (${sEmail}): ${err.message}`;
                    console.error(`[Email] ⚠️ ${msg}`);
                    errors.push(msg);
                }
            }
        }
        // ── 2. SendGrid HTTP API ─────────────────────────────────────────────────
        if (sendgridKey) {
            try {
                console.log(`[Email] Attempting SendGrid HTTP API → ${email}`);
                const r = await fetchWithTimeout('https://api.sendgrid.com/v3/mail/send', {
                    method: 'POST',
                    headers: { 'Authorization': `Bearer ${sendgridKey}`, 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        personalizations: [{ to: [{ email }] }],
                        from: { email: senderEmail, name: 'FreshCart Grocery' },
                        subject: 'Your FreshCart Verification Code',
                        content: [{ type: 'text/html', value: html }],
                    }),
                });
                if (r.ok) {
                    console.log(`[Email] ✅ SendGrid successfully sent OTP email to ${email}`);
                    return;
                }
                const errTxt = await r.text();
                const msg = `SendGrid returned ${r.status}: ${errTxt}`;
                console.error(`[Email] ⚠️ ${msg}`);
                errors.push(msg);
            }
            catch (err) {
                const msg = `SendGrid exception: ${err.message}`;
                console.error(`[Email] ⚠️ ${msg}`);
                errors.push(msg);
            }
        }
        // ── 3. Resend HTTP API ───────────────────────────────────────────────────
        if (resendKey) {
            try {
                console.log(`[Email] Attempting Resend HTTP API → ${email}`);
                const r = await fetchWithTimeout('https://api.resend.com/emails', {
                    method: 'POST',
                    headers: { 'Authorization': `Bearer ${resendKey}`, 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        from: 'FreshCart <onboarding@resend.dev>',
                        to: [email],
                        subject: 'Your FreshCart Verification Code',
                        html,
                    }),
                });
                if (r.ok) {
                    console.log(`[Email] ✅ Resend successfully sent OTP email to ${email}`);
                    return;
                }
                const errTxt = await r.text();
                const msg = `Resend returned ${r.status}: ${errTxt}`;
                console.error(`[Email] ⚠️ ${msg}`);
                errors.push(msg);
            }
            catch (err) {
                const msg = `Resend exception: ${err.message}`;
                console.error(`[Email] ⚠️ ${msg}`);
                errors.push(msg);
            }
        }
        // ── 4. Standard Nodemailer SMTP (Gmail / Custom Host) ───────────────────
        try {
            await EmailService.sendViaSmtp(senderEmail, email, 'Your FreshCart Verification Code', html, `Your FreshCart OTP is ${otp}. It expires in 10 minutes.`);
            return;
        }
        catch (smtpErr) {
            const msg = `Nodemailer SMTP failed: ${smtpErr.message}`;
            console.error(`[Email] ⚠️ ${msg}`);
            errors.push(msg);
        }
        const aggregatedError = errors.join(' | ');
        throw new Error(`All email delivery options failed. Errors: ${aggregatedError}`);
    }
    /**
     * Send a "new device detected" alert email.
     */
    static async sendNewDeviceAlert(email) {
        const senderEmail = (process.env.EMAIL_USER || 'sai17042004@gmail.com').replace(/^["']|["']$/g, '').trim();
        const html = `
      <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 480px; margin: auto; padding: 32px; border: 1px solid #e0e0e0; border-radius: 12px;">
        <h2 style="color: #1a1a2e;">🔔 New Device Login</h2>
        <p style="color: #555; font-size: 15px;">We noticed a login attempt from a new device. If this was you, please verify using the OTP we sent. If not, secure your account immediately.</p>
        <hr style="border: none; border-top: 1px solid #eee; margin: 24px 0;" />
        <p style="color: #aaa; font-size: 11px; text-align: center;">&copy; ${new Date().getFullYear()} FreshCart Grocery.</p>
      </div>
    `;
        await EmailService.sendViaSmtp(senderEmail, email, '⚠️ New Device Detected on Your FreshCart Account', html, 'A login attempt from a new device was detected on your FreshCart account.');
    }
}
exports.EmailService = EmailService;
