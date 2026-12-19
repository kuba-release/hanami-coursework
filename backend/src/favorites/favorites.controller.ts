import { Controller, Get, Post, Delete, Param, ParseIntPipe, UseGuards, HttpCode } from '@nestjs/common';
import { ApiBearerAuth } from '@nestjs/swagger';
import { FavoritesService } from './favorites.service.js';
import { AuthGuard } from '../auth/guards/auth.guard.js';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { JwtPayload } from '../auth/jwt-payload.js';

@Controller('favorites')
@ApiBearerAuth()
@UseGuards(AuthGuard)
export class FavoritesController {
  constructor(private readonly favoritesService: FavoritesService) {}

  @Get()
  findAll(@CurrentUser() user: JwtPayload) {
    return this.favoritesService.findAll(user.sub);
  }

  @Post(':listingId')
  add(
    @Param('listingId', ParseIntPipe) listingId: number,
    @CurrentUser() user: JwtPayload,
  ) {
    return this.favoritesService.add(user.sub, listingId);
  }

  @Delete(':listingId')
  @HttpCode(204)
  async remove(
    @Param('listingId', ParseIntPipe) listingId: number,
    @CurrentUser() user: JwtPayload,
  ) {
    await this.favoritesService.remove(user.sub, listingId);
  }
}
