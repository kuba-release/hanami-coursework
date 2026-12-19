import type { UserRole } from '../users/user.model.js';

export interface JwtPayload {
  sub: number;
  role: UserRole;
}
