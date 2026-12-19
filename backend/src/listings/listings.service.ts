import { BadRequestException, ForbiddenException, Injectable, Logger, NotFoundException } from '@nestjs/common';
import { InjectConnection, InjectModel } from '@nestjs/sequelize';
import { randomUUID } from 'node:crypto';
import { mkdir, rm, writeFile } from 'node:fs/promises';
import { basename, join } from 'node:path';
import { Op, QueryTypes, Transaction, type IncludeOptions, type Order, type WhereOptions } from 'sequelize';
import { Sequelize } from 'sequelize-typescript';
import { CreateListingDto } from './dto/create-listing.dto.js';
import { UpdateListingDto } from './dto/update-listing.dto.js';
import { ListingSort, QueryListingDto } from './dto/query-listing.dto.js';
import { Listing } from './listing.model.js';
import { ListingPhoto } from './listing-photo.model.js';

export const MAX_LISTING_PHOTOS = 15;

const photosInclude: IncludeOptions = {
  association: 'photos',
  separate: true,
  order: [['position', 'ASC']],
};

const listingOrders: Record<ListingSort, Order> = {
  [ListingSort.Newest]: [['created_at', 'DESC'], ['id', 'DESC']],
  [ListingSort.Oldest]: [['created_at', 'ASC'], ['id', 'ASC']],
  [ListingSort.PriceAsc]: [['price', 'ASC'], ['id', 'DESC']],
  [ListingSort.PriceDesc]: [['price', 'DESC'], ['id', 'DESC']],
  [ListingSort.NameAsc]: [['title', 'ASC'], ['id', 'DESC']],
  [ListingSort.NameDesc]: [['title', 'DESC'], ['id', 'DESC']],
};

export interface ListingImage {
  buffer: Buffer;
  mimetype: string;
}

const imageExtensions: Record<string, string> = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
};

@Injectable()
export class ListingsService {
  private readonly uploadsDir = join(process.cwd(), 'uploads', 'listings');
  private readonly logger = new Logger(ListingsService.name);

  constructor(
    @InjectModel(Listing) private readonly listingModel: typeof Listing,
    @InjectModel(ListingPhoto) private readonly photoModel: typeof ListingPhoto,
    @InjectConnection() private readonly sequelize: Sequelize,
  ) {}

  create(dto: CreateListingDto, authorId: number) {
    return this.listingModel.create({
      title: dto.title,
      description: dto.description,
      price: dto.price,
      contact_phone: dto.contact_phone,
      category_id: dto.category_id,
      author_id: authorId,
      status: 'pending',
    });
  }

  async findAll(query: QueryListingDto = {}) {
    const {
      categoryId, minPrice, maxPrice,
      sort = ListingSort.Newest, page = 1, limit = 12,
    } = query;
    const search = query.search?.trim();

    if (minPrice !== undefined && maxPrice !== undefined && minPrice > maxPrice) {
      throw new BadRequestException('Минимальная цена не может превышать максимальную');
    }

    const filters: WhereOptions[] = [{ status: 'active' }];

    if (categoryId !== undefined) {
      const categories = await this.sequelize.query<{ id: number }>(`
        WITH RECURSIVE descendants AS (
          SELECT id FROM categories WHERE id = :categoryId
          UNION
          SELECT category.id FROM categories AS category
          JOIN descendants ON category.parent_id = descendants.id
        )
        SELECT id FROM descendants
      `, {
        replacements: { categoryId },
        type: QueryTypes.SELECT,
      });

      filters.push({ category_id: { [Op.in]: categories.map(category => category.id) } });
    }

    if (minPrice !== undefined) {
      filters.push({ price: { [Op.gte]: minPrice } });
    }

    if (maxPrice !== undefined) {
      filters.push({ price: { [Op.lte]: maxPrice } });
    }

    if (search) {
      const pattern = `%${search.replace(/[\\%_]/g, '\\$&')}%`;

      filters.push({
        [Op.or]: [
          { title: { [Op.iLike]: pattern } },
          { description: { [Op.iLike]: pattern } },
        ],
      });
    }

    const { rows, count } = await this.listingModel.findAndCountAll({
      where: { [Op.and]: filters },
      include: [photosInclude],
      order: listingOrders[sort],
      limit,
      offset: (page - 1) * limit,
      distinct: true,
    });

    return {
      items: rows,
      total: count,
      page,
      limit,
      pages: Math.ceil(count / limit),
    };
  }

