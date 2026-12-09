import dns from 'dns';
import net from 'net';
import nodemailer from 'nodemailer';
import dotenv from 'dotenv';

dotenv.config();
dns.setDefaultResultOrder('ipv4first');

let transporterInstance: nodemailer.Transporter | null = null;

export const getTransporter = async () => {
  if (transporterInstance) return transporterInstance;

  const host = (process.env.EMAIL_HOST || 'smtp.gmail.com').replace(/^["']|["']$/g, '').trim();
  const port = Number(process.env.EMAIL_PORT) || 465;
  const user = (process.env.EMAIL_USER || '').replace(/^["']|["']$/g, '').trim();
  const pass = (process.env.EMAIL_PASS || '').replace(/^["']|["']$/g, '').trim();

  if (!host || !user || !pass) {
    throw new Error('SMTP not configured. Set EMAIL_HOST, EMAIL_USER, EMAIL_PASS in .env');
  }

  let connectHost = host;
  if (!net.isIP(host)) {
    try {
      const ips = await dns.promises.resolve4(host);
      if (ips.length > 0) connectHost = ips[0];
    } catch {}
  }

  console.log(`[Email] Creating SMTP transporter: ${user} @ ${host} [${connectHost}]:${port}`);

  transporterInstance = nodemailer.createTransport({
    host: connectHost,
    port,
    secure: port === 465,
    auth: { user, pass },
    tls: { servername: host, rejectUnauthorized: false },
    connectionTimeout: 7000,
    greetingTimeout: 7000,
    socketTimeout: 9000,
  } as any);

  // Verify the connection works
  try {
    await transporterInstance.verify();
    console.log('[Email] SMTP connection verified successfully!');
  } catch (err: any) {
    console.error('[Email] SMTP verification failed:', err.message);
    transporterInstance = null; // Reset so next call retries
    throw new Error('SMTP connection failed: ' + err.message);
  }

  return transporterInstance;
};

// Force reset the transporter (useful after .env changes)
export const resetTransporter = () => {
  transporterInstance = null;
};
