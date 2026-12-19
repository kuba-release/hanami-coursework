import type { NonAttribute } from 'sequelize';
import { BelongsTo, Column, DataType, ForeignKey, HasMany, Model, Table } from 'sequelize-typescript';


@Table({
    tableName:'categories',
    timestamps:false
})
export class Category extends Model{
    @Column({
        type: DataType.INTEGER,
        autoIncrement:true,
        primaryKey: true,
    })
    declare id: number;

    @Column({
        type:DataType.STRING(100),
        allowNull: false,
        unique: true, 
    })
    declare name:string

    @ForeignKey(() => Category)
    @Column({ type: DataType.INTEGER, allowNull: true })
    declare parent_id: number | null;

    @Column({ type: DataType.TEXT, allowNull: true })
    declare image_url: string | null;

    @BelongsTo(() => Category, 'parent_id')
    declare parent?: NonAttribute<Category>;

    @HasMany(() => Category, 'parent_id')
    declare children?: NonAttribute<Category[]>;

}