  findMine(authorId: number) {
    return this.listingModel.unscoped().findAll({
      where: { author_id: authorId },
      include: [photosInclude],
      order: [['created_at', 'DESC'], ['id', 'DESC']],
    });
  }

  async findOne(id: number, viewerId?: number) {
    const listing = await this.listingModel.unscoped().findByPk(id, 
      { 
        attributes: { exclude: ['rejection_reason'] },
        include: [
          photosInclude,  
        {
        association: 'author',
        attributes: ['id', 'name'],
        },
        {
          association: 'category',
          attributes: ['id', 'name', 'parent_id', 'image_url'],
        },
        ]
      });

    if (!listing || listing.status === 'active' || listing.author_id === viewerId) {
      return listing;
    }

    const { contact_phone: _contactPhone, ...publicListing } = listing.get({ plain: true });
    return publicListing;
  }

  async addPhotos(id: number, authorId: number, files: ListingImage[]) {
    if (!files.length) {
      throw new BadRequestException('Выбери хотя бы одно фото');
    }

    const writtenFiles: string[] = [];
    try {
      return await this.sequelize.transaction(async (transaction) => {
        const listing = await this.listingModel.findByPk(id, {
          transaction,
          lock: transaction.LOCK.UPDATE,
        });

        if (!listing) {
          throw new NotFoundException('Объявление не найдено');
        }
        if (listing.author_id !== authorId) {
          throw new ForbiddenException('Ты можешь менять фото только своего объявления');
        }

        const photos = await this.photoModel.findAll({
          where: { listing_id: id },
          order: [['position', 'ASC']],
          transaction,
        });
        if (photos.length + files.length > MAX_LISTING_PHOTOS) {
          throw new BadRequestException(`У объявления может быть до ${MAX_LISTING_PHOTOS} фото`);
        }

        await mkdir(this.uploadsDir, { recursive: true });

        let position = (photos.at(-1)?.position ?? -1) + 1;
        for (const file of files) {
          const extension = imageExtensions[file.mimetype];
          if (!extension) {
            throw new BadRequestException('Неподдерживаемый формат фотографии');
          }

          const filename = `${randomUUID()}.${extension}`;
          writtenFiles.push(filename);
          await writeFile(join(this.uploadsDir, filename), file.buffer);
          photos.push(await this.photoModel.create({
            listing_id: id,
            url: `/uploads/listings/${filename}`,
            position,
          }, { transaction }));
          position++;
        }

        await listing.update({ status: 'pending', rejection_reason: null }, { transaction });

        return {
          photos,
          addedPhotos: photos.slice(-files.length),
        };
        
      });
    } catch (error) {
      await Promise.all(writtenFiles.map((filename) => this.removePhotoFile(filename)));
      throw error;
    }
  }

  private async removePhotoFile(filename: string) {
    try {
      await rm(join(this.uploadsDir, filename), { force: true });
    } catch {
      this.logger.warn(`Не удалось удалить файл ${filename}`);
    }
  }


  async removePhoto(id: number, photo_id: number, user_id: number){
    const filename = await this.sequelize.transaction(async (transaction) => {
      const listing = await this.listingModel.findByPk(id, {
        transaction,
        lock: Transaction.LOCK.UPDATE,
      });

      if (!listing){
        throw new NotFoundException('Нет такого обьявления');
      }

      if (listing.author_id !== user_id){
        throw new ForbiddenException('Нет доступа к обьявлению')
      }

      const photo = await this.photoModel.findOne({
        where: {id: photo_id, listing_id: id},
        transaction,
      })
      
      if (!photo) {
        throw new NotFoundException('Фото не найдено');
      }

      await photo.destroy({transaction});

      await this.photoModel.decrement('position', {
        by:1,
        where: {
          listing_id: id,
          position: {[Op.gt]: photo.position},
        },
        transaction
      });

      await listing.update({ status: 'pending', rejection_reason: null }, { transaction });

      return basename(photo.url);


    })
    await this.removePhotoFile(filename);
  }

