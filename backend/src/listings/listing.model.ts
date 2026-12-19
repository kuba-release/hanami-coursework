import {Model, BelongsTo, Column, DataType, DefaultScope, ForeignKey, Table, HasMany} from 'sequelize-typescript'
import { Category } from '../categories/category.model.js'
import { ListingPhoto } from './listing-photo.model.js';
import { User } from '../users/user.model.js';

type ListingStatus  = 'pending' | 'active' | 'closed';

@DefaultScope(() => ({ attributes: { exclude: ['rejection_reason', 'contact_phone'] } }))
@Table({
    tableName:'listings',
    timestamps:false
})

export class Listing extends Model{
    @Column({
        type:DataType.INTEGER,
        primaryKey: true,
        autoIncrement: true 
    })
    declare id: number;

    @ForeignKey(() => User)
    @Column({
        type:DataType.INTEGER,
        allowNull: false
    })
    declare author_id: number;

    @ForeignKey(() => Category)
    @Column({
        type:DataType.INTEGER,
        allowNull: false
    })
    declare category_id: number

    @Column({
        type: DataType.STRING(150), allowNull: false
    })
    declare title: string;

  @Column({ type: DataType.TEXT, allowNull: false })
  declare description: string;

  @Column({ type: DataType.DECIMAL(12, 2), allowNull: false })
  declare price: string;

  @Column({ type: DataType.STRING(16), allowNull: true })
  declare contact_phone: string | null;

  @Column({
    type: DataType.ENUM('pending', 'active', 'closed'),
    allowNull: false,
    defaultValue: 'pending',
  })
  declare status: ListingStatus;

  @Column({ type: DataType.TEXT, allowNull: true })
  declare rejection_reason: string | null;

  @Column({ type: DataType.DATE, allowNull: false, defaultValue: DataType.NOW })
  declare created_at: Date;

  @BelongsTo(() => Category)
  declare category?: Category;

@HasMany(() => ListingPhoto, 'listing_id')
declare photos?: ListingPhoto[];

@BelongsTo(() => User, 'author_id')
declare author?: User;

}
