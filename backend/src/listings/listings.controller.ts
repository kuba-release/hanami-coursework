import { Controller, Get, Post, Body, Patch, Param, Delete, UseGuards, Query, ValidationPipe } from '@nestjs/common';
import { ListingsService } from './listings.service.js';
import { CreateListingDto } from './dto/create-listing.dto.js';
import { UpdateListingDto } from './dto/update-listing.dto.js';
import { QueryListingDto } from './dto/query-listing.dto.js';
import { ApiBearerAuth } from '@nestjs/swagger';
import { AuthGuard } from '../auth/guards/auth.guard.js';
import { OptionalAuthGuard } from '../auth/guards/optional-auth.guard.js';
import { RolesGuard } from '../auth/guards/roles.guard.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import { UserRole } from '../users/user.model.js';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { JwtPayload } from '../auth/jwt-payload.js';
import {
  HttpCode, ParseFilePipeBuilder, ParseIntPipe, UploadedFiles, UseInterceptors,
} from '@nestjs/common';
import { FilesInterceptor } from '@nestjs/platform-express';
import { ApiBody, ApiConsumes } from '@nestjs/swagger';

@Controller('listings')
export class ListingsController {
  constructor(private readonly listingsService: ListingsService) {}

  @ApiBearerAuth()
  @UseGuards(AuthGuard)
  @Post()
  create(@Body(new ValidationPipe({ transform: true, whitelist: true })) createListingDto: CreateListingDto, @CurrentUser() user: JwtPayload ) {
    return this.listingsService.create(createListingDto, user.sub );
  }

  @Get()
  findAll(@Query(new ValidationPipe({ transform: true, whitelist: true })) query: QueryListingDto) {
    return this.listingsService.findAll(query);
  }

  @Get('my')
  @ApiBearerAuth()
  @UseGuards(AuthGuard)
  findMine(@CurrentUser() user: JwtPayload) {
    return this.listingsService.findMine(user.sub);
  }

  @Get('moderation')
  @ApiBearerAuth()
  @UseGuards(AuthGuard, RolesGuard)
  @Roles([UserRole.Moderator])
  findPending() {
    return this.listingsService.findPending();
  }

  @Patch(':id/moderation')
  @ApiBearerAuth()
  @UseGuards(AuthGuard, RolesGuard)
  @Roles([UserRole.Moderator])
  moderate(
    @Param('id', ParseIntPipe) id: number,
    @Body('status') status: string,
    @Body('reason') reason?: string,
  ) {
    return this.listingsService.moderate(id, status, reason);
  }

  @Get(':id')
  @UseGuards(OptionalAuthGuard)
  findOne(@Param('id', ParseIntPipe) id: number, @CurrentUser() user?: JwtPayload) {
    return this.listingsService.findOne(id, user?.sub);
  }

  @Patch(':id/status')
  @HttpCode(204)
  @ApiBearerAuth()
  @UseGuards(AuthGuard)
  async changeStatus(
    @Param('id', ParseIntPipe) id: number,
    @Body('status') status: string,
    @CurrentUser() user: JwtPayload,
  ) {
    await this.listingsService.changeStatus(id, user.sub, status);
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(AuthGuard)
  update(@Param('id', ParseIntPipe) id: number, @Body(new ValidationPipe({ transform: true, whitelist: true })) dto: UpdateListingDto, @CurrentUser() user: JwtPayload) {
    return this.listingsService.update(id, dto, user.sub);
  }

  @Delete(':id')
  @HttpCode(204)
  @ApiBearerAuth()
  @UseGuards(AuthGuard)
  async remove(
    @Param('id', ParseIntPipe) id: number,
    @CurrentUser() user: JwtPayload,
  ) {
    await this.listingsService.remove(id, user.sub);
  }


  @Post(':id/photos')
  @ApiBearerAuth()
  @ApiConsumes('multipart/form-data')
  @ApiBody({
    schema: {
      type: 'object',
      required: ['photos'],
      properties: {
        photos: { type: 'array', items: { type: 'string', format: 'binary' } },
      },
    },
  })
  @UseGuards(AuthGuard)
  @UseInterceptors(FilesInterceptor('photos', 15, {
    limits: { fileSize: 5 * 1024 * 1024 },
  }))
  addPhotos(
    @Param('id', ParseIntPipe) id: number,
    @CurrentUser() user: JwtPayload,
    @UploadedFiles(
      new ParseFilePipeBuilder()
        .addFileTypeValidator({
          fileType: /^image\/(jpeg|png|webp)$/,
          overrideMimeType: true,
        })
        .build(),
    )
    files: Express.Multer.File[],
  ) {
    return this.listingsService.addPhotos(id, user.sub, files);
  }
  
  @Delete(':id/photos/:photoId')
  @HttpCode(204)
  @ApiBearerAuth()
  @UseGuards(AuthGuard)
  async removePhoto(
    @Param('id', ParseIntPipe) id: number,
    @Param('photoId', ParseIntPipe) photoId: number,
    @CurrentUser() user: JwtPayload,
  ) {
    await this.listingsService.removePhoto(id, photoId, user.sub);
  }
  
}
