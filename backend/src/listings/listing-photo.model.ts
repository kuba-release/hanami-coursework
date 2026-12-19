import type { NonAttribute } from 'sequelize';
import { BelongsTo, Column, DataType, ForeignKey, Model, Table } from 'sequelize-typescript';
import { Listing } from './listing.model.js';

@Table({ tableName: 'listing_photos', timestamps: false })
export class ListingPhoto extends Model {
  @Column({ type: DataType.INTEGER, primaryKey: true, autoIncrement: true })
  declare id: number;

  @ForeignKey(() => Listing)
  @Column({ type: DataType.INTEGER, allowNull: false })
  declare listing_id: number;

  @Column({ type: DataType.TEXT, allowNull: false })
  declare url: string;

  @Column({ type: DataType.INTEGER, allowNull: false })
  declare position: number;

  @BelongsTo(() => Listing, 'listing_id')
  declare listing?: NonAttribute<Listing>;
}