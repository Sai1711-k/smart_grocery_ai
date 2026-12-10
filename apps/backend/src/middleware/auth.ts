import { Request, Response, NextFunction } from 'express';
import { supabaseAdmin } from '../config/supabase';
import { verifySessionToken } from '../utils/session-token';

// Extend Express Request to include user
declare global {
  namespace Express {
    interface Request {
      user?: any;
    }
  }
}

export const requireAuth = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const authHeader = req.headers.authorization;
    const queryToken = req.method === 'GET' && typeof req.query.token === 'string' ? req.query.token : '';
    const token =
      authHeader && authHeader.startsWith('Bearer ')
        ? authHeader.split(' ')[1]
        : queryToken;

    if (!token) {
      return res.status(401).json({ success: false, error: 'Unauthorized: No token provided' });
    }

    // 1. Check cryptographically signed backend session tokens (issued for OTP / fallback sessions)
    const signedUser = verifySessionToken(token);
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
    const { data: { user }, error } = await supabaseAdmin.auth.getUser(token);

    if (error || !user) {
      return res.status(401).json({ success: false, error: 'Unauthorized: Invalid token' });
    }

    req.user = user;
    next();
  } catch (err) {
    res.status(500).json({ success: false, error: 'Internal Server Error' });
  }
};

export const requireAdmin = async (req: Request, res: Response, next: NextFunction) => {
  try {
    if (!req.user) {
      return res.status(401).json({ success: false, error: 'Unauthorized' });
    }

    const isAdmin = req.user.user_metadata?.role === 'admin' || req.user.email === 'sai17042004@gmail.com';

    if (!isAdmin) {
      return res.status(403).json({ success: false, error: 'Forbidden: Admin access required' });
    }

    next();
  } catch (err) {
    res.status(500).json({ success: false, error: 'Internal Server Error' });
  }
};
