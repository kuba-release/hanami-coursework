import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsInt, IsNotEmpty, IsOptional, IsString, MaxLength, Min } from 'class-validator';


export class CreateCategoryDto {
    @ApiProperty({ example: 'Электроника', maxLength: 50 })
    @Transform(({ value }) => typeof value === 'string' ? value.trim() : value)
    @IsString({message: "Название должно быть строкой"})
    @IsNotEmpty({message: "Название не может быть пустым"})
    @MaxLength(50, {message: "Название не может быть длиннее 50 символов"})
    name:string;

    @ApiPropertyOptional({ example: 1, type: Number, nullable: true })
    @Transform(({ value }) => typeof value === 'string' ? (value.trim() ? Number(value) : null) : value)
    @IsOptional()
    @IsInt()
    @Min(1)
    parent_id?: number | null;
}
