import { ApiProperty } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import {
  IsInt,
  IsNotEmpty,
  IsNumber,
  IsString,
  Matches,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

export class CreateListingDto {
  @ApiProperty({ example: 'Монитор 24 дюйма', maxLength: 150 })
  @IsString()
  @IsNotEmpty()
  @MaxLength(150)
  title!: string;

  @ApiProperty({ example: 'Рабочий монитор, кабель в комплекте.' })
  @IsString()
  @IsNotEmpty()
  description!: string;

  @ApiProperty({ example: 5000, minimum: 0 })
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  @Max(9_999_999_999.99)
  price!: number;

  @ApiProperty({ example: '+79991234567', description: 'Контактный номер продавца' })
  @Transform(({ value }) => typeof value === 'string' ? value.trim().replace(/[\s()-]/g, '') : value)
  @IsString()
  @IsNotEmpty({ message: 'Укажи номер телефона' })
  @Matches(/^\+?\d{7,15}$/, { message: 'Введи корректный номер телефона (от 7 до 15 цифр)' })
  contact_phone!: string;

  @ApiProperty({ example: 1, minimum: 1 })
  @IsInt()
  @Min(1)
  category_id!: number;
}
