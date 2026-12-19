import {
  BadRequestException,
  ConflictException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { compare, hash, truncates } from 'bcryptjs';
import { UniqueConstraintError } from 'sequelize';
import { UsersService } from '../users/users.service.js';
import { LoginDto } from './dto/login.dto.js';
import { RegisterDto } from './dto/register.dto.js';
import type { JwtPayload } from './jwt-payload.js';

@Injectable()
export class AuthService {
  constructor(
    private readonly usersService: UsersService,
    private readonly jwtService: JwtService,
  ) {}

  async register({ name, email, password }: RegisterDto) {
    if (truncates(password)) {
      throw new BadRequestException('Пароль должен занимать не больше 72 байт');
    }

    const passwordHash = await hash(password, 10);
    try {
      return await this.usersService.create(name.trim(), email.toLowerCase(), passwordHash);
    } catch (error) {
      if (error instanceof UniqueConstraintError) {
        throw new ConflictException('Этот email уже зарегистрирован');
      }
      throw error;
    }
  }

  async login({ email, password }: LoginDto) {
    const user = await this.usersService.findByEmailWithPassword(email.toLowerCase());
    if (!user || truncates(password) || !(await compare(password, user.password_hash))) {
      throw new UnauthorizedException('Неверный email или пароль');
    }

    const payload: JwtPayload = { sub: user.id, role: user.role };
    return { access_token: await this.jwtService.signAsync(payload) };
  }
}
