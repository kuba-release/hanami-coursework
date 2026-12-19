--
-- PostgreSQL database dump
--

\restrict 7OkfaehFebT9Jm7TMBOh9a57u0P1sSIdEsG3KMKCIuIZDEge37fTXBdNdEfu19W

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: listing_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.listing_status AS ENUM (
    'pending',
    'active',
    'closed'
);


--
-- Name: user_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_role AS ENUM (
    'user',
    'moderator'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    parent_id integer,
    image_url text
);


--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.categories ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: favorites; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.favorites (
    user_id integer NOT NULL,
    listing_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: listing_photos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.listing_photos (
    id integer NOT NULL,
    listing_id integer NOT NULL,
    url text NOT NULL,
    "position" integer NOT NULL,
    CONSTRAINT listing_photos_position_check CHECK (("position" >= 0))
);


--
-- Name: listing_photos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.listing_photos ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.listing_photos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: listings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.listings (
    id integer NOT NULL,
    author_id integer NOT NULL,
    category_id integer NOT NULL,
    title character varying(150) NOT NULL,
    description text NOT NULL,
    price numeric(12,2) NOT NULL,
    status public.listing_status DEFAULT 'pending'::public.listing_status NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    rejection_reason text,
    contact_phone character varying(16),
    CONSTRAINT listings_price_check CHECK ((price >= (0)::numeric))
);


--
-- Name: listings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.listings ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.listings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    email character varying(254) NOT NULL,
    password_hash text NOT NULL,
    role public.user_role DEFAULT 'user'::public.user_role NOT NULL
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.users ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: categories categories_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_name_key UNIQUE (name);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: favorites favorites_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favorites
    ADD CONSTRAINT favorites_pkey PRIMARY KEY (user_id, listing_id);


--
-- Name: listing_photos listing_photos_listing_id_position_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listing_photos
    ADD CONSTRAINT listing_photos_listing_id_position_key UNIQUE (listing_id, "position");


--
-- Name: listing_photos listing_photos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listing_photos
    ADD CONSTRAINT listing_photos_pkey PRIMARY KEY (id);


--
-- Name: listings listings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listings
    ADD CONSTRAINT listings_pkey PRIMARY KEY (id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: categories_parent_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX categories_parent_id_idx ON public.categories USING btree (parent_id);


--
-- Name: categories categories_parent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.categories(id) ON DELETE RESTRICT;


--
-- Name: favorites favorites_listing_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favorites
    ADD CONSTRAINT favorites_listing_id_fkey FOREIGN KEY (listing_id) REFERENCES public.listings(id) ON DELETE CASCADE;


--
-- Name: favorites favorites_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favorites
    ADD CONSTRAINT favorites_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: listing_photos listing_photos_listing_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listing_photos
    ADD CONSTRAINT listing_photos_listing_id_fkey FOREIGN KEY (listing_id) REFERENCES public.listings(id) ON DELETE CASCADE;


--
-- Name: listings listings_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listings
    ADD CONSTRAINT listings_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(id);


--
-- Name: listings listings_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listings
    ADD CONSTRAINT listings_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id);


--
-- PostgreSQL database dump complete
--

\unrestrict 7OkfaehFebT9Jm7TMBOh9a57u0P1sSIdEsG3KMKCIuIZDEge37fTXBdNdEfu19W


SET standard_conforming_strings = on;
BEGIN;
INSERT INTO public.users ("id","name","email","password_hash","role") OVERRIDING SYSTEM VALUE VALUES (3,'Модератор','moderator@hanami-demo.local','$2b$10$C7raHBNIHkZk2jO.hn.l5eVUI7pTwQQzx3fSSvUU7Rv7RqX/g1TWW','moderator');
INSERT INTO public.users ("id","name","email","password_hash","role") OVERRIDING SYSTEM VALUE VALUES (23,'Продавец 1','seller1@hanami-demo.local','$2b$10$C7raHBNIHkZk2jO.hn.l5eVUI7pTwQQzx3fSSvUU7Rv7RqX/g1TWW','user');
INSERT INTO public.users ("id","name","email","password_hash","role") OVERRIDING SYSTEM VALUE VALUES (24,'Продавец 2','seller2@hanami-demo.local','$2b$10$C7raHBNIHkZk2jO.hn.l5eVUI7pTwQQzx3fSSvUU7Rv7RqX/g1TWW','user');
INSERT INTO public.users ("id","name","email","password_hash","role") OVERRIDING SYSTEM VALUE VALUES (25,'Продавец 3','seller3@hanami-demo.local','$2b$10$C7raHBNIHkZk2jO.hn.l5eVUI7pTwQQzx3fSSvUU7Rv7RqX/g1TWW','user');
INSERT INTO public.users ("id","name","email","password_hash","role") OVERRIDING SYSTEM VALUE VALUES (26,'Продавец 4','seller4@hanami-demo.local','$2b$10$C7raHBNIHkZk2jO.hn.l5eVUI7pTwQQzx3fSSvUU7Rv7RqX/g1TWW','user');
INSERT INTO public.users ("id","name","email","password_hash","role") OVERRIDING SYSTEM VALUE VALUES (27,'Продавец 5','seller5@hanami-demo.local','$2b$10$C7raHBNIHkZk2jO.hn.l5eVUI7pTwQQzx3fSSvUU7Rv7RqX/g1TWW','user');
INSERT INTO public.users ("id","name","email","password_hash","role") OVERRIDING SYSTEM VALUE VALUES (28,'Продавец 6','seller6@hanami-demo.local','$2b$10$C7raHBNIHkZk2jO.hn.l5eVUI7pTwQQzx3fSSvUU7Rv7RqX/g1TWW','user');
INSERT INTO public.users ("id","name","email","password_hash","role") OVERRIDING SYSTEM VALUE VALUES (29,'Продавец 7','seller7@hanami-demo.local','$2b$10$C7raHBNIHkZk2jO.hn.l5eVUI7pTwQQzx3fSSvUU7Rv7RqX/g1TWW','user');
INSERT INTO public.users ("id","name","email","password_hash","role") OVERRIDING SYSTEM VALUE VALUES (30,'Продавец 8','seller8@hanami-demo.local','$2b$10$C7raHBNIHkZk2jO.hn.l5eVUI7pTwQQzx3fSSvUU7Rv7RqX/g1TWW','user');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (15,'Электроника',NULL,'/uploads/categories/26e9f47d-e8dc-4316-853d-1d8ff0fb10d2.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (16,'Телефоны',15,'/uploads/categories/8705ff62-1444-4f2a-ad0a-321bebe90d03.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (17,'Бытовая техника',15,'/uploads/categories/1efa76ce-b603-4ef5-875c-441679345742.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (18,'Ноутбуки',15,'/uploads/categories/6e2f54ff-9009-41a9-9381-db477f9a57ff.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (19,'Настольные компьютеры',15,'/uploads/categories/23ed0049-b59c-44c6-b6f7-0d7b623d0bac.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (20,'Телевизоры',15,'/uploads/categories/128e360b-ab7e-454b-8ced-f2dd8456815d.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (21,'Игровые приставки',15,'/uploads/categories/1fe0065c-d5b1-4f74-9a51-46f8c6e6c399.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (22,'Авто',NULL,'/uploads/categories/2f51e275-95da-4fb1-9b34-e24e2382a399.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (23,'Легковые авто',22,'/uploads/categories/6e125ce3-7251-4520-b77a-b92c3fa34ec7.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (24,'Грузовики',22,'/uploads/categories/62673134-a2db-432e-b944-d2bbad1cc60a.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (25,'Спецтехника',22,'/uploads/categories/74c1a68b-9fe5-42fc-86d4-be59efa31375.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (26,'Мототехника',22,'/uploads/categories/bbd33ca0-77f0-44d8-bf3c-470c77dd1618.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (27,'Услуги',NULL,'/uploads/categories/88cad16b-1171-40e6-b920-86baffee54d1.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (28,'Одежда и обувь',NULL,'/uploads/categories/b69cb6c7-aa37-49ec-a27f-b0c445fb6e0c.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (29,'Женская одежда',28,'/uploads/categories/472a02d2-82bb-447f-9b3b-33b635e8ebf8.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (30,'Мужская одежда',28,'/uploads/categories/70f6cda8-d739-484c-8a0d-d4adfda07f92.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (31,'Мужская обувь',28,'/uploads/categories/76589d88-f20d-4a8c-9e58-d897054c5587.webp');
INSERT INTO public.categories ("id","name","parent_id","image_url") OVERRIDING SYSTEM VALUE VALUES (32,'Женская обувь',28,'/uploads/categories/bb9b2815-403d-4a18-bc41-81bbc4df53d9.webp');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (16,3,19,'Компьютер Игровой','Покупал зимой','19000.00','active','2026-12-19T03:31:37.346Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (19,23,16,'iPhone 15 Pro 256 ГБ Natural Titanium','Полный комплект, АКБ 96%, без царапин и сколов. Всегда в чехле и с защитным стеклом. Любые проверки на месте.

Город: Москва, р-н Хамовники.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','89900.00','active','2026-12-03T10:27:20.609Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (20,24,16,'iPhone 13 Pro 128 ГБ Graphite','Оригинал, не вскрывался, True Tone и Face ID работают. Коробка, кабель и два чехла в подарок.

Город: Москва, м. Сокол.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','52500.00','active','2026-12-06T22:10:11.770Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (21,25,16,'iPhone 14 128 ГБ Midnight','Ростест, батарея 91%. Экран в идеале, корпус без потёртостей. Отвязан от iCloud.

Город: Санкт-Петербург, м. Василеостровская.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','48900.00','active','2026-12-02T01:34:05.044Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (22,26,16,'Samsung Galaxy S23 Ultra 12/256 ГБ','Флагман в отличном состоянии. Стилус S-Pen на месте, камера снимает идеально. Коробка и зарядка 45 Вт.

Город: Санкт-Петербург, м. Московская.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','67000.00','active','2026-11-04T08:21:53.319Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (23,27,16,'Xiaomi 13T Pro 12/512 ГБ','Очень быстрый смартфон с камерой Leica. Зарядка 120 Вт в комплекте, ни единой царапины.

Город: Казань, Вахитовский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','41900.00','active','2026-11-29T01:49:24.060Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (24,28,16,'Google Pixel 8 8/128 ГБ Hazel','Чистый Android, шикарная камера. Использовался 5 месяцев бережно, полный комплект.

Город: Екатеринбург, Центр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','38500.00','active','2026-12-07T14:17:42.040Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (25,29,16,'iPhone 12 64 ГБ White','Хорошее рабочее состояние, АКБ 84%. Все функции исправны, без ремонтов.

Город: Новосибирск, Заельцовский р-н.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','26900.00','active','2026-12-05T04:23:12.182Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (26,30,16,'Oppo Reno 10 Pro 12/256 ГБ','AMOLED 120 Гц, быстрая зарядка SuperVOOC 80 Вт. Состояние близкое к новому, чек сохранился.

Город: Краснодар, Фестивальный мкр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','28400.00','active','2026-11-23T01:28:33.053Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (27,23,17,'Стиральная машина LG F2J3HS0W 7 кг','Прямой привод, тихая работа, обработка паром. Исправна полностью, подключена — можно проверить.

Город: Нижний Новгород, Нижегородский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','26500.00','active','2026-11-25T02:54:01.663Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (28,24,17,'Холодильник Bosch Serie 4 No Frost','Высота 203 см, серебристый, два независимых контура охлаждения. Без запахов, резинки целые.

Город: Самара, Октябрьский р-н.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','44900.00','active','2026-11-27T11:22:31.151Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (29,25,17,'Кофемашина рожковая DeLonghi Dedica','Компактная, металлическая, взбивает плотную пену. В комплекте темпер, питчер и два фильтра.

Город: Ростов-на-Дону, Северный.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','19500.00','active','2026-11-27T22:01:51.585Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (30,26,17,'Микроволновая печь Panasonic 25 л инвертор','Гриль, авторазморозка, сенсорная панель. Чистая, использовалась редко.

Город: Уфа, Советский р-н.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','9800.00','active','2026-11-04T21:22:04.845Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (31,27,17,'Посудомоечная машина Electrolux 45 см','Встраиваемая, на 9 комплектов, луч на полу. Работает тихо, все корзины без ржавчины.

Город: Москва, р-н Хамовники.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','29000.00','active','2026-11-10T10:56:05.462Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (32,28,17,'Робот-пылесос Roborock S7 с влажной уборкой','Лидар, карта помещений, подъём швабры на коврах. Новые фильтры и две тряпки в запас.

Город: Москва, м. Сокол.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','24900.00','active','2026-11-19T09:30:50.549Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (33,29,17,'Индукционная варочная панель Samsung','4 конфорки, режим Boost, блокировка от детей. Стекло без трещин и сколов.

Город: Санкт-Петербург, м. Василеостровская.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','21000.00','active','2026-11-22T21:20:09.532Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (34,30,17,'Сушильная машина Whirlpool 8 кг','Тепловой насос, класс A++, бережная сушка шерсти и пуховиков. Самовывоз, помогу с погрузкой.

Город: Санкт-Петербург, м. Московская.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','36000.00','active','2026-11-06T11:45:30.801Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (35,23,18,'Apple MacBook Pro 14 M1 Pro 16/512 ГБ','Space Grey, циклов зарядки 74, АКБ 94%. Оригинальная зарядка 67 Вт и коробка. Идеален для работы и монтажа.

Город: Казань, Вахитовский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','112000.00','active','2026-11-11T12:07:14.018Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (36,24,18,'Apple MacBook Air 13 M2 8/256 ГБ','Тонкий, лёгкий, держит заряд весь день. Состояние нового, клавиатура с русской гравировкой.

Город: Екатеринбург, Центр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','74900.00','active','2026-11-17T01:25:06.966Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (37,25,18,'ASUS Zenbook Pro Duo OLED i7 / 16 ГБ / 1 ТБ','Два экрана, мощная графика RTX, идеально для дизайнеров и разработчиков.

Город: Новосибирск, Заельцовский р-н.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','98000.00','active','2026-12-02T10:10:51.240Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (38,26,18,'Lenovo ThinkPad X1 Carbon Gen 10','Корпоративный ультрабук, 16/512 ГБ, вес 1.1 кг, отличная клавиатура и матовый экран.

Город: Краснодар, Фестивальный мкр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','84500.00','active','2026-11-29T09:37:55.801Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (39,27,18,'Dell XPS 13 9300 Core i7 / 16 ГБ / 512 ГБ','Безрамочный экран 4K, алюминиевый корпус с карбоном. Не греется, аккумулятор живой.

Город: Нижний Новгород, Нижегородский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','61000.00','active','2026-11-22T01:50:02.176Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (40,28,18,'Huawei MateBook X Pro 16/1 ТБ','Сочный 3K сенсорный экран, лёгкий металлический корпус. Коробка, зарядка Type-C.

Город: Самара, Октябрьский р-н.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','68500.00','active','2026-11-13T01:19:52.434Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (41,29,18,'Lenovo Yoga 920 трансформер 16/512 ГБ','Поворотный экран 360°, стилус в комплекте, удобен для учёбы и презентаций.

Город: Ростов-на-Дону, Северный.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','39900.00','active','2026-11-19T02:25:17.210Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (42,30,18,'Acer Nitro 5 RTX 3060 / 16 ГБ / 512 ГБ','Игровой ноутбук, экран 144 Гц. Чистился от пыли, менялась термопаста полгода назад.

Город: Уфа, Советский р-н.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','57500.00','active','2026-12-06T10:38:51.511Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (43,23,19,'Игровой ПК RTX 4070 / Ryzen 7 7800X3D / 32 ГБ DDR5','Собран для 2K-игр на ультрах. SSD NVMe 1 ТБ, водянка 360 мм, тихий продуваемый корпус.

Город: Москва, р-н Хамовники.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','148000.00','active','2026-11-12T03:17:33.381Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (44,24,19,'Apple iMac 24 M4 16/512 ГБ','Отличное состояние, Magic Keyboard и Magic Mouse в комплекте. Яркий дисплей 4.5K.

Город: Москва, м. Сокол.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','132000.00','active','2026-11-21T01:46:46.623Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (45,25,19,'Apple Mac Studio M1 Max 32/512 ГБ','Компактная рабочая станция для видеомонтажа, 3D и звука. Бесшумная, полный комплект.

Город: Санкт-Петербург, м. Василеостровская.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','145000.00','active','2026-11-06T02:33:38.525Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (46,26,19,'Игровой ПК RTX 3060 Ti / i5-12400F / 16 ГБ','Тянет все актуальные игры в Full HD 120+ FPS. Любые стресс-тесты при вас.

Город: Санкт-Петербург, м. Московская.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','64000.00','active','2026-11-06T00:31:44.108Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (47,27,19,'Офисный системный блок i3-12100 / 16 ГБ / SSD 512','Быстрый тихий компьютер для работы, 1С, браузера и учёбы. Windows установлена.

Город: Казань, Вахитовский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','26500.00','active','2026-12-15T01:15:58.888Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (48,28,19,'Мини-ПК Beelink SER5 Ryzen 7 / 16/512 ГБ','Компактнее книги, тянет 4K и монтаж, крепится сзади монитора по VESA.

Город: Екатеринбург, Центр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','28900.00','active','2026-11-20T23:23:15.623Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (49,29,19,'Рабочая станция Xeon / 64 ГБ ECC / Quadro','Стабильная машина для CAD, рендера и виртуальных машин. Два SSD в RAID.

Город: Новосибирск, Заельцовский р-н.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','54000.00','active','2026-11-13T21:07:54.130Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (50,30,19,'Бюджетный игровой ПК GTX 1660 Super / Ryzen 5','Отлично подойдёт школьнику или студенту: CS2, Dota 2, GTA V летают без лагов.

Город: Краснодар, Фестивальный мкр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','34500.00','active','2026-11-11T15:20:37.372Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (51,23,20,'Телевизор LG OLED55C3RLA 55" 4K','Идеальный чёрный, 120 Гц, HDMI 2.1 под PS5 и Xbox. Без выгораний, родной пульт Magic.

Город: Нижний Новгород, Нижегородский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','99000.00','active','2026-11-22T17:48:54.322Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (52,24,20,'Телевизор Samsung QLED 50" 4K Smart TV','Яркая матрица, Tizen OS, AirPlay 2. Настенный кронштейн отдам вместе с ТВ.

Город: Самара, Октябрьский р-н.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','46500.00','active','2026-12-02T01:51:22.183Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (53,25,20,'Телевизор Sony Bravia 65" 4K HDR','Шикарная цветопередача и обработка движения. Android TV, пульт с голосом.

Город: Ростов-на-Дону, Северный.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','79900.00','active','2026-11-19T18:36:15.490Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (54,26,20,'Телевизор Xiaomi TV A Pro 43" 4K','Безрамочный дизайн, Google TV, Bluetooth-пульт. В заводской коробке, почти новый.

Город: Уфа, Советский р-н.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','23900.00','active','2026-12-02T14:01:46.902Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (55,27,20,'Телевизор Philips 55" Ambilight 4K','Фирменная подсветка Ambilight 3-сторонняя, отличное состояние, битых пикселей нет.

Город: Москва, р-н Хамовники.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','52000.00','active','2026-12-12T16:45:38.048Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (56,28,20,'Телевизор Hisense 50" ULED 4K','Поддержка Dolby Vision и Dolby Atmos, работает плавно, ножки и коробка в наличии.

Город: Москва, м. Сокол.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','34500.00','active','2026-11-15T05:13:57.873Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (57,29,20,'Телевизор LG 32" Smart TV Full HD для кухни','Компактный, встроенный Wi-Fi, YouTube и кинотеатры. Показывает чётко.

Город: Санкт-Петербург, м. Василеостровская.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','14500.00','active','2026-12-17T15:35:34.944Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (58,30,20,'Телевизор TCL 55" QLED 144 Гц','Отличный вариант под консоль и кино, свежая модель, гарантийный талон есть.

Город: Санкт-Петербург, м. Московская.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','42900.00','active','2026-11-11T18:38:02.749Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (59,23,21,'PlayStation 5 Slim 1 ТБ с дисководом','Не шумит, не греется, оригинальный DualSense и все провода. Можно проверить в любой игре.

Город: Казань, Вахитовский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','51900.00','active','2026-11-07T03:23:33.398Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (60,24,21,'PlayStation 4 Pro 1 ТБ + 2 геймпада','Последняя ревизия CUH-7208B, тихая. В комплекте 3 диска с хитами и зарядная станция.

Город: Екатеринбург, Центр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','26500.00','active','2026-11-14T17:00:07.044Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (61,25,21,'Xbox Series X 1 ТБ + геймпад','Состояние отличное, пломбы на месте. Коробка, родной HDMI 2.1. Без банов.

Город: Новосибирск, Заельцовский р-н.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','45900.00','active','2026-11-11T20:56:36.464Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (62,26,21,'Steam Deck 512 ГБ LCD + кейс','Антибликовое стекло, чехол, оригинальная зарядка. Батарея в отличном состоянии.

Город: Краснодар, Фестивальный мкр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','39500.00','active','2026-11-09T02:40:58.492Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (63,27,21,'Nintendo Switch OLED 64 ГБ White','Стекло на экране с первого дня, стики не дрифтят. Док-станция и Joy-Con Grip в комплекте.

Город: Нижний Новгород, Нижегородский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','24900.00','active','2026-11-12T05:14:47.253Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (64,28,21,'Xbox One S 1 ТБ + 2 джойстика','Полностью исправна, отлично подойдёт для FIFA и семейных игр. Любая проверка.

Город: Самара, Октябрьский р-н.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','16500.00','active','2026-11-11T02:20:00.412Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (65,29,21,'PlayStation 3 Slim 320 ГБ','Живая консоль в хорошем состоянии, геймпад, кабель питания и HDMI.

Город: Ростов-на-Дону, Северный.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','11900.00','active','2026-11-29T00:59:38.916Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (66,30,21,'Nintendo Wii U Deluxe 32 ГБ','Редкий полный комплект с GamePad и блоками питания. Экран без царапин.

Город: Уфа, Советский р-н.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','14500.00','active','2026-11-09T10:34:17.173Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (67,23,23,'Toyota Camry 2.5 AT, 2019, 82 000 км','Один собственник, зелёная автотека, без ДТП. Обслуживание у дилера, два комплекта колёс.

Город: Москва, р-н Хамовники.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','2690000.00','active','2026-11-05T19:51:38.992Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (68,24,23,'Lada Vesta 1.6 MT, 2023, 24 000 км','Состояние нового авто, кондиционер, обогрев сидений и лобового. Заводской окрас.

Город: Москва, м. Сокол.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','1390000.00','active','2026-11-09T03:16:13.476Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (69,25,23,'BMW 3 серии G20 2.0 AT, 2020, 68 000 км','М-пакет, LED оптика, цифровая приборка, камера 360. Полностью обслужен.

Город: Санкт-Петербург, м. Василеостровская.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','3450000.00','active','2026-11-07T19:09:53.727Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (70,26,23,'Mercedes-Benz E-класс 2.0 AT, 2019, 95 000 км','Комфортный бизнес-седан, салон кожа, без вложений. Своевременное ТО каждые 8 тыс. км.

Город: Санкт-Петербург, м. Московская.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','3290000.00','active','2026-12-17T14:33:07.792Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (71,27,23,'Volkswagen Tiguan 2.0 TSI DSG 4Motion, 2021','Полный привод, панорама, адаптивный круиз. Оригинал ПТС, зимняя резина в комплекте.

Город: Казань, Вахитовский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','2890000.00','active','2026-11-07T05:25:20.911Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (72,28,23,'Mazda CX-5 2.5 AT AWD, 2022, 41 000 км','Бережная эксплуатация, бронеплёнка спереди, бесключевой доступ, проекция на стекло.

Город: Екатеринбург, Центр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','3150000.00','active','2026-12-14T00:22:12.733Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (73,29,23,'Kia Rio 1.6 AT, 2021, 56 000 км','Не такси, один владелец. Чистый ухоженный салон, сигнализация с автозапуском.

Город: Новосибирск, Заельцовский р-н.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','1490000.00','active','2026-12-11T00:21:13.233Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (74,30,23,'Skoda Octavia 1.4 TSI AT, 2022, 49 000 км','Экономичный и вместительный лифтбек, подогревы всех сидений, CarPlay/Android Auto.

Город: Краснодар, Фестивальный мкр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','2190000.00','active','2026-12-16T16:07:49.245Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (75,23,24,'КАМАЗ-65115 самосвал, 2018','Полностью на ходу, двигатель обслужен, резина остаток 75%. Готов к работе сразу.

Город: Нижний Новгород, Нижегородский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','3650000.00','active','2026-12-12T00:28:16.970Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (76,24,24,'Volvo FH 460 седельный тягач, 2019','Евро-5, ретардер, два бака, стояночный кондиционер. История обслуживания прозрачная.

Город: Самара, Октябрьский р-н.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','6450000.00','active','2026-11-12T11:43:39.239Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (77,25,24,'Mercedes-Benz Actros 2545 с КМУ','Бортовой с краном-манипулятором, стрела сухая без течей. Документы в полном порядке.

Город: Ростов-на-Дону, Северный.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','7200000.00','active','2026-11-17T00:55:18.890Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (78,26,24,'Scania R450 тягач 4x2, 2020','Пробег трассовый, кабина высокая, холодильник и автономка. Без юридических ограничений.

Город: Уфа, Советский р-н.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','6900000.00','active','2026-11-26T21:46:32.357Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (79,27,24,'Isuzu Elf 3.5 т фургон, 2021','Промтоварный фургон, категория C, надёжный дизель, маленький расход.

Город: Москва, р-н Хамовники.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','2850000.00','active','2026-11-29T12:04:16.094Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (80,28,24,'ГАЗель Next борт/тент 4.2 м, 2022','Не перегружалась, рама целая, ГБО вписано. Кабина чистая, без вложений.

Город: Москва, м. Сокол.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','1790000.00','active','2026-11-11T09:04:23.597Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (81,29,24,'DAF XF 105.460 тягач, 2016','После ТО, заменены масла и фильтры, КПП автомат, хорошая резина вкруг.

Город: Санкт-Петербург, м. Василеостровская.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','3850000.00','active','2026-12-03T14:44:38.379Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (82,30,24,'Iveco Stralis 460, 2017','Рабочая лошадка под межгород, тахограф, рация, спальник. Осмотр по договорённости.

Город: Санкт-Петербург, м. Московская.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','3490000.00','active','2026-11-06T23:02:32.126Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (83,23,25,'Экскаватор-погрузчик Caterpillar 420E','Наработка 6 200 м/ч, гидравлика сухая, ковш и телескоп без люфтов. Стоит на учёте.

Город: Казань, Вахитовский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','4950000.00','active','2026-11-07T12:16:33.333Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (84,24,25,'Гусеничный экскаватор 20 т, 2019','Полностью исправен, быстрый съём, доп. гидролиния под гидромолот.

Город: Екатеринбург, Центр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','6800000.00','active','2026-11-07T17:10:15.385Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (85,25,25,'Бульдозер Cat D9T после капремонта','Ходовая 80%, рыхлитель, обслужен, готов к тяжёлым земляным работам.

Город: Новосибирск, Заельцовский р-н.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','8500000.00','active','2026-12-03T00:39:48.097Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (86,26,25,'Мини-погрузчик Bobcat S650, 2020','Компактный и манёвренный, в комплекте ковш и паллетные вилы. Отличное состояние.

Город: Краснодар, Фестивальный мкр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','3150000.00','active','2026-11-23T07:47:16.823Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (87,27,25,'Автокран Liebherr 25 т стрела 28 м','Все системы безопасности исправны, свежий ЧТО/ПТО, работал аккуратно.

Город: Нижний Новгород, Нижегородский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','7400000.00','active','2026-11-19T13:39:39.820Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (88,28,25,'Автобетоносмеситель 9 м³, 2018','Бочка не течёт, лопасти целые, шасси обслужено. Можно сразу на объект.

Город: Самара, Октябрьский р-н.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','3950000.00','active','2026-11-22T15:18:49.298Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (89,29,25,'Грунтовый каток вибрационный 12 т','Хорошее рабочее состояние, вибрация работает штатно, двигатель без дыма.

Город: Ростов-на-Дону, Северный.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','2890000.00','active','2026-11-22T15:11:30.453Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (90,30,25,'Автовышка коленчатая 18 м','Люлька с электроизоляцией, управление с пульта в корзине и снизу.

Город: Уфа, Советский р-н.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','2650000.00','active','2026-12-11T15:13:35.390Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (91,23,26,'Yamaha MT-07 689 см³, 2022','Идеальный городской нейкед, ABS, пробег 6 400 км. Дуги, ветровик, цепь смазана.

Город: Москва, р-н Хамовники.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','785000.00','active','2026-11-09T06:29:39.976Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (92,24,26,'Honda CBR600RR, 2018','Пластик целый, двигатель работает ровно, резина свежая Michelin. Без падений.

Город: Москва, м. Сокол.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','690000.00','active','2026-11-22T22:42:52.733Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (93,25,26,'Kawasaki Z800 ABS, 2016','Харизматичный стритфайтер, прямоток с DB-киллером, обслужена вилка и тормоза.

Город: Санкт-Петербург, м. Василеостровская.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','540000.00','active','2026-12-02T01:42:19.235Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (94,26,26,'Ducati Monster S4R, 2015','Обслужен к сезону, ремни менялись недавно, оригинальный выхлоп Termignoni.

Город: Санкт-Петербург, м. Московская.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','620000.00','active','2026-11-17T04:54:36.004Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (95,27,26,'Harley-Davidson Sportster 1200, 2017','Гаражное хранение, чистый звук, кофры и спинка пассажира в комплекте.

Город: Казань, Вахитовский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','960000.00','active','2026-12-05T11:29:21.099Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (96,28,26,'Скутер Vespa Primavera 125','Стильный городской скутер, экономичный, легко парковать. Два ключа.

Город: Екатеринбург, Центр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','295000.00','active','2026-11-15T20:27:25.134Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (97,29,26,'Городской макси-скутер 300 см³','Большой багажник под два шлема, высокий ветровик, инжектор, расход 3.2 л.

Город: Новосибирск, Заельцовский р-н.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','235000.00','active','2026-11-22T05:25:15.926Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (98,30,26,'Спортбайк 400 см³ для начинающих','Лёгкий и послушный, отличный первый мотоцикл. Документы чистые, готов к переоформлению.

Город: Краснодар, Фестивальный мкр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','265000.00','active','2026-11-06T16:02:44.101Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (99,23,27,'Детейлинг и полировка автомобиля','Восстановительная полировка кузова, керамика, химчистка салона с паром. Работаем по записи.

Город: Нижний Новгород, Нижегородский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','8500.00','active','2026-12-07T09:51:15.346Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (100,24,27,'Шиномонтаж и балансировка R13–R22','Сезонная переобувка без очередей, правка дисков, хранение шин.

Город: Самара, Октябрьский р-н.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','1800.00','active','2026-11-12T03:26:26.996Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (101,25,27,'Ремонт авто и компьютерная диагностика','Диагностика двигателя, ходовая, замена масла и колодок, электрика. Гарантия на работы.

Город: Ростов-на-Дону, Северный.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','2000.00','active','2026-11-29T16:49:57.247Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (102,26,27,'Сварочные работы любой сложности','Аргон, полуавтомат, металлоконструкции, ворота, заборы, выезд по городу.

Город: Уфа, Советский р-н.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','3000.00','active','2026-11-27T00:31:24.925Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (103,27,27,'Сборка и ремонт мебели, мастер на час','Шкафы-купе, кухни, навеска полок, замена фурнитуры. Свой профессиональный инструмент.

Город: Москва, р-н Хамовники.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','1200.00','active','2026-11-17T21:25:33.741Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (104,28,27,'Косметический ремонт квартир и покраска','Покраска стен и потолков, обои, ламинат, плинтуса. Аккуратно, без предоплаты.

Город: Москва, м. Сокол.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','1500.00','active','2026-12-06T18:57:53.851Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (105,29,27,'Услуги сантехника — выезд за 40 минут','Устранение течей, установка смесителей, унитазов, бойлеров и стиральных машин.

Город: Санкт-Петербург, м. Василеостровская.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','1000.00','active','2026-12-09T10:31:46.121Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (106,30,27,'Установка и обслуживание кондиционеров','Монтаж сплит-систем с пылесосом, заправка фреоном, чистка и дезинфекция.

Город: Санкт-Петербург, м. Московская.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','9500.00','active','2026-11-27T00:22:53.440Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (107,23,29,'Вечернее чёрное платье миди, размер S','Плотная струящаяся ткань, красиво сидит по фигуре. Надевала один раз на мероприятие.

Город: Казань, Вахитовский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','3800.00','active','2026-11-04T21:07:09.333Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (108,24,29,'Тёплая парка зимняя с капюшоном, M','До -25 °C, непродуваемая ткань, съёмный мех. Чистая, после химчистки.

Город: Екатеринбург, Центр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','7900.00','active','2026-11-16T20:46:47.688Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (109,25,29,'Классический костюм брючный, размер 44','Красивый насыщенный оттенок, аккуратный крой, подойдёт в офис и на выход.

Город: Новосибирск, Заельцовский р-н.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','5200.00','active','2026-11-12T22:33:19.295Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (110,26,29,'Летнее лёгкое платье, размер XS/S','Хлопок, не просвечивает, очень комфортное в жару. Состояние идеальное.

Город: Краснодар, Фестивальный мкр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','2200.00','active','2026-12-13T01:00:05.927Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (111,27,29,'Платье с корсетом и юбкой, размер S','Эффектный фасон на праздник или фотосессию. Молния работает плавно, без дефектов.

Город: Нижний Новгород, Нижегородский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','4500.00','active','2026-11-08T02:01:51.709Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (112,28,29,'Укороченный сарафан в клетку, размер M','Мягкий приятный материал, хорошо сочетается с водолазкой и кедами.

Город: Самара, Октябрьский р-н.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','1900.00','active','2026-12-16T06:04:31.370Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (113,29,29,'Серое базовое платье-футляр, размер 46','Универсальное, не мнётся, отлично держит форму после стирки.

Город: Ростов-на-Дону, Северный.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','2600.00','active','2026-12-10T06:55:09.405Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (114,30,29,'Стильный женский тренч оверсайз, размер M','Базовый бежевый цвет, пояс и подкладка, идеально на весну и осень.

Город: Уфа, Советский р-н.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','5900.00','active','2026-12-05T18:22:31.979Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (115,23,30,'Рубашка в сине-чёрную клетку, размер L','100% хлопок, мягкая фланель. Без катышков и следов носки, замеры пришлю.

Город: Москва, р-н Хамовники.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','1900.00','active','2026-11-13T17:33:37.403Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (116,24,30,'Чёрная футболка с принтом, размер M','Плотный трикотаж, принт не трескается. Надевалась пару раз.

Город: Москва, м. Сокол.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','1100.00','active','2026-11-25T18:56:15.307Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (117,25,30,'Рубашка мужская с коротким рукавом, XL','Лёгкая дышащая ткань на лето, ровные швы, все пуговицы на месте.

Город: Санкт-Петербург, м. Василеостровская.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','1500.00','active','2026-11-19T07:36:09.461Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (118,26,30,'Клетчатая повседневная рубашка, размер M','Стильно смотрится под джинсы и чиносы. Состояние новой вещи.

Город: Санкт-Петербург, м. Московская.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','1700.00','active','2026-11-10T03:06:55.433Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (119,27,30,'Базовая фланелевая рубашка, размер L','Тёплая, удобная посадка Regular Fit. Отправлю Авито-доставкой.

Город: Казань, Вахитовский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','2100.00','active','2026-12-01T19:40:06.244Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (120,28,30,'Зимняя парка мужская тёплая, размер XL','Мембрана, защита от ветра и снега, много карманов. Носилась один сезон.

Город: Екатеринбург, Центр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','8900.00','active','2026-12-16T08:24:24.025Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (121,29,30,'Мужской классический плащ-тренч, размер 50','Лаконичный крой, влагозащитная пропитка, состояние отличное.

Город: Новосибирск, Заельцовский р-н.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','6400.00','active','2026-11-22T22:34:52.665Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (122,30,30,'Утеплённая клетчатая рубашка-куртка, L','Плотный верх, можно носить вместо ветровки осенью и весной.

Город: Краснодар, Фестивальный мкр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','3400.00','active','2026-11-07T08:32:36.469Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (123,23,31,'Кроссовки Nike Air Jordan 1 Red/Black, 43','Культовая расцветка, натуральная кожа. Коробка сохранена, подошва почти без износа.

Город: Нижний Новгород, Нижегородский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','11900.00','active','2026-11-25T06:16:11.851Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (124,24,31,'Кроссовки Nike Air Force 1 белые, 42','Классика, аккуратные, чистые, стельки свежие. Удобны на каждый день.

Город: Самара, Октябрьский р-н.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','7900.00','active','2026-12-01T04:48:06.337Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (125,25,31,'Кроссовки Adidas Superstar, 44','Знаменитый нос-ракушка, крепкая подошва, отличное состояние.

Город: Ростов-на-Дону, Северный.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','6500.00','active','2026-11-12T23:01:01.653Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (126,26,31,'Кроссовки Puma Future Rider, 42.5','Лёгкие ретро-раннеры, очень мягкая амортизация, яркое сочетание цветов.

Город: Уфа, Советский р-н.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','5800.00','active','2026-11-16T13:34:21.064Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (127,27,31,'Высокие кеды Converse Chuck Taylor чёрные, 43','Текстиль целый, шнурки новые, носил очень аккуратно.

Город: Москва, р-н Хамовники.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','4200.00','active','2026-11-10T12:59:19.050Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (128,28,31,'Спортивные кроссовки Off-White/Red, 44','Дышащий верх, удобная фиксация стопы, подойдут для зала и прогулок.

Город: Москва, м. Сокол.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','4900.00','active','2026-12-06T14:58:36.476Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (129,29,31,'Бутсы Nike для спорта, размер 42','Цепкая подошва, лёгкие, использовались несколько тренировок.

Город: Санкт-Петербург, м. Василеостровская.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','5200.00','active','2026-12-15T05:29:41.306Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (130,30,31,'Кроссовки повседневные белые с красным, 41','Универсальная модель на весну-лето, чистые, без посторонних запахов.

Город: Санкт-Петербург, м. Московская.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','4400.00','active','2026-11-04T06:04:51.663Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (131,23,32,'Туфли-лодочки Calvin Klein, размер 38','Устойчивый каблук, натуральная кожа, надеты один раз в помещении.

Город: Казань, Вахитовский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','6900.00','active','2026-11-11T17:16:21.471Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (132,24,32,'Красные женские туфли на каблуке, 37','Яркий акцент к вечернему образу, удобная колодка, набойки целые.

Город: Екатеринбург, Центр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','3500.00','active','2026-11-26T03:16:35.032Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (133,25,32,'Золотистые туфли праздничные, размер 39','Эффектно смотрятся на свету, мягкая стелька, состояние отличное.

Город: Новосибирск, Заельцовский р-н.
Возможна доставка по городу и отправка в регионы. Разумный торг при осмотре.','4100.00','active','2026-11-24T15:52:19.326Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (134,26,32,'Домашние тапочки/слиперы, размер 38','Уютные и лёгкие, тёмно-коричневая отделка, абсолютно новые.

Город: Краснодар, Фестивальный мкр.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','1600.00','active','2026-12-06T11:57:13.620Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (135,27,32,'Женские туфли классические бежевые, 37.5','Подойдут и в офис, и на праздник, аккуратное хранение в коробке.

Город: Нижний Новгород, Нижегородский р-н.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','3900.00','active','2026-11-13T05:54:15.515Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (136,28,32,'Женские кеды белые базовые, размер 38','Легко комбинируются с платьями и джинсами, чистая подошва.

Город: Самара, Октябрьский р-н.
Самовывоз, проверка перед покупкой. Разумный торг при осмотре.','3200.00','active','2026-11-15T21:02:31.198Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (137,29,32,'Женские кроссовки лёгкие беговые, 39','Амортизирующая подошва, дышащая сетка, отличное состояние.

Город: Ростов-на-Дону, Северный.
Возможна доставка по городу и отправка в регионы. Без торга, цена окончательная.','4200.00','active','2026-11-22T22:04:39.302Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (138,30,32,'Женские босоножки на танкетке, размер 37','Очень удобные для долгих прогулок летом, ремешки не натирают.

Город: Уфа, Советский р-н.
Самовывоз, проверка перед покупкой. Без торга, цена окончательная.','2700.00','active','2026-12-12T10:48:56.919Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (139,23,16,'iPhone 14 Pro Max 256 ГБ Deep Purple','АКБ 93%, экран без царапин, полный комплект с коробкой.

Город: Москва, р-н Хамовники.','82000.00','pending','2026-12-16T19:01:54.302Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (140,24,18,'MacBook Air 15 M3 16/512 ГБ','Почти новый, пара циклов зарядки, гарантия магазина.

Город: Москва, м. Сокол.','124000.00','pending','2026-12-18T19:38:48.426Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (141,25,23,'Hyundai Solaris 1.6 AT, 2020, 62 000 км','Зелёная автотека, один владелец, зимняя резина.

Город: Санкт-Петербург, м. Василеостровская.','1320000.00','pending','2026-12-17T02:36:03.500Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (142,26,21,'Steam Deck OLED 512 ГБ','Яркий OLED экран, родной чехол и зарядка, состояние идеальное.

Город: Санкт-Петербург, м. Московская.','53000.00','pending','2026-12-17T15:47:02.688Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (143,27,27,'Грузоперевозки на ГАЗели с грузчиками','Квартирные и офисные переезды, аккуратная погрузка, без выходных.

Город: Казань, Вахитовский р-н.','1400.00','pending','2026-12-18T08:58:11.180Z',NULL,'+70000000000');
INSERT INTO public.listings ("id","author_id","category_id","title","description","price","status","created_at","rejection_reason","contact_phone") OVERRIDING SYSTEM VALUE VALUES (144,28,31,'Кроссовки Adidas Campus 43 размер','Замша в отличном состоянии, коробка в наличии.

Город: Екатеринбург, Центр.','7200.00','pending','2026-12-17T10:53:50.569Z',NULL,'+70000000000');
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (17,16,'/uploads/listings/1a589583-f0bb-4507-b886-6f6465584f7b.png',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (18,16,'/uploads/listings/25d062c0-b204-4b5a-868b-905eaa7da0db.png',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (19,16,'/uploads/listings/f5303a82-2104-4de5-84a1-596513da3156.png',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (23,19,'/uploads/listings/0aa6bc9c-f76e-45c7-b62a-0c10a42b5ea3.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (24,19,'/uploads/listings/6cd48f5c-5565-4151-8728-01b7916e35ec.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (25,19,'/uploads/listings/4aeb59c6-c684-4a67-925e-0061607d7aa0.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (26,20,'/uploads/listings/1e06dd6f-2212-4024-b1c5-0ab5d75086fb.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (27,20,'/uploads/listings/8f1005a3-9655-43b5-96cd-2eb8b316bb73.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (28,20,'/uploads/listings/7c3de750-d12d-4094-9611-95f40fffcfd5.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (29,21,'/uploads/listings/2f80bc40-4884-4b4b-8d6f-35000a5b2e2c.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (30,21,'/uploads/listings/d2015023-d5a9-48a8-8df5-d29c42e99e1c.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (31,21,'/uploads/listings/81e92922-c642-459c-b921-32b70b9946db.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (32,22,'/uploads/listings/7350e0be-b7d5-49eb-8303-005802457f34.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (33,22,'/uploads/listings/0f4bc29f-e7c7-4589-8dd2-0e418f7548d7.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (34,22,'/uploads/listings/d1fec483-0899-41f0-8242-efc902e407a7.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (35,23,'/uploads/listings/778101fe-8c70-43bf-b5ce-afa7309c0800.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (36,23,'/uploads/listings/d30bd8e0-e827-4765-8d24-3a5f20d6eee3.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (37,23,'/uploads/listings/0261dc48-330a-4c11-8f38-66fc7a3bfb75.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (38,24,'/uploads/listings/29fe6d5c-5012-4c3d-812e-535dad7ebc30.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (39,24,'/uploads/listings/124df67d-3c81-449f-b92c-d42e25f08521.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (40,24,'/uploads/listings/9897c982-154b-4c44-b9c6-25e308cacab5.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (41,25,'/uploads/listings/70c67bf9-a9fb-4d17-a77d-5f7d40dbe19d.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (42,25,'/uploads/listings/9b54a610-fc2b-49c8-990f-fd7dada329c9.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (43,25,'/uploads/listings/8087bf95-51fb-4ea8-8936-a598267da7e1.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (44,26,'/uploads/listings/9bf5575e-191a-4e95-a30b-8ec435739af8.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (45,26,'/uploads/listings/d2476696-a6b6-4f73-9433-854fcc3e477e.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (46,26,'/uploads/listings/9691d008-2eaf-4cd8-af07-92c702d7ec34.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (47,27,'/uploads/listings/79f56755-9eba-4cca-95f5-6a459ef03a46.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (48,28,'/uploads/listings/d85aa4d7-db1a-4d08-a4b6-b01b6e987a30.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (49,29,'/uploads/listings/979aad95-f59b-4bba-aef7-f337e7039fa4.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (50,30,'/uploads/listings/fd295a52-6069-4ed9-9df5-19c72caf4335.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (51,31,'/uploads/listings/e4c65bdb-7bbf-4c1b-8103-1ac26b58d754.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (52,32,'/uploads/listings/9de23340-519c-43a6-a4cb-dc80a9160b0e.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (53,33,'/uploads/listings/5ee3b89c-1179-4e6a-b3e2-e18cd4b3308a.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (54,34,'/uploads/listings/40d2169d-3d1a-4805-9509-699e230d0b3f.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (55,35,'/uploads/listings/e7a2a7c3-b1a4-4248-8699-05014da4b371.png',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (56,36,'/uploads/listings/fe28e002-7628-4416-9ef5-9579c67af490.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (57,37,'/uploads/listings/2226e385-4551-4119-b598-b61083109d22.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (58,37,'/uploads/listings/f39fbd7f-e576-435a-8cbc-b33d9a955f0f.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (59,37,'/uploads/listings/9889defa-0fd5-4504-a8ca-5b193971f9a2.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (60,38,'/uploads/listings/892bf218-1ea1-4eda-8f3f-f807581e3959.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (61,38,'/uploads/listings/5198e684-6f5d-4d6c-8a8d-848257a4f3bc.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (62,38,'/uploads/listings/29bfdf2e-c99d-422a-8e1d-084ab9acaf7c.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (63,39,'/uploads/listings/7d42fd27-117d-4ccc-8322-5d27df528db6.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (64,39,'/uploads/listings/67153e81-3973-4383-acf8-a260a2ac0180.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (65,39,'/uploads/listings/7dc08ec2-e936-4048-b240-0de7d1a25db4.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (66,40,'/uploads/listings/88570372-e81a-4a56-a819-57b9ad7bf933.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (67,40,'/uploads/listings/cc07aad7-d87b-453a-97a6-22c8e6bbf7f1.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (68,40,'/uploads/listings/e889bbbe-e429-43a4-99ca-7ece8e64d650.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (69,41,'/uploads/listings/53aaa47a-7cc3-4b31-8fd7-7e08d33f2f66.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (70,41,'/uploads/listings/1407d0a2-12c4-41a9-b6bc-23f320fbff42.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (71,41,'/uploads/listings/d76db016-8e3f-4c05-917a-0ed10a316d7c.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (72,42,'/uploads/listings/e7a2a7c3-b1a4-4248-8699-05014da4b371.png',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (73,43,'/uploads/listings/f1d59c04-e46e-4146-944c-800bb5e35e69.png',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (74,44,'/uploads/listings/4558b131-f739-4042-870f-96f4473e04f0.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (75,45,'/uploads/listings/ccf46966-006a-437e-bbca-7680dfa7de14.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (76,46,'/uploads/listings/12954233-a54c-411d-913c-265594e0d02d.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (77,47,'/uploads/listings/fda36797-ef70-4170-9371-3e281bf39ced.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (78,48,'/uploads/listings/78953372-32fb-4822-bea0-7497e61c1e1f.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (79,49,'/uploads/listings/6c5176c9-e807-468c-8205-278c4d452221.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (80,50,'/uploads/listings/f1d59c04-e46e-4146-944c-800bb5e35e69.png',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (81,51,'/uploads/listings/8776e33d-667a-4074-b084-8c57792f845d.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (82,52,'/uploads/listings/86ed8015-d34f-44b2-a9d6-c799acb5b016.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (83,53,'/uploads/listings/66bf3021-aad1-43e5-9917-48fb34b10cc0.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (84,54,'/uploads/listings/8776e33d-667a-4074-b084-8c57792f845d.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (85,55,'/uploads/listings/86ed8015-d34f-44b2-a9d6-c799acb5b016.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (86,56,'/uploads/listings/66bf3021-aad1-43e5-9917-48fb34b10cc0.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (87,57,'/uploads/listings/8776e33d-667a-4074-b084-8c57792f845d.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (88,58,'/uploads/listings/86ed8015-d34f-44b2-a9d6-c799acb5b016.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (89,59,'/uploads/listings/8d154ac2-ce65-4fe9-946d-ea339f56bfcc.png',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (90,60,'/uploads/listings/a7b2aa42-3706-4cee-886e-2388c9d7f6ef.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (91,61,'/uploads/listings/c8528a5c-8c79-4cfa-8cda-d47855d6b358.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (92,62,'/uploads/listings/aac2e7bc-001e-454c-ac5c-70a49f1702fa.png',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (93,63,'/uploads/listings/ec65890e-9393-47cb-ab92-687bcdf978af.png',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (94,64,'/uploads/listings/58c4b631-61fa-4709-8d4f-7b205c642d60.png',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (95,65,'/uploads/listings/5c22899c-af96-4b9d-b686-3a4f9aac062b.png',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (96,66,'/uploads/listings/821ad4b0-42e1-44cc-832f-d0cfb7231259.png',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (97,67,'/uploads/listings/ebea904b-7742-4a1a-85c7-04b0fd7c6484.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (98,68,'/uploads/listings/6f544ce3-2d46-4f04-9007-848e76ec66ad.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (99,69,'/uploads/listings/0adcd5d3-36d3-4941-951c-0190b7fd9427.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (100,70,'/uploads/listings/8479bfac-2a03-4363-b616-1446e5416355.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (101,71,'/uploads/listings/227143a0-232c-4697-a68d-a4be55be669c.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (102,72,'/uploads/listings/7ea6de48-916b-47d4-972a-58366de7fb70.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (103,73,'/uploads/listings/2b3cc4aa-27dd-46b6-9cec-ede85faaec69.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (104,74,'/uploads/listings/585e8b03-8f7e-49ba-8212-10f47bb9e4f8.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (105,75,'/uploads/listings/adb47964-2132-4da9-b3e7-5d9db18e823a.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (106,76,'/uploads/listings/bc725f6e-0344-4004-8719-afa325d84827.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (107,77,'/uploads/listings/9ca1cf2b-89bb-4660-96fa-fa6faf3467f4.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (108,78,'/uploads/listings/987fc961-e020-41c5-a185-cb20494b2730.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (109,79,'/uploads/listings/8b7db6a2-a3ef-4c39-9bba-3da5e3aef95d.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (110,80,'/uploads/listings/114741af-b6d6-4456-a712-9968d96fea0b.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (111,81,'/uploads/listings/8207c31c-ff1f-4e71-a176-4b4836ff6384.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (112,82,'/uploads/listings/0665a02e-2fc2-4485-8db3-c538065d8bfc.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (113,83,'/uploads/listings/b2e015a7-f9fe-4212-ba9c-bc1e13e57aee.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (114,84,'/uploads/listings/fc46fa1c-196c-4d0f-a599-f8dea5f1483e.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (115,85,'/uploads/listings/15d09cb1-457c-4370-8932-32056c2273d0.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (116,86,'/uploads/listings/c4b6735c-6694-4bd5-9177-ac22f6bfe40b.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (117,87,'/uploads/listings/d6e62ce1-e429-44ef-998d-e08a8c091060.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (118,88,'/uploads/listings/5ab37334-a406-4585-82ea-d35d5510061f.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (119,89,'/uploads/listings/edaea640-df51-49b4-b1ea-5106c46aa32c.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (120,90,'/uploads/listings/f72613a4-3f7d-47dc-85e9-d14436753062.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (121,91,'/uploads/listings/d2a4b480-9fb1-41f7-883c-0792165af524.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (122,92,'/uploads/listings/2d30fc72-0eaa-484d-aa9e-77ad52d2ee25.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (123,93,'/uploads/listings/00a5317f-2f98-4fa2-b391-dc6ad2fa41f4.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (124,94,'/uploads/listings/1e762f73-3f61-40cc-9d80-bfd69562f69d.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (125,95,'/uploads/listings/3f1e5133-d5f1-4b67-90b8-83f8695be8a8.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (126,96,'/uploads/listings/3b6b1ccf-1cb5-4c0f-ae93-6be618b6cc2e.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (127,96,'/uploads/listings/757de772-e086-4489-88e4-705bef47da02.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (128,96,'/uploads/listings/647fbf44-f58e-4346-9f77-632ebe503f7b.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (129,97,'/uploads/listings/56276b11-5b45-41de-9b94-34b68c546a2a.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (130,97,'/uploads/listings/68a65c30-35da-4c0b-b197-6aa986c8cc83.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (131,97,'/uploads/listings/d7e57902-4a75-4eec-a804-b6ae16d037ee.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (132,98,'/uploads/listings/61b65afa-8a56-423b-9a4a-d52bdb9e4696.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (133,98,'/uploads/listings/65c81cf2-69a6-4a60-89dd-a275ece67cd8.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (134,98,'/uploads/listings/c3efa5c0-4bc8-4acd-b897-b105618f029d.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (135,99,'/uploads/listings/87bea205-eb5c-4dfd-84d9-ec8070dae778.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (136,100,'/uploads/listings/b2ede835-bb4b-49a1-ba16-ac766140a9cb.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (137,101,'/uploads/listings/55829dcc-6b93-4f00-90d4-b68c801c2e47.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (138,102,'/uploads/listings/57019d65-f5ca-4787-9312-a0100036fb47.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (139,103,'/uploads/listings/ce693f26-04f8-4502-ac46-a707386d988a.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (140,104,'/uploads/listings/e6d7c871-9391-46fc-9bec-8a14563e33bb.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (141,105,'/uploads/listings/0723284d-55b6-405d-826c-6abd8dc41d7f.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (142,106,'/uploads/listings/ffe00f28-2f2b-4d7c-90a5-8b85c0dc3120.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (143,107,'/uploads/listings/0dd88dcb-9576-4f3a-97f2-692532bd26d7.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (144,107,'/uploads/listings/d98c1409-b233-4ecc-829e-3dc92b5164a2.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (145,107,'/uploads/listings/eaa912c2-d6a1-44bb-9e94-15bce07172c5.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (146,108,'/uploads/listings/1814be11-b2ce-4d9c-91da-929c647cbd75.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (147,109,'/uploads/listings/9d8f7b6f-e6ea-4a3c-a371-f58e09d34678.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (148,109,'/uploads/listings/75c07f15-a6d5-4827-9bd7-90c3e3943586.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (149,109,'/uploads/listings/2c5e7653-7770-410a-a3a0-20810a11d30b.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (150,110,'/uploads/listings/05902c8c-c34f-4b05-b491-b2031ca9bfde.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (151,110,'/uploads/listings/d1893de3-e6d9-4e56-b2e5-3eeda4cb3f7f.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (152,110,'/uploads/listings/96d67e1a-2b97-4370-a7cb-7b41bb3bd568.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (153,111,'/uploads/listings/8cef2738-1730-4117-ba81-3ae265455f39.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (154,111,'/uploads/listings/96ee3f09-639f-4e8e-8789-2b88939e6ec8.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (155,111,'/uploads/listings/39ec5fd1-0282-448d-92e5-55c9ed48907c.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (156,112,'/uploads/listings/06832426-1c6e-40d7-a92b-5d9144e5473b.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (157,112,'/uploads/listings/ca34fee0-0a82-405b-8515-5576b751bd22.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (158,112,'/uploads/listings/5c7bfffc-bc11-4960-939c-f9ef7f4d60d8.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (159,113,'/uploads/listings/555d3627-7801-493c-966a-8e1bd7fecd81.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (160,113,'/uploads/listings/39eff6b3-2617-45a2-84d6-99983fef4c6e.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (161,113,'/uploads/listings/ad00fa57-7e3b-4f05-a645-22c4c5868c62.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (162,114,'/uploads/listings/1814be11-b2ce-4d9c-91da-929c647cbd75.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (163,115,'/uploads/listings/c33e1c55-1e1c-4a96-9455-dc0c3cd2eb45.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (164,115,'/uploads/listings/83f40602-c556-4f94-aa20-4de18ffba81f.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (165,115,'/uploads/listings/606750ac-84b2-4776-8e3f-f68c880e4705.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (166,116,'/uploads/listings/c1083fe6-c55f-4929-ab21-d0614af7a423.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (167,116,'/uploads/listings/a6ebbdec-391f-4c17-bab5-fa58965b30a0.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (168,116,'/uploads/listings/9aac865d-df9e-45e3-9c9d-1ae3c915213f.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (169,117,'/uploads/listings/16b54b71-3dd1-440c-8235-0fcfeba9444c.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (170,117,'/uploads/listings/ade69331-b337-4b52-969a-d0652c463697.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (171,117,'/uploads/listings/1ed55031-3b31-4ac0-a5a6-5de23c603bad.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (172,118,'/uploads/listings/94bf3e7f-e5bd-43d3-bfdd-3378461369f5.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (173,118,'/uploads/listings/9d79b5b6-c82f-4f2d-84cd-24be49ca9285.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (174,118,'/uploads/listings/f1232a72-c206-4e05-bbf2-c3b93953f050.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (175,119,'/uploads/listings/7fbf8275-332a-4eeb-89b1-167e0c975d99.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (176,119,'/uploads/listings/fa8f8cd9-90fa-4277-b90e-d720c94eb317.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (177,119,'/uploads/listings/79e6b5c3-44ca-42c1-a2ec-fccac44a38bc.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (178,120,'/uploads/listings/a8be7117-f8d5-4d9b-bf11-9ce3de0b6ec1.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (179,121,'/uploads/listings/1814be11-b2ce-4d9c-91da-929c647cbd75.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (180,122,'/uploads/listings/a8be7117-f8d5-4d9b-bf11-9ce3de0b6ec1.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (181,123,'/uploads/listings/ae09ebec-18e1-4d8a-a9a6-424a246c3602.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (182,123,'/uploads/listings/052b3c85-477c-44e2-a273-697d1ed0a587.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (183,123,'/uploads/listings/0e15a1b7-4531-4f79-a436-427cb4c76b84.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (184,124,'/uploads/listings/aa92dcaf-4e1a-4be7-a30c-7f1e6cc1c569.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (185,125,'/uploads/listings/a1c520d4-a223-43df-81c2-c42d9a881f38.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (186,126,'/uploads/listings/18e4f7cc-6090-456e-a095-e244b573e717.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (187,126,'/uploads/listings/6204084a-ca60-4469-8f6a-a343eb8f7e9d.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (188,126,'/uploads/listings/e685a02d-8de9-4d64-8cd6-a5afb181d483.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (189,127,'/uploads/listings/bdade741-b0a5-48b2-9a5d-12a71240ba1c.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (190,128,'/uploads/listings/a7d8680d-33fd-4de5-a286-03a36148d214.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (191,128,'/uploads/listings/76f78693-5239-4fe4-b1eb-be122b99bb2b.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (192,128,'/uploads/listings/f4f7c829-626b-478e-8bb6-0f6d03cdfcfc.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (193,129,'/uploads/listings/f90be8a4-1199-4c13-8996-91235c2a4b22.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (194,129,'/uploads/listings/1dc6bda0-03e3-46ad-94ee-fa498ec963b6.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (195,129,'/uploads/listings/0ba76b68-18b5-4392-83f3-1922460f3329.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (196,130,'/uploads/listings/15e90514-368d-44ba-942c-715d66c03c6f.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (197,130,'/uploads/listings/ffa1fab8-45a9-48cd-bb23-926e318d7f78.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (198,130,'/uploads/listings/f0482076-af8d-41d8-8cbe-0c889d8e01ab.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (199,131,'/uploads/listings/1a6d243b-6f9e-4343-a743-a69dea889434.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (200,131,'/uploads/listings/21fece0f-5a36-42a1-a11d-7d8b5ecaf41c.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (201,131,'/uploads/listings/79accf48-9fa7-4294-9bd1-dc78f8909557.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (202,132,'/uploads/listings/f32aadb8-5503-4790-b0e7-232e6273c75f.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (203,132,'/uploads/listings/971728e5-01c8-4fc5-8684-ed3b1de9e430.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (204,132,'/uploads/listings/de6746d5-cece-4276-85d2-338ab2c10d00.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (205,133,'/uploads/listings/5b2591ff-6f10-4a88-b1cf-8c39bb3c3376.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (206,133,'/uploads/listings/5daca9b7-465b-474e-a548-9b30b9ff21eb.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (207,133,'/uploads/listings/d905d544-11b7-44ce-9b5b-3423911d4024.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (208,134,'/uploads/listings/06e5f543-fb9c-4811-a1d1-8f5d4a5e3ddb.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (209,134,'/uploads/listings/845c527a-a996-4e03-a93d-3f8e1d9c0905.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (210,134,'/uploads/listings/a881de8c-4934-41fa-8a70-79b640fc735e.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (211,135,'/uploads/listings/63cb096c-73ab-4f3e-9f81-7f3ee7533e54.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (212,135,'/uploads/listings/fea567bd-5dab-41f8-ba85-77e2e90868fc.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (213,135,'/uploads/listings/03953ff3-a65d-4f71-afca-4b9bfe1f0c87.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (214,136,'/uploads/listings/1a6d243b-6f9e-4343-a743-a69dea889434.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (215,136,'/uploads/listings/21fece0f-5a36-42a1-a11d-7d8b5ecaf41c.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (216,136,'/uploads/listings/79accf48-9fa7-4294-9bd1-dc78f8909557.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (217,137,'/uploads/listings/f32aadb8-5503-4790-b0e7-232e6273c75f.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (218,137,'/uploads/listings/971728e5-01c8-4fc5-8684-ed3b1de9e430.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (219,137,'/uploads/listings/de6746d5-cece-4276-85d2-338ab2c10d00.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (220,138,'/uploads/listings/5b2591ff-6f10-4a88-b1cf-8c39bb3c3376.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (221,138,'/uploads/listings/5daca9b7-465b-474e-a548-9b30b9ff21eb.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (222,138,'/uploads/listings/d905d544-11b7-44ce-9b5b-3423911d4024.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (223,139,'/uploads/listings/0aa6bc9c-f76e-45c7-b62a-0c10a42b5ea3.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (224,139,'/uploads/listings/6cd48f5c-5565-4151-8728-01b7916e35ec.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (225,139,'/uploads/listings/4aeb59c6-c684-4a67-925e-0061607d7aa0.webp',2);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (226,140,'/uploads/listings/fe28e002-7628-4416-9ef5-9579c67af490.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (227,141,'/uploads/listings/0adcd5d3-36d3-4941-951c-0190b7fd9427.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (228,142,'/uploads/listings/aac2e7bc-001e-454c-ac5c-70a49f1702fa.png',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (229,143,'/uploads/listings/ce693f26-04f8-4502-ac46-a707386d988a.jpg',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (230,144,'/uploads/listings/a7d8680d-33fd-4de5-a286-03a36148d214.webp',0);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (231,144,'/uploads/listings/76f78693-5239-4fe4-b1eb-be122b99bb2b.webp',1);
INSERT INTO public.listing_photos ("id","listing_id","url","position") OVERRIDING SYSTEM VALUE VALUES (232,144,'/uploads/listings/f4f7c829-626b-478e-8bb6-0f6d03cdfcfc.webp',2);
INSERT INTO public.favorites ("user_id","listing_id","created_at") VALUES (3,16,'2026-12-19T03:32:19.299Z');
SELECT setval(pg_get_serial_sequence('public.users', 'id'), (SELECT GREATEST(COALESCE(MAX(id), 1), 1) FROM public.users), true);
SELECT setval(pg_get_serial_sequence('public.categories', 'id'), (SELECT GREATEST(COALESCE(MAX(id), 1), 1) FROM public.categories), true);
SELECT setval(pg_get_serial_sequence('public.listings', 'id'), (SELECT GREATEST(COALESCE(MAX(id), 1), 1) FROM public.listings), true);
SELECT setval(pg_get_serial_sequence('public.listing_photos', 'id'), (SELECT GREATEST(COALESCE(MAX(id), 1), 1) FROM public.listing_photos), true);
COMMIT;
