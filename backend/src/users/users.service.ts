import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectModel } from '@nestjs/sequelize';
import { User } from './user.model.js';
import type { UserRole } from './user.model.js';

export interface UserProfile {
  id: number;
  name: string;
  email: string;
  role: UserRole;
}

@Injectable()
export class UsersService {
  constructor(@InjectModel(User) private readonly userModel: typeof User) {}

  async findById(id: number): Promise<UserProfile> {
    const user = await this.userModel.findByPk(id);
    if (!user) {
      throw new NotFoundException('Пользователь не найден');
    }
    const { name, email, role } = user;
    return { id: user.id, name, email, role };
  }

  findByEmailWithPassword(email: string) {
    return this.userModel.unscoped().findOne({ where: { email } });
  }

  async create(name: string, email: string, passwordHash: string) {
    const user = await this.userModel.create({ name, email, password_hash: passwordHash });
    return this.findById(user.id);
  }
}
