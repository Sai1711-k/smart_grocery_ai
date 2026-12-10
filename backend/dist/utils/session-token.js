"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.issueSessionToken = issueSessionToken;
exports.verifySessionToken = verifySessionToken;
const crypto_1 = __importDefault(require("crypto"));
const getSecret = () => process.env.SESSION_SECRET ||
    process.env.SUPABASE_SERVICE_ROLE_KEY ||
    'freshcart-session-signing-key-2026';
function issueSessionToken(user, ttlMs = 7 * 24 * 60 * 60 * 1000) {
    const payload = {
        id: user.id,
        email: (user.email || '').toLowerCase(),
        full_name: user.full_name || '',
        role: user.role || 'user',
        phone: user.phone || '',
        exp: Date.now() + ttlMs,
    };
    const encoded = Buffer.from(JSON.stringify(payload), 'utf8').toString('base64url');
    const sig = crypto_1.default.createHmac('sha256', getSecret()).update(encoded).digest('base64url');
    return `fc1.${encoded}.${sig}`;
}
function verifySessionToken(token) {
    try {
        if (!token || !token.startsWith('fc1.'))
            return null;
        const parts = token.split('.');
        if (parts.length !== 3)
            return null;
        const [, encoded, sig] = parts;
        const expected = crypto_1.default.createHmac('sha256', getSecret()).update(encoded).digest('base64url');
        const a = Buffer.from(sig);
        const b = Buffer.from(expected);
        if (a.length !== b.length || !crypto_1.default.timingSafeEqual(a, b))
            return null;
        const parsed = JSON.parse(Buffer.from(encoded, 'base64url').toString('utf8'));
        if (!parsed || !parsed.email || (parsed.exp && Date.now() > Number(parsed.exp))) {
            return null;
        }
        return {
            id: parsed.id,
            email: parsed.email,
            full_name: parsed.full_name,
            role: parsed.role || 'user',
            phone: parsed.phone,
        };
    }
    catch {
        return null;
    }
}