  async update(id: number, dto: UpdateListingDto, user_id: number) {
    return this.sequelize.transaction(async (transaction) => {
      const listing = await this.listingModel.findByPk(id, {
        transaction,
        lock: transaction.LOCK.UPDATE,
      });

      if (!listing) {
        throw new NotFoundException('Нет такого объявления');
      }

      if (listing.author_id !== user_id) {
        throw new ForbiddenException('Нет доступа');
      }

      const { photoOrder, title, description, price, category_id, contact_phone } = dto;

      if (photoOrder) {
        const photos = await this.photoModel.findAll({
          where: { listing_id: id },
          transaction,
        });

        const photosById = new Map(photos.map(photo => [photo.id, photo]));

        if (
          photoOrder.length !== photos.length ||
          photoOrder.some(photoId => !photosById.has(photoId))
        ) {
          throw new BadRequestException('Некорректный порядок фотографий');
        }

        const offset = Math.max(0, ...photos.map(photo => photo.position)) + photos.length + 1;

        for (const [index, photo] of photos.entries()) {
          await photo.update({ position: offset + index }, { transaction });
        }

        for (const [position, photoId] of photoOrder.entries()) {
          await this.photoModel.update({ position }, {
            where: { id: photoId, listing_id: id },
            transaction,
          });
        }
      }

      await listing.update({
        title,
        description,
        price: price?.toString(),
        contact_phone,
        category_id,
        status: 'pending',
        rejection_reason: null,
      }, { transaction });

      return this.listingModel.findByPk(id, {
        include: [photosInclude],
        transaction,
      });
    });
  }

  findPending(){
    return this.listingModel.findAll({
      where: {
        status: 'pending'
      },
      include: [photosInclude],
      order: [['created_at', 'ASC']],
    })
  }

  async moderate(id: number, status: string, reason?: string) {
    if (status !== 'active' && status !== 'closed') {
      throw new BadRequestException('Некорректный статус');
    }

    const rejectionReason = typeof reason === 'string' ? reason.trim() : '';

    if (status === 'closed' && (!rejectionReason || rejectionReason.length > 500)) {
      throw new BadRequestException('Укажи причину отклонения (до 500 символов)');
    }

    return this.sequelize.transaction(async (transaction) => {
      const listing = await this.listingModel.unscoped().findByPk(id, {
        transaction,
        lock: transaction.LOCK.UPDATE,
      });

      if (!listing) {
        throw new NotFoundException('Объявление не найдено');
      }

      if (listing.status !== 'pending') {
        throw new BadRequestException('Объявление уже рассмотрено');
      }

      return listing.update({
        status,
        rejection_reason: status === 'closed' ? rejectionReason : null,
      }, { transaction });
    });
  }

  private async findOwnedListingForUpdate(id: number, userId: number, transaction: Transaction) {
    const listing = await this.listingModel.unscoped().findByPk(id, {
      transaction,
      lock: transaction.LOCK.UPDATE,
    });

    if (!listing) {
      throw new NotFoundException('Объявление не найдено');
    }

    if (listing.author_id !== userId) {
      throw new ForbiddenException('Нет доступа к объявлению');
    }

    return listing;
  }

  async changeStatus(id: number, userId: number, status: string) {
    if (status !== 'closed' && status !== 'pending') {
      throw new BadRequestException('Некорректный статус');
    }

    await this.sequelize.transaction(async (transaction) => {
      const listing = await this.findOwnedListingForUpdate(id, userId, transaction);

      if (listing.status === status) return;

      if (status === 'pending' && listing.status !== 'closed') {
        throw new BadRequestException('Повторно разместить можно только закрытое объявление');
      }

      await listing.update({ status, rejection_reason: null }, { transaction });
    });
  }

  async remove(id: number, userId: number) {
    const filenames = await this.sequelize.transaction(async (transaction) => {
      const listing = await this.findOwnedListingForUpdate(id, userId, transaction);

      const photos = await this.photoModel.findAll({
        where: { listing_id: id },
        transaction,
      });

      await this.photoModel.destroy({ where: { listing_id: id }, transaction });
      await listing.destroy({ transaction });

      return photos.map(photo => basename(photo.url));
    });

    await Promise.all(filenames.map(filename => this.removePhotoFile(filename)));
  }
}
