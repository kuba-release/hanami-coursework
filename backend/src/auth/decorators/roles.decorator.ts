import { Reflector } from '@nestjs/core';
import type { UserRole } from '../../users/user.model.js';

export const Roles = Reflector.createDecorator<UserRole[]>();
