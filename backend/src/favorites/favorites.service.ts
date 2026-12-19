import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectModel } from '@nestjs/sequelize';
import { Favorite } from './favorite.model.js';
import { Listing } from '../listings/listing.model.js';

@Injectable()
export class FavoritesService {
  constructor(
    @InjectModel(Favorite) private readonly favoriteModel: typeof Favorite,
    @InjectModel(Listing) private readonly listingModel: typeof Listing,
  ) {}

  async findAll(userId: number) {
    const favorites = await this.favoriteModel.findAll({
      where: { user_id: userId },
      include: [{
        model: Listing,
        required: true,
        include: [{
          association: 'photos',
          separate: true,
          order: [['position', 'ASC']],
        }],
      }],
      order: [['created_at', 'DESC'], ['listing_id', 'DESC']],
    });

    return favorites.flatMap(favorite =>
      favorite.listing ? [favorite.listing] : [],
    );
  }

  async add(userId: number, listingId: number) {
    const listing = await this.listingModel.findByPk(listingId);

    if (!listing) {
      throw new NotFoundException('Объявление не найдено');
    }

    if (listing.status !== 'active') {
      throw new BadRequestException('Объявление недоступно');
    }

    await this.favoriteModel.findOrCreate({
      where: { user_id: userId, listing_id: listingId },
    });

    return { listing_id: listingId };
  }

  async remove(userId: number, listingId: number) {
    await this.favoriteModel.destroy({
      where: { user_id: userId, listing_id: listingId },
    });
  }
}
