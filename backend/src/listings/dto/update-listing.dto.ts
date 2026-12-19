import { ApiPropertyOptional, PartialType } from '@nestjs/swagger';
import {
  IsArray,
  IsInt,
  IsOptional,
  ArrayMaxSize,
  ArrayUnique,
  Min,
} from 'class-validator';
import { CreateListingDto } from './create-listing.dto.js';

export class UpdateListingDto extends PartialType(CreateListingDto, { skipNullProperties: false }) {
  @ApiPropertyOptional({ example: [5, 2, 8] })
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(15)
  @ArrayUnique()
  @IsInt({ each: true })
  @Min(1, { each: true })
  photoOrder?: number[];
}
