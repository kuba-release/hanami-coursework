import { ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, type TransformFnParams } from 'class-transformer';
import { IsEnum, IsInt, IsNumber, IsOptional, IsString, Max, MaxLength, Min } from 'class-validator';

export enum ListingSort {
  Newest = 'newest',
  Oldest = 'oldest',
  PriceAsc = 'price_asc',
  PriceDesc = 'price_desc',
  NameAsc = 'name_asc',
  NameDesc = 'name_desc',
}

function parseOptionalNumber({ value }: TransformFnParams) {
  if (typeof value !== 'string') return value;

  const trimmed = value.trim();
  return trimmed ? Number(trimmed) : undefined;
}

export class QueryListingDto {
  @ApiPropertyOptional({ minimum: 1, example: 1 })
  @Transform(parseOptionalNumber)
  @IsOptional()
  @IsInt()
  @Min(1)
  categoryId?: number;

  @ApiPropertyOptional({ example: 'монитор', maxLength: 150 })
  @IsOptional()
  @IsString()
  @MaxLength(150)
  search?: string;

  @ApiPropertyOptional({ minimum: 0, maximum: 9999999999.99 })
  @Transform(parseOptionalNumber)
  @IsOptional()
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  @Max(9_999_999_999.99)
  minPrice?: number;

  @ApiPropertyOptional({ minimum: 0, maximum: 9999999999.99 })
  @Transform(parseOptionalNumber)
  @IsOptional()
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  @Max(9_999_999_999.99)
  maxPrice?: number;

  @ApiPropertyOptional({ enum: ListingSort, default: ListingSort.Newest })
  @IsOptional()
  @IsEnum(ListingSort)
  sort?: ListingSort;

  @ApiPropertyOptional({ default: 1, minimum: 1, maximum: 2147483647 })
  @Transform(parseOptionalNumber)
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(2_147_483_647)
  page?: number;

  @ApiPropertyOptional({ default: 12, minimum: 1, maximum: 100 })
  @Transform(parseOptionalNumber)
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(100)
  limit?: number;
}
