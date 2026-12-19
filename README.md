# Hanami — доска частных объявлений

Курсовой проект по дисциплине «Разработка веб-приложений». Эрболот уулу Кубаныч, группа 2361.

## Стек

NestJS, TypeScript, PostgreSQL, Sequelize ORM, Vue 3, Pinia, Vue Router, Tailwind CSS и daisyUI.

## Запуск

Требуется Node.js 24 LTS (24.12 или новее), npm и PostgreSQL 18.

1. Создайте пустую базу данных `hanami` и восстановите демоданные (команды из корня проекта):

   ```bash
   createdb -U postgres hanami
   psql -U postgres -d hanami -v ON_ERROR_STOP=1 -f database/hanami.sql
   ```

   В Windows команды можно выполнить в SQL Shell PostgreSQL или указать путь к утилитам в `bin`. Дамп предназначен для пустой базы.
2. Скопируйте `backend/.env.example` в `backend/.env`, укажите пароль PostgreSQL и собственный JWT_SECRET.
3. В первом терминале:

   ```bash
   cd backend
   npm ci
   npm run start:dev
   ```

4. Во втором терминале:

   ```bash
   cd frontend
   npm ci
   npm run dev
   ```

Приложение — http://localhost:5173, Swagger — http://localhost:3000/api/docs.

## Демонстрация

В дампе 18 категорий, 127 объявлений, 213 записей фотографий и 9 пользовательских учётных записей. Изображения находятся в `backend/uploads`.

- Модератор — `moderator@hanami-demo.local`
- Обычный пользователь — `seller1@hanami-demo.local`
- Пароль обеих учебных учётных записей — `HanamiDemo2026!`

Демонстрационные контакты и учётные записи обезличены. Учебные пароли служат только для локального запуска.

Пользователю доступны поиск, фильтры, создание и редактирование с фотографиями, избранное, закрытие и удаление собственных объявлений. Модератор может одобрять и отклонять объявления, указывать причину и управлять категориями.

## Проверки

- Сервер: `npm run lint`, `npm run build`
- Клиент: `npm run lint`, `npm run type-check`, `npm run build`
