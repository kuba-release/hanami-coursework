import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { SequelizeModule } from '@nestjs/sequelize';
import { AppController } from './app.controller.js';
import { AppService } from './app.service.js';
import { CategoriesModule } from './categories/categories.module.js';
import { ListingsModule } from './listings/listings.module.js';
import { AuthModule } from './auth/auth.module.js';
import { FavoritesModule } from './favorites/favorites.module.js';

@Module({
    imports: [
        ConfigModule.forRoot({ isGlobal: true }),

        SequelizeModule.forRootAsync({
            inject: [ConfigService],
            useFactory: (config: ConfigService) => ({
                dialect: config.get<'mysql' | 'postgres'>('DB_DIALECT', 'mysql'),
                host: config.get<string>('DB_HOST'),
                port: Number(config.get('DB_PORT')),
                username: config.get<string>('DB_USER'),
                password: config.get<string>('DB_PASSWORD'),
                database: config.get<string>('DB_NAME'),

                autoLoadModels: true,

                synchronize: false,

                logging: false,
            }),
        }),

        CategoriesModule,

        ListingsModule,

        FavoritesModule,

        // CategoryModule,

        // ProductModule,

        // UploadModule,

        // UsersModule,

        AuthModule,

    ],
    controllers: [AppController],
    providers: [AppService],
})
export class AppModule {}
