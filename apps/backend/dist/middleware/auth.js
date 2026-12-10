"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.requireAdmin = exports.requireAuth = void 0;
const supabase_1 = require("../config/supabase");
const session_token_1 = require("../utils/session-token");
const requireAuth = async (req, res, next) => {
    try {
        const authHeader = req.headers.authorization;
        const queryToken = req.method === 'GET' && typeof req.query.token === 'string' ? req.query.token : '';
        const token = authHeader && authHeader.startsWith('Bearer ')
            ? authHeader.split(' ')[1]
            : queryToken;
        if (!token) {
            return res.status(401).json({ success: false, error: 'Unauthorized: No token provided' });
        }
        // 1. Check cryptographically signed backend session tokens (issued for OTP / fallback sessions)
        const signedUser = (0, session_token_1.verifySessionToken)(token);
        if (signedUser) {
            req.user = {
                id: signedUser.id,
                email: signedUser.email,
                phone: signedUser.phone,
                user_metadata: {
                    full_name: signedUser.full_name,
                    role: signedUser.role || 'user',
                },
            };
            return next();
        }
        // 2. Demo mock tokens (explicitly scoped)
        if (token.startsWith('mock-admin-')) {
            req.user = { id: 'mock-admin-id', email: 'admin@freshcart.com', user_metadata: { full_name: 'Admin User', role: 'admin' } };
            return next();
        }
        if (token.startsWith('mock-')) {
            req.user = { id: 'mock-user-id', email: 'presentation@mock.com', user_metadata: { full_name: 'Presentation User' } };
            return next();
        }
        // 3. Verify Supabase Auth JWT
        const { data: { user }, error } = await supabase_1.supabaseAdmin.auth.getUser(token);
        if (error || !user) {
            return res.status(401).json({ success: false, error: 'Unauthorized: Invalid token' });
        }
        req.user = user;
        next();
    }
    catch (err) {
        res.status(500).json({ success: false, error: 'Internal Server Error' });
    }
};
exports.requireAuth = requireAuth;
const requireAdmin = async (req, res, next) => {
    try {
        if (!req.user) {
            return res.status(401).json({ success: false, error: 'Unauthorized' });
        }
        const isAdmin = req.user.user_metadata?.role === 'admin' || req.user.email === 'sai17042004@gmail.com';
        if (!isAdmin) {
            return res.status(403).json({ success: false, error: 'Forbidden: Admin access required' });
        }
        next();
    }
    catch (err) {
        res.status(500).json({ success: false, error: 'Internal Server Error' });
    }
};
exports.requireAdmin = requireAdmin;
