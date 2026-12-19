import { BelongsTo, Column, DataType, ForeignKey, Model, Table } from 'sequelize-typescript';
import { User } from '../users/user.model.js';
import { Listing } from '../listings/listing.model.js';

@Table({ tableName: 'favorites', timestamps: false })
export class Favorite extends Model {
  @ForeignKey(() => User)
  @Column({ type: DataType.INTEGER, primaryKey: true, allowNull: false })
  declare user_id: number;

  @ForeignKey(() => Listing)
  @Column({ type: DataType.INTEGER, primaryKey: true, allowNull: false })
  declare listing_id: number;

  @Column({ type: DataType.DATE, allowNull: false, defaultValue: DataType.NOW })
  declare created_at: Date;

  @BelongsTo(() => User, 'user_id')
  declare user?: User;

  @BelongsTo(() => Listing, 'listing_id')
  declare listing?: Listing;
}
