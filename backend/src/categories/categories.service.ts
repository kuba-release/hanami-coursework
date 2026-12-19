import { BadRequestException, ConflictException, Injectable, Logger, NotFoundException } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { mkdir, rm, writeFile } from 'node:fs/promises';
import { basename, join } from 'node:path';
import { CreateCategoryDto } from './dto/create-category.dto.js';
import { UpdateCategoryDto } from './dto/update-category.dto.js';
import { Category } from './category.model.js';
import { InjectConnection, InjectModel } from '@nestjs/sequelize';
import { ForeignKeyConstraintError, UniqueConstraintError } from 'sequelize';
import { Sequelize } from 'sequelize-typescript';
import { Listing } from '../listings/listing.model.js';

const imageExtensions: Record<string, string> = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
};

@Injectable()
export class CategoriesService {
  private readonly uploadsDir = join(process.cwd(), 'uploads', 'categories');
  private readonly logger = new Logger(CategoriesService.name);

  constructor(
    @InjectModel(Category)
    private readonly categoryModel: typeof Category,
    @InjectModel(Listing)
    private readonly listingModel: typeof Listing,
    @InjectConnection()
    private readonly sequelize: Sequelize,
  ){}

  async create(dto: CreateCategoryDto, image?: Express.Multer.File) {
    const parentId = dto.parent_id ?? null;

    if (parentId !== null && !await this.categoryModel.findByPk(parentId)) {
      throw new NotFoundException('Родительская категория не найдена');
    }

    let filename: string | undefined;

    try {
      if (image) {
        const extension = imageExtensions[image.mimetype];

        if (!extension) {
          throw new BadRequestException('Неподдерживаемый формат изображения');
        }

        await mkdir(this.uploadsDir, { recursive: true });
        filename = `${randomUUID()}.${extension}`;
        await writeFile(join(this.uploadsDir, filename), image.buffer);
      }

      return await this.categoryModel.create({
        name: dto.name.trim(),
        parent_id: parentId,
        image_url: filename ? `/uploads/categories/${filename}` : null,
      });
    } catch (error) {
      if (filename) await this.removeImageFile(filename);

      if (error instanceof UniqueConstraintError) {
        throw new ConflictException('Категория с таким названием уже существует');
      }

      if (error instanceof ForeignKeyConstraintError) {
        throw new NotFoundException('Родительская категория не найдена');
      }

      throw error;
    }
  }

  findAll() {
    return this.categoryModel.findAll({ order: [['id', 'ASC']] });
  }

  async findOne(id: number) {
    const category = await this.categoryModel.findOne({
      where:{
        id:id
      }
    })
    return category;
  }

  update(id: number, _updateCategoryDto: UpdateCategoryDto) {
    return `This action updates a #${id} category`;
  }

  async remove(id: number) {
    let imageUrl: string | null;

    try {
      imageUrl = await this.sequelize.transaction(async (transaction) => {
        const category = await this.categoryModel.findByPk(id, {
          transaction,
          lock: transaction.LOCK.UPDATE,
        });

        if (!category) {
          throw new NotFoundException('Категория не найдена');
        }

        const childrenCount = await this.categoryModel.count({
          where: { parent_id: id },
          transaction,
        });

        if (childrenCount > 0) {
          throw new ConflictException('Сначала удали подкатегории этой категории');
        }

        const listingsCount = await this.listingModel.count({
          where: { category_id: id },
          transaction,
        });

        if (listingsCount > 0) {
          throw new ConflictException('Нельзя удалить категорию, в которой есть объявления');
        }

        await category.destroy({ transaction });
        return category.image_url;
      });
    } catch (error) {
      if (error instanceof ForeignKeyConstraintError) {
        throw new ConflictException('Нельзя удалить категорию, в которой есть объявления или подкатегории');
      }

      throw error;
    }

    if (imageUrl?.startsWith('/uploads/categories/')) {
      await this.removeImageFile(basename(imageUrl));
    }
  }

  private async removeImageFile(filename: string) {
    try {
      await rm(join(this.uploadsDir, filename), { force: true });
    } catch {
      this.logger.warn(`Не удалось удалить изображение категории ${filename}`);
    }
  }
}
