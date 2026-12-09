"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.EmailService = void 0;
const dns_1 = __importDefault(require("dns"));
const net_1 = __importDefault(require("net"));
const nodemailer_1 = __importDefault(require("nodemailer"));
// Prefer IPv4 to avoid ENETUNREACH on networks without outbound IPv6 SMTP routing
dns_1.default.setDefaultResultOrder('ipv4first');
class EmailService {
    /**
     * Resolve a hostname explicitly to an IPv4 address so cloud containers without
     * IPv6 routing (e.g. Render) never attempt IPv6 connections (`ENETUNREACH :::0`).
     */
    static async resolveIpv4Host(host) {
        if (net_1.default.isIP(host))
            return host;
        try {
            const addresses = await dns_1.default.promises.resolve4(host);
            if (addresses && addresses.length > 0) {
                return addresses[0];
            }
        }
        catch (err) {
            console.warn(`[Email] IPv4 DNS resolve4 fallback for ${host}: ${err.message}`);
        }
        return host;
    }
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
        const connectHost = await EmailService.resolveIpv4Host(host);
        const configuredPort = parseInt(process.env.EMAIL_PORT || '465', 10);
        const isGmail = host.toLowerCase().includes('gmail');
        const candidatePorts = Array.from(new Set((isGmail ? [465, configuredPort, 587] : [configuredPort, 465, 587, 2525]).filter((p) => Number.isFinite(p) && p > 0)));
        const smtpErrors = [];
        for (const port of candidatePorts) {
            try {
                console.log(`[Email] Attempting Nodemailer SMTP (${host} [${connectHost}]:${port}, secure=${port === 465}) → ${to}`);
                const transporter = nodemailer_1.default.createTransport({
                    host: connectHost,
                    port,
                    secure: port === 465,
                    auth: { user: senderEmail, pass: emailPass },
                    tls: { servername: host, rejectUnauthorized: false },
                    connectionTimeout: 7000,
                    greetingTimeout: 7000,
                    socketTimeout: 9000,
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
        const joined = smtpErrors.join(' ; ');
        if (/timeout/i.test(joined) && candidatePorts.every((p) => p === 465 || p === 587 || p === 25)) {
            throw new Error(`${joined}. Outbound SMTP ports 465/587 are blocked or unreachable from this server (e.g., Render free tier blocks outbound SMTP ports 25/465/587). Use an SMTP relay on port 2525, run the backend where ports 465/587 are open, or configure EMAIL_WEBHOOK_URL.`);
        }
        throw new Error(joined);
    }
    /**
     * Send an OTP verification code to the given email address using Nodemailer SMTP.
     */
    static async sendOtp(email, otp) {
        const year = new Date().getFullYear();
        const subject = 'Your FreshCart Verification Code';
        const text = `Your FreshCart OTP is ${otp}. It expires in 10 minutes.`;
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
        const webhookUrl = process.env.EMAIL_WEBHOOK_URL?.replace(/^["']|["']$/g, '').trim();
        const sendgridKey = process.env.SENDGRID_API_KEY?.replace(/^["']|["']$/g, '').trim();
        const resendKey = process.env.RESEND_API_KEY?.replace(/^["']|["']$/g, '').trim();
        const resendFrom = process.env.RESEND_FROM_EMAIL?.replace(/^["']|["']$/g, '').trim();
        const errors = [];
        // ── 1. Primary: Standard Nodemailer SMTP (Gmail / Custom SMTP Host) ────────
        try {
            await EmailService.sendViaSmtp(senderEmail, email, subject, html, text);
            return;
        }
        catch (smtpErr) {
            const msg = `Nodemailer SMTP failed: ${smtpErr.message}`;
            console.error(`[Email] ⚠️ ${msg}`);
            errors.push(msg);
        }
        // ── Helper: 6s timeout fetch for optional HTTPS fallbacks ──
        const fetchWithTimeout = async (url, options) => {
            const controller = new AbortController();
            const id = setTimeout(() => controller.abort(), 6000);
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
        // ── 2. Optional HTTPS Email Webhook (e.g. Google Apps Script Gmail relay) ─
        if (webhookUrl) {
            try {
                console.log(`[Email] Attempting EMAIL_WEBHOOK_URL → ${email}`);
                const r = await fetchWithTimeout(webhookUrl, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ to: email, subject, html, text }),
                });
                if (r.ok) {
                    console.log(`[Email] ✅ Webhook relay sent OTP email to ${email}`);
                    return;
                }
                const errTxt = await r.text();
                errors.push(`Webhook returned ${r.status}: ${errTxt}`);
            }
            catch (err) {
                errors.push(`Webhook exception: ${err.message}`);
            }
        }
        // ── 3. Optional SendGrid HTTP API ────────────────────────────────────────
        if (sendgridKey) {
            try {
                console.log(`[Email] Attempting SendGrid HTTP API → ${email}`);
                const r = await fetchWithTimeout('https://api.sendgrid.com/v3/mail/send', {
                    method: 'POST',
                    headers: { 'Authorization': `Bearer ${sendgridKey}`, 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        personalizations: [{ to: [{ email }] }],
                        from: { email: senderEmail, name: 'FreshCart Grocery' },
                        subject,
                        content: [{ type: 'text/html', value: html }],
                    }),
                });
                if (r.ok) {
                    console.log(`[Email] ✅ SendGrid successfully sent OTP email to ${email}`);
                    return;
                }
                const errTxt = await r.text();
                errors.push(`SendGrid returned ${r.status}: ${errTxt}`);
            }
            catch (err) {
                errors.push(`SendGrid exception: ${err.message}`);
            }
        }
        // ── 4. Optional Resend HTTP API (only when custom verified domain is set) ─
        if (resendKey && resendFrom) {
            try {
                console.log(`[Email] Attempting Resend HTTP API → ${email}`);
                const r = await fetchWithTimeout('https://api.resend.com/emails', {
                    method: 'POST',
                    headers: { 'Authorization': `Bearer ${resendKey}`, 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        from: resendFrom,
                        to: [email],
                        subject,
                        html,
                    }),
                });
                if (r.ok) {
                    console.log(`[Email] ✅ Resend successfully sent OTP email to ${email}`);
                    return;
                }
                const errTxt = await r.text();
                errors.push(`Resend returned ${r.status}: ${errTxt}`);
            }
            catch (err) {
                errors.push(`Resend exception: ${err.message}`);
            }
        }
        throw new Error(errors.join(' | '));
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
