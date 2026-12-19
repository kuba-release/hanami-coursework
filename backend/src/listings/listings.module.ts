import { Module } from '@nestjs/common';
import { ListingsService } from './listings.service.js';
import { ListingsController } from './listings.controller.js';
import { SequelizeModule } from '@nestjs/sequelize';
import { Listing } from './listing.model.js';
import { AuthModule } from '../auth/auth.module.js';
import { ListingPhoto } from './listing-photo.model.js';

@Module({
  imports: [SequelizeModule.forFeature([Listing, ListingPhoto]), AuthModule],
  controllers: [ListingsController],
  providers: [ListingsService],
})
export class ListingsModule {}
