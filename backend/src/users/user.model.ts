import type { CreationOptional, InferAttributes, InferCreationAttributes } from 'sequelize';
import { Column, DataType, DefaultScope, Model, Table } from 'sequelize-typescript';

export enum UserRole {
  User = 'user',
  Moderator = 'moderator',
}

@DefaultScope(() => ({ attributes: { exclude: ['password_hash'] } }))
@Table({ tableName: 'users', timestamps: false })
export class User extends Model<InferAttributes<User>, InferCreationAttributes<User>> {
  @Column({ type: DataType.INTEGER, autoIncrement: true, primaryKey: true })
  declare id: CreationOptional<number>;

  @Column({ type: DataType.STRING(100), allowNull: false })
  declare name: string;

  @Column({ type: DataType.STRING(254), allowNull: false, unique: true })
  declare email: string;

  @Column({ type: DataType.TEXT, allowNull: false })
  declare password_hash: string;

  @Column({
    type: DataType.ENUM(...Object.values(UserRole)),
    allowNull: false,
    defaultValue: UserRole.User,
  })
  declare role: CreationOptional<UserRole>;
}
