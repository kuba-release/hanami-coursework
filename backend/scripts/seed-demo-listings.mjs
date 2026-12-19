import { randomUUID } from 'node:crypto';
import { readFile, mkdir, writeFile, rm, access } from 'node:fs/promises';
import { join, basename } from 'node:path';
import { fileURLToPath } from 'node:url';
import bcrypt from 'bcryptjs';
import pg from 'pg';

const __dirname = fileURLToPath(new URL('.', import.meta.url));
const backendDir = join(__dirname, '..');
const uploadsDir = join(backendDir, 'uploads', 'listings');
const isReset = process.argv.includes('--reset');

const USER_AGENT = 'HanamiDevSeeder/1.0 (https://localhost; local-dev-seed)';
const DEMO_EMAIL_DOMAIN = '@hanami-demo.local';

async function loadEnv() {
  const raw = await readFile(join(backendDir, '.env'), 'utf8');
  const env = {};
  for (const line of raw.split(/\r?\n/)) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith('#')) continue;
    const eq = trimmed.indexOf('=');
    if (eq === -1) continue;
    env[trimmed.slice(0, eq).trim()] = trimmed.slice(eq + 1).trim();
  }
  return env;
}

const DEMO_SELLERS = [
  { name: 'Алексей Морозов', email: `seller1${DEMO_EMAIL_DOMAIN}` },
  { name: 'Дмитрий Соколов', email: `seller2${DEMO_EMAIL_DOMAIN}` },
  { name: 'Екатерина Волкова', email: `seller3${DEMO_EMAIL_DOMAIN}` },
  { name: 'Иван Петров', email: `seller4${DEMO_EMAIL_DOMAIN}` },
  { name: 'Ольга Новикова', email: `seller5${DEMO_EMAIL_DOMAIN}` },
  { name: 'Сергей Кузнецов', email: `seller6${DEMO_EMAIL_DOMAIN}` },
  { name: 'Мария Лебедева', email: `seller7${DEMO_EMAIL_DOMAIN}` },
  { name: 'Андрей Смирнов', email: `seller8${DEMO_EMAIL_DOMAIN}` },
];

const CITIES = [
  'Москва, р-н Хамовники',
  'Москва, м. Сокол',
  'Санкт-Петербург, м. Василеостровская',
  'Санкт-Петербург, м. Московская',
  'Казань, Вахитовский р-н',
  'Екатеринбург, Центр',
  'Новосибирск, Заельцовский р-н',
  'Краснодар, Фестивальный мкр',
  'Нижний Новгород, Нижегородский р-н',
  'Самара, Октябрьский р-н',
  'Ростов-на-Дону, Северный',
  'Уфа, Советский р-н',
];

const OPERATOR_CODES = [
  '903', '905', '906', '909', '910', '912', '915', '916', '917', '918',
  '921', '925', '926', '929', '950', '951', '952', '953', '960', '961',
  '962', '963', '965', '967', '968', '977', '981', '985', '988', '991', '999',
];

const usedPhones = new Set();
function randomPhone() {
  while (true) {
    const code = OPERATOR_CODES[Math.floor(Math.random() * OPERATOR_CODES.length)];
    const tail = String(Math.floor(Math.random() * 10_000_000)).padStart(7, '0');
    const phone = `+7${code}${tail}`;
    if (!usedPhones.has(phone)) {
      usedPhones.add(phone);
      return phone;
    }
  }
}

function randomDateWithinDays(maxDaysAgo, indexOffset = 0) {
  const now = Date.now();
  const minMs = indexOffset * 25 * 60 * 1000;
  const maxMs = maxDaysAgo * 24 * 60 * 60 * 1000;
  return new Date(now - (minMs + Math.random() * Math.max(1000, maxMs - minMs)));
}

function pick(arr, i) {
  return arr[i % arr.length];
}

// 15 leaf categories × 8 active listings = 120 active listings (+ 6 pending below = 126 total)
const LISTINGS_BY_CATEGORY = {
  'Телефоны': [
    ['iPhone 15 Pro 256 ГБ Natural Titanium', 89900, 'Полный комплект, АКБ 96%, без царапин и сколов. Всегда в чехле и с защитным стеклом. Любые проверки на месте.'],
    ['iPhone 13 Pro 128 ГБ Graphite', 52500, 'Оригинал, не вскрывался, True Tone и Face ID работают. Коробка, кабель и два чехла в подарок.'],
    ['iPhone 14 128 ГБ Midnight', 48900, 'Ростест, батарея 91%. Экран в идеале, корпус без потёртостей. Отвязан от iCloud.'],
    ['Samsung Galaxy S23 Ultra 12/256 ГБ', 67000, 'Флагман в отличном состоянии. Стилус S-Pen на месте, камера снимает идеально. Коробка и зарядка 45 Вт.'],
    ['Xiaomi 13T Pro 12/512 ГБ', 41900, 'Очень быстрый смартфон с камерой Leica. Зарядка 120 Вт в комплекте, ни единой царапины.'],
    ['Google Pixel 8 8/128 ГБ Hazel', 38500, 'Чистый Android, шикарная камера. Использовался 5 месяцев бережно, полный комплект.'],
    ['iPhone 12 64 ГБ White', 26900, 'Хорошее рабочее состояние, АКБ 84%. Все функции исправны, без ремонтов.'],
    ['Oppo Reno 10 Pro 12/256 ГБ', 28400, 'AMOLED 120 Гц, быстрая зарядка SuperVOOC 80 Вт. Состояние близкое к новому, чек сохранился.'],
  ],
  'Бытовая техника': [
    ['Стиральная машина LG F2J3HS0W 7 кг', 26500, 'Прямой привод, тихая работа, обработка паром. Исправна полностью, подключена — можно проверить.'],
    ['Холодильник Bosch Serie 4 No Frost', 44900, 'Высота 203 см, серебристый, два независимых контура охлаждения. Без запахов, резинки целые.'],
    ['Кофемашина рожковая DeLonghi Dedica', 19500, 'Компактная, металлическая, взбивает плотную пену. В комплекте темпер, питчер и два фильтра.'],
    ['Микроволновая печь Panasonic 25 л инвертор', 9800, 'Гриль, авторазморозка, сенсорная панель. Чистая, использовалась редко.'],
    ['Посудомоечная машина Electrolux 45 см', 29000, 'Встраиваемая, на 9 комплектов, луч на полу. Работает тихо, все корзины без ржавчины.'],
    ['Робот-пылесос Roborock S7 с влажной уборкой', 24900, 'Лидар, карта помещений, подъём швабры на коврах. Новые фильтры и две тряпки в запас.'],
    ['Индукционная варочная панель Samsung', 21000, '4 конфорки, режим Boost, блокировка от детей. Стекло без трещин и сколов.'],
    ['Сушильная машина Whirlpool 8 кг', 36000, 'Тепловой насос, класс A++, бережная сушка шерсти и пуховиков. Самовывоз, помогу с погрузкой.'],
  ],
  'Ноутбуки': [
    ['Apple MacBook Pro 14 M1 Pro 16/512 ГБ', 112000, 'Space Grey, циклов зарядки 74, АКБ 94%. Оригинальная зарядка 67 Вт и коробка. Идеален для работы и монтажа.'],
    ['Apple MacBook Air 13 M2 8/256 ГБ', 74900, 'Тонкий, лёгкий, держит заряд весь день. Состояние нового, клавиатура с русской гравировкой.'],
    ['ASUS Zenbook Pro Duo OLED i7 / 16 ГБ / 1 ТБ', 98000, 'Два экрана, мощная графика RTX, идеально для дизайнеров и разработчиков.'],
    ['Lenovo ThinkPad X1 Carbon Gen 10', 84500, 'Корпоративный ультрабук, 16/512 ГБ, вес 1.1 кг, отличная клавиатура и матовый экран.'],
    ['Dell XPS 13 9300 Core i7 / 16 ГБ / 512 ГБ', 61000, 'Безрамочный экран 4K, алюминиевый корпус с карбоном. Не греется, аккумулятор живой.'],
    ['Huawei MateBook X Pro 16/1 ТБ', 68500, 'Сочный 3K сенсорный экран, лёгкий металлический корпус. Коробка, зарядка Type-C.'],
    ['Lenovo Yoga 920 трансформер 16/512 ГБ', 39900, 'Поворотный экран 360°, стилус в комплекте, удобен для учёбы и презентаций.'],
    ['Acer Nitro 5 RTX 3060 / 16 ГБ / 512 ГБ', 57500, 'Игровой ноутбук, экран 144 Гц. Чистился от пыли, менялась термопаста полгода назад.'],
  ],
  'Настольные компьютеры': [
    ['Игровой ПК RTX 4070 / Ryzen 7 7800X3D / 32 ГБ DDR5', 148000, 'Собран для 2K-игр на ультрах. SSD NVMe 1 ТБ, водянка 360 мм, тихий продуваемый корпус.'],
    ['Apple iMac 24 M4 16/512 ГБ', 132000, 'Отличное состояние, Magic Keyboard и Magic Mouse в комплекте. Яркий дисплей 4.5K.'],
    ['Apple Mac Studio M1 Max 32/512 ГБ', 145000, 'Компактная рабочая станция для видеомонтажа, 3D и звука. Бесшумная, полный комплект.'],
    ['Игровой ПК RTX 3060 Ti / i5-12400F / 16 ГБ', 64000, 'Тянет все актуальные игры в Full HD 120+ FPS. Любые стресс-тесты при вас.'],
    ['Офисный системный блок i3-12100 / 16 ГБ / SSD 512', 26500, 'Быстрый тихий компьютер для работы, 1С, браузера и учёбы. Windows установлена.'],
    ['Мини-ПК Beelink SER5 Ryzen 7 / 16/512 ГБ', 28900, 'Компактнее книги, тянет 4K и монтаж, крепится сзади монитора по VESA.'],
    ['Рабочая станция Xeon / 64 ГБ ECC / Quadro', 54000, 'Стабильная машина для CAD, рендера и виртуальных машин. Два SSD в RAID.'],
    ['Бюджетный игровой ПК GTX 1660 Super / Ryzen 5', 34500, 'Отлично подойдёт школьнику или студенту: CS2, Dota 2, GTA V летают без лагов.'],
  ],
  'Телевизоры': [
    ['Телевизор LG OLED55C3RLA 55" 4K', 99000, 'Идеальный чёрный, 120 Гц, HDMI 2.1 под PS5 и Xbox. Без выгораний, родной пульт Magic.'],
    ['Телевизор Samsung QLED 50" 4K Smart TV', 46500, 'Яркая матрица, Tizen OS, AirPlay 2. Настенный кронштейн отдам вместе с ТВ.'],
    ['Телевизор Sony Bravia 65" 4K HDR', 79900, 'Шикарная цветопередача и обработка движения. Android TV, пульт с голосом.'],
    ['Телевизор Xiaomi TV A Pro 43" 4K', 23900, 'Безрамочный дизайн, Google TV, Bluetooth-пульт. В заводской коробке, почти новый.'],
    ['Телевизор Philips 55" Ambilight 4K', 52000, 'Фирменная подсветка Ambilight 3-сторонняя, отличное состояние, битых пикселей нет.'],
    ['Телевизор Hisense 50" ULED 4K', 34500, 'Поддержка Dolby Vision и Dolby Atmos, работает плавно, ножки и коробка в наличии.'],
    ['Телевизор LG 32" Smart TV Full HD для кухни', 14500, 'Компактный, встроенный Wi-Fi, YouTube и кинотеатры. Показывает чётко.'],
    ['Телевизор TCL 55" QLED 144 Гц', 42900, 'Отличный вариант под консоль и кино, свежая модель, гарантийный талон есть.'],
  ],
  'Игровые приставки': [
    ['PlayStation 5 Slim 1 ТБ с дисководом', 51900, 'Не шумит, не греется, оригинальный DualSense и все провода. Можно проверить в любой игре.'],
    ['PlayStation 4 Pro 1 ТБ + 2 геймпада', 26500, 'Последняя ревизия CUH-7208B, тихая. В комплекте 3 диска с хитами и зарядная станция.'],
    ['Xbox Series X 1 ТБ + геймпад', 45900, 'Состояние отличное, пломбы на месте. Коробка, родной HDMI 2.1. Без банов.'],
    ['Steam Deck 512 ГБ LCD + кейс', 39500, 'Антибликовое стекло, чехол, оригинальная зарядка. Батарея в отличном состоянии.'],
    ['Nintendo Switch OLED 64 ГБ White', 24900, 'Стекло на экране с первого дня, стики не дрифтят. Док-станция и Joy-Con Grip в комплекте.'],
    ['Xbox One S 1 ТБ + 2 джойстика', 16500, 'Полностью исправна, отлично подойдёт для FIFA и семейных игр. Любая проверка.'],
    ['PlayStation 3 Slim 320 ГБ', 11900, 'Живая консоль в хорошем состоянии, геймпад, кабель питания и HDMI.'],
    ['Nintendo Wii U Deluxe 32 ГБ', 14500, 'Редкий полный комплект с GamePad и блоками питания. Экран без царапин.'],
  ],
  'Легковые авто': [
    ['Toyota Camry 2.5 AT, 2019, 82 000 км', 2690000, 'Один собственник, зелёная автотека, без ДТП. Обслуживание у дилера, два комплекта колёс.'],
    ['Lada Vesta 1.6 MT, 2023, 24 000 км', 1390000, 'Состояние нового авто, кондиционер, обогрев сидений и лобового. Заводской окрас.'],
    ['BMW 3 серии G20 2.0 AT, 2020, 68 000 км', 3450000, 'М-пакет, LED оптика, цифровая приборка, камера 360. Полностью обслужен.'],
    ['Mercedes-Benz E-класс 2.0 AT, 2019, 95 000 км', 3290000, 'Комфортный бизнес-седан, салон кожа, без вложений. Своевременное ТО каждые 8 тыс. км.'],
    ['Volkswagen Tiguan 2.0 TSI DSG 4Motion, 2021', 2890000, 'Полный привод, панорама, адаптивный круиз. Оригинал ПТС, зимняя резина в комплекте.'],
    ['Mazda CX-5 2.5 AT AWD, 2022, 41 000 км', 3150000, 'Бережная эксплуатация, бронеплёнка спереди, бесключевой доступ, проекция на стекло.'],
    ['Kia Rio 1.6 AT, 2021, 56 000 км', 1490000, 'Не такси, один владелец. Чистый ухоженный салон, сигнализация с автозапуском.'],
    ['Skoda Octavia 1.4 TSI AT, 2022, 49 000 км', 2190000, 'Экономичный и вместительный лифтбек, подогревы всех сидений, CarPlay/Android Auto.'],
  ],
  'Грузовики': [
    ['КАМАЗ-65115 самосвал, 2018', 3650000, 'Полностью на ходу, двигатель обслужен, резина остаток 75%. Готов к работе сразу.'],
    ['Volvo FH 460 седельный тягач, 2019', 6450000, 'Евро-5, ретардер, два бака, стояночный кондиционер. История обслуживания прозрачная.'],
    ['Mercedes-Benz Actros 2545 с КМУ', 7200000, 'Бортовой с краном-манипулятором, стрела сухая без течей. Документы в полном порядке.'],
    ['Scania R450 тягач 4x2, 2020', 6900000, 'Пробег трассовый, кабина высокая, холодильник и автономка. Без юридических ограничений.'],
    ['Isuzu Elf 3.5 т фургон, 2021', 2850000, 'Промтоварный фургон, категория C, надёжный дизель, маленький расход.'],
    ['ГАЗель Next борт/тент 4.2 м, 2022', 1790000, 'Не перегружалась, рама целая, ГБО вписано. Кабина чистая, без вложений.'],
    ['DAF XF 105.460 тягач, 2016', 3850000, 'После ТО, заменены масла и фильтры, КПП автомат, хорошая резина вкруг.'],
    ['Iveco Stralis 460, 2017', 3490000, 'Рабочая лошадка под межгород, тахограф, рация, спальник. Осмотр по договорённости.'],
  ],
  'Спецтехника': [
    ['Экскаватор-погрузчик Caterpillar 420E', 4950000, 'Наработка 6 200 м/ч, гидравлика сухая, ковш и телескоп без люфтов. Стоит на учёте.'],
    ['Гусеничный экскаватор 20 т, 2019', 6800000, 'Полностью исправен, быстрый съём, доп. гидролиния под гидромолот.'],
    ['Бульдозер Cat D9T после капремонта', 8500000, 'Ходовая 80%, рыхлитель, обслужен, готов к тяжёлым земляным работам.'],
    ['Мини-погрузчик Bobcat S650, 2020', 3150000, 'Компактный и манёвренный, в комплекте ковш и паллетные вилы. Отличное состояние.'],
    ['Автокран Liebherr 25 т стрела 28 м', 7400000, 'Все системы безопасности исправны, свежий ЧТО/ПТО, работал аккуратно.'],
    ['Автобетоносмеситель 9 м³, 2018', 3950000, 'Бочка не течёт, лопасти целые, шасси обслужено. Можно сразу на объект.'],
    ['Грунтовый каток вибрационный 12 т', 2890000, 'Хорошее рабочее состояние, вибрация работает штатно, двигатель без дыма.'],
    ['Автовышка коленчатая 18 м', 2650000, 'Люлька с электроизоляцией, управление с пульта в корзине и снизу.'],
  ],
  'Мототехника': [
    ['Yamaha MT-07 689 см³, 2022', 785000, 'Идеальный городской нейкед, ABS, пробег 6 400 км. Дуги, ветровик, цепь смазана.'],
    ['Honda CBR600RR, 2018', 690000, 'Пластик целый, двигатель работает ровно, резина свежая Michelin. Без падений.'],
    ['Kawasaki Z800 ABS, 2016', 540000, 'Харизматичный стритфайтер, прямоток с DB-киллером, обслужена вилка и тормоза.'],
    ['Ducati Monster S4R, 2015', 620000, 'Обслужен к сезону, ремни менялись недавно, оригинальный выхлоп Termignoni.'],
    ['Harley-Davidson Sportster 1200, 2017', 960000, 'Гаражное хранение, чистый звук, кофры и спинка пассажира в комплекте.'],
    ['Скутер Vespa Primavera 125', 295000, 'Стильный городской скутер, экономичный, легко парковать. Два ключа.'],
    ['Городской макси-скутер 300 см³', 235000, 'Большой багажник под два шлема, высокий ветровик, инжектор, расход 3.2 л.'],
    ['Спортбайк 400 см³ для начинающих', 265000, 'Лёгкий и послушный, отличный первый мотоцикл. Документы чистые, готов к переоформлению.'],
  ],
  'Услуги': [
    ['Детейлинг и полировка автомобиля', 8500, 'Восстановительная полировка кузова, керамика, химчистка салона с паром. Работаем по записи.'],
    ['Шиномонтаж и балансировка R13–R22', 1800, 'Сезонная переобувка без очередей, правка дисков, хранение шин.'],
    ['Ремонт авто и компьютерная диагностика', 2000, 'Диагностика двигателя, ходовая, замена масла и колодок, электрика. Гарантия на работы.'],
    ['Сварочные работы любой сложности', 3000, 'Аргон, полуавтомат, металлоконструкции, ворота, заборы, выезд по городу.'],
    ['Сборка и ремонт мебели, мастер на час', 1200, 'Шкафы-купе, кухни, навеска полок, замена фурнитуры. Свой профессиональный инструмент.'],
    ['Косметический ремонт квартир и покраска', 1500, 'Покраска стен и потолков, обои, ламинат, плинтуса. Аккуратно, без предоплаты.'],
    ['Услуги сантехника — выезд за 40 минут', 1000, 'Устранение течей, установка смесителей, унитазов, бойлеров и стиральных машин.'],
    ['Установка и обслуживание кондиционеров', 9500, 'Монтаж сплит-систем с пылесосом, заправка фреоном, чистка и дезинфекция.'],
  ],
  'Женская одежда': [
    ['Вечернее чёрное платье миди, размер S', 3800, 'Плотная струящаяся ткань, красиво сидит по фигуре. Надевала один раз на мероприятие.'],
    ['Тёплая парка зимняя с капюшоном, M', 7900, 'До -25 °C, непродуваемая ткань, съёмный мех. Чистая, после химчистки.'],
    ['Классический костюм брючный, размер 44', 5200, 'Красивый насыщенный оттенок, аккуратный крой, подойдёт в офис и на выход.'],
    ['Летнее лёгкое платье, размер XS/S', 2200, 'Хлопок, не просвечивает, очень комфортное в жару. Состояние идеальное.'],
    ['Платье с корсетом и юбкой, размер S', 4500, 'Эффектный фасон на праздник или фотосессию. Молния работает плавно, без дефектов.'],
    ['Укороченный сарафан в клетку, размер M', 1900, 'Мягкий приятный материал, хорошо сочетается с водолазкой и кедами.'],
    ['Серое базовое платье-футляр, размер 46', 2600, 'Универсальное, не мнётся, отлично держит форму после стирки.'],
    ['Стильный женский тренч оверсайз, размер M', 5900, 'Базовый бежевый цвет, пояс и подкладка, идеально на весну и осень.'],
  ],
  'Мужская одежда': [
    ['Рубашка в сине-чёрную клетку, размер L', 1900, '100% хлопок, мягкая фланель. Без катышков и следов носки, замеры пришлю.'],
    ['Чёрная футболка с принтом, размер M', 1100, 'Плотный трикотаж, принт не трескается. Надевалась пару раз.'],
    ['Рубашка мужская с коротким рукавом, XL', 1500, 'Лёгкая дышащая ткань на лето, ровные швы, все пуговицы на месте.'],
    ['Клетчатая повседневная рубашка, размер M', 1700, 'Стильно смотрится под джинсы и чиносы. Состояние новой вещи.'],
    ['Базовая фланелевая рубашка, размер L', 2100, 'Тёплая, удобная посадка Regular Fit. Отправлю Авито-доставкой.'],
    ['Зимняя парка мужская тёплая, размер XL', 8900, 'Мембрана, защита от ветра и снега, много карманов. Носилась один сезон.'],
    ['Мужской классический плащ-тренч, размер 50', 6400, 'Лаконичный крой, влагозащитная пропитка, состояние отличное.'],
    ['Утеплённая клетчатая рубашка-куртка, L', 3400, 'Плотный верх, можно носить вместо ветровки осенью и весной.'],
  ],
  'Мужская обувь': [
    ['Кроссовки Nike Air Jordan 1 Red/Black, 43', 11900, 'Культовая расцветка, натуральная кожа. Коробка сохранена, подошва почти без износа.'],
    ['Кроссовки Nike Air Force 1 белые, 42', 7900, 'Классика, аккуратные, чистые, стельки свежие. Удобны на каждый день.'],
    ['Кроссовки Adidas Superstar, 44', 6500, 'Знаменитый нос-ракушка, крепкая подошва, отличное состояние.'],
    ['Кроссовки Puma Future Rider, 42.5', 5800, 'Лёгкие ретро-раннеры, очень мягкая амортизация, яркое сочетание цветов.'],
    ['Высокие кеды Converse Chuck Taylor чёрные, 43', 4200, 'Текстиль целый, шнурки новые, носил очень аккуратно.'],
    ['Спортивные кроссовки Off-White/Red, 44', 4900, 'Дышащий верх, удобная фиксация стопы, подойдут для зала и прогулок.'],
    ['Бутсы Nike для спорта, размер 42', 5200, 'Цепкая подошва, лёгкие, использовались несколько тренировок.'],
    ['Кроссовки повседневные белые с красным, 41', 4400, 'Универсальная модель на весну-лето, чистые, без посторонних запахов.'],
  ],
  'Женская обувь': [
    ['Туфли-лодочки Calvin Klein, размер 38', 6900, 'Устойчивый каблук, натуральная кожа, надеты один раз в помещении.'],
    ['Красные женские туфли на каблуке, 37', 3500, 'Яркий акцент к вечернему образу, удобная колодка, набойки целые.'],
    ['Золотистые туфли праздничные, размер 39', 4100, 'Эффектно смотрятся на свету, мягкая стелька, состояние отличное.'],
    ['Домашние тапочки/слиперы, размер 38', 1600, 'Уютные и лёгкие, тёмно-коричневая отделка, абсолютно новые.'],
    ['Женские туфли классические бежевые, 37.5', 3900, 'Подойдут и в офис, и на праздник, аккуратное хранение в коробке.'],
    ['Женские кеды белые базовые, размер 38', 3200, 'Легко комбинируются с платьями и джинсами, чистая подошва.'],
    ['Женские кроссовки лёгкие беговые, 39', 4200, 'Амортизирующая подошва, дышащая сетка, отличное состояние.'],
    ['Женские босоножки на танкетке, размер 37', 2700, 'Очень удобные для долгих прогулок летом, ремешки не натирают.'],
  ],
};

// 6 extra pending listings so ModerationView has test items right away
const PENDING_LISTINGS = [
  ['Телефоны', 'iPhone 14 Pro Max 256 ГБ Deep Purple', 82000, 'АКБ 93%, экран без царапин, полный комплект с коробкой.'],
  ['Ноутбуки', 'MacBook Air 15 M3 16/512 ГБ', 124000, 'Почти новый, пара циклов зарядки, гарантия магазина.'],
  ['Легковые авто', 'Hyundai Solaris 1.6 AT, 2020, 62 000 км', 1320000, 'Зелёная автотека, один владелец, зимняя резина.'],
  ['Игровые приставки', 'Steam Deck OLED 512 ГБ', 53000, 'Яркий OLED экран, родной чехол и зарядка, состояние идеальное.'],
  ['Услуги', 'Грузоперевозки на ГАЗели с грузчиками', 1400, 'Квартирные и офисные переезды, аккуратная погрузка, без выходных.'],
  ['Мужская обувь', 'Кроссовки Adidas Campus 43 размер', 7200, 'Замша в отличном состоянии, коробка в наличии.'],
];

const WIKI_ARTICLES_BY_CATEGORY = {
  'Бытовая техника': [
    'Washing_machine', 'Refrigerator', 'Espresso_machine', 'Microwave_oven',
    'Dishwasher', 'Robotic_vacuum_cleaner', 'Induction_cooking', 'Clothes_dryer',
  ],
  'Ноутбуки': [
    'MacBook_Pro', 'MacBook_Air', 'ThinkPad',
  ],
  'Настольные компьютеры': [
    'Gaming_computer', 'IMac', 'Mac_Studio', 'Computer_case',
    'Mini_PC', 'Workstation', 'Raspberry_Pi', 'Desktop_computer',
  ],
  'Телевизоры': [
    'OLED', 'Smart_TV', 'Television',
  ],
  'Игровые приставки': [
    'PlayStation_5', 'PlayStation_4', 'Xbox_One', 'Steam_Deck',
    'Wii_U', 'PlayStation_2', 'GameCube', 'PlayStation_3',
  ],
  'Легковые авто': [
    'Toyota_Camry', 'Lada_Vesta', 'BMW_3_Series_(G20)', 'Mercedes-Benz_E-Class_(W213)',
    'Volkswagen_Tiguan', 'Mazda_CX-5', 'Kia_Rio', 'Skoda_Octavia',
  ],
  'Грузовики': [
    'Kamaz', 'Volvo_FH', 'Mercedes-Benz_Actros', 'Scania_PRT-range',
    'Isuzu_Elf', 'GAZelle', 'DAF_XF', 'Iveco_Stralis',
  ],
  'Спецтехника': [
    'Backhoe_loader', 'Excavator', 'Bulldozer', 'Skid-steer_loader',
    'Mobile_crane', 'Concrete_mixer', 'Road_roller', 'Aerial_work_platform',
  ],
  'Мототехника': [
    'Yamaha_MT-07', 'Honda_CBR600RR', 'Ducati_Monster', 'Harley-Davidson_Sportster', 'Vespa',
  ],
  'Услуги': [
    'Car_detailing', 'Tire_changer', 'Auto_mechanic', 'Welding',
    'Carpentry', 'House_painter_and_decorator', 'Plumbing', 'Air_conditioning',
  ],
  'Женская одежда': ['Parka', 'Trench_coat'],
  'Мужская одежда': ['Parka', 'Trench_coat'],
  'Мужская обувь': ['Air_Force_(shoe)', 'Adidas_Superstar', 'Chuck_Taylor_All-Stars'],
};

const WIKI_FILES_EXTRA = [
  'File:Xbox_series_X_(50648118708).jpg',
];

async function fetchJson(url) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 15000);
  try {
    const res = await fetch(url, {
      headers: { 'User-Agent': USER_AGENT },
      signal: controller.signal,
    });
    if (!res.ok) throw new Error(`HTTP ${res.status} for ${url}`);
    return await res.json();
  } finally {
    clearTimeout(timer);
  }
}

async function downloadImage(url) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 20000);
  try {
    const res = await fetch(url, {
      headers: { 'User-Agent': USER_AGENT },
      signal: controller.signal,
    });
    if (!res.ok) return null;
    const rawMime = (res.headers.get('content-type') || '').split(';')[0].trim().toLowerCase();
    const ext = rawMime === 'image/jpeg' ? 'jpg'
      : rawMime === 'image/png' ? 'png'
      : rawMime === 'image/webp' ? 'webp'
      : null;
    if (!ext) return null;
    const buf = Buffer.from(await res.arrayBuffer());
    if (buf.byteLength < 2500) return null;
    const filename = `${randomUUID()}.${ext}`;
    await writeFile(join(uploadsDir, filename), buf);
    return `/uploads/listings/${filename}`;
  } catch {
    return null;
  } finally {
    clearTimeout(timer);
  }
}

async function buildPhotoPools() {
  console.log('Fetching DummyJSON product catalog...');
  const dj = await fetchJson('https://dummyjson.com/products?limit=200&select=title,category,images');
  const djByCat = {};
  for (const p of dj.products) {
    if (!djByCat[p.category]) djByCat[p.category] = [];
    if (Array.isArray(p.images) && p.images.length) {
      djByCat[p.category].push(p.images.slice(0, 3));
    }
  }

  console.log('Fetching Wikipedia article hero images...');
  const allTitles = [...new Set([
    ...Object.values(WIKI_ARTICLES_BY_CATEGORY).flat(),
    ...WIKI_FILES_EXTRA,
  ])];
  const titleToUrl = new Map();
  for (let i = 0; i < allTitles.length; i += 20) {
    const chunk = allTitles.slice(i, i + 20);
    const api = `https://en.wikipedia.org/w/api.php?action=query&redirects=1&titles=${encodeURIComponent(chunk.join('|'))}&prop=pageimages&piprop=thumbnail|name&pithumbsize=800&format=json`;
    const data = await fetchJson(api);
    const redirects = new Map((data.query?.redirects || []).map((r) => [r.from.replaceAll(' ', '_'), r.to]));
    const pagesByTitle = new Map(Object.values(data.query?.pages || {}).map((p) => [p.title, p]));
    for (const rawTitle of chunk) {
      const normalized = rawTitle.replaceAll('_', ' ');
      const resolved = redirects.get(rawTitle) || normalized;
      const page = pagesByTitle.get(resolved) || pagesByTitle.get(normalized);
      const src = page?.thumbnail?.source;
      const name = (page?.pageimage || '').toLowerCase();
      if (src && !name.endsWith('.svg') && !name.endsWith('.tiff') && !name.endsWith('.tif') && !name.endsWith('.gif')) {
        titleToUrl.set(rawTitle, src);
      }
    }
  }

  // Build File: URL separately for Xbox Series X
  const fileApi = `https://commons.wikimedia.org/w/api.php?action=query&titles=${encodeURIComponent('File:Xbox_series_X_(50648118708).jpg')}&prop=imageinfo&iiprop=url&iiurlwidth=800&format=json`;
  try {
    const fd = await fetchJson(fileApi);
    const page = Object.values(fd.query?.pages || {})[0];
    const url = page?.imageinfo?.[0]?.thumburl || page?.imageinfo?.[0]?.url;
    if (url) titleToUrl.set('File:Xbox_series_X_(50648118708).jpg', url);
  } catch { /* fallback below */ }

  await mkdir(uploadsDir, { recursive: true });
  const localUrlCache = new Map();
  async function saveOnce(remoteUrl) {
    if (!remoteUrl) return null;
    if (localUrlCache.has(remoteUrl)) return localUrlCache.get(remoteUrl);
    const saved = await downloadImage(remoteUrl);
    localUrlCache.set(remoteUrl, saved);
    return saved;
  }

  // Download Wiki pools (1 photo per article)
  const wikiLocal = {};
  for (const [catName, titles] of Object.entries(WIKI_ARTICLES_BY_CATEGORY)) {
    wikiLocal[catName] = [];
    for (const t of titles) {
      const remote = titleToUrl.get(t);
      const local = await saveOnce(remote);
      if (local) wikiLocal[catName].push(local);
    }
  }
  const xboxSeriesX = await saveOnce(titleToUrl.get('File:Xbox_series_X_(50648118708).jpg'));
  if (xboxSeriesX && wikiLocal['Игровые приставки']) {
    wikiLocal['Игровые приставки'].splice(2, 1, xboxSeriesX);
  }

  // Download DummyJSON image groups (up to 3 angles per product)
  const djLocal = {};
  const neededDj = ['smartphones', 'laptops', 'motorcycle', 'womens-dresses', 'tops', 'mens-shirts', 'mens-shoes', 'womens-shoes'];
  for (const key of neededDj) {
    djLocal[key] = [];
    for (const imgs of (djByCat[key] || [])) {
      const savedGroup = [];
      for (const u of imgs) {
        const s = await saveOnce(u);
        if (s) savedGroup.push(s);
      }
      if (savedGroup.length) djLocal[key].push(savedGroup);
    }
  }

  return { wikiLocal, djLocal };
}

function getPhotosForListing(categoryName, idx, pools) {
  const { wikiLocal, djLocal } = pools;
  const wiki = wikiLocal[categoryName] || [];

  switch (categoryName) {
    case 'Телефоны':
      return pick(djLocal.smartphones, idx) || [];
    case 'Ноутбуки': {
      const combined = [
        ...(wiki.map((u) => [u])),
        ...(djLocal.laptops || []),
      ];
      return pick(combined, idx) || [];
    }
    case 'Мототехника': {
      const combined = [
        ...(wiki.map((u) => [u])),
        ...(djLocal.motorcycle || []),
      ];
      return pick(combined, idx) || [];
    }
    case 'Женская одежда': {
      const all = [...(djLocal['womens-dresses'] || []), ...(djLocal.tops || [])];
      return idx === 1 || idx === 7 ? [pick(wiki, idx) || pick(all, idx)[0]] : pick(all, idx);
    }
    case 'Мужская одежда': {
      if (idx >= 5 && wiki.length) return [pick(wiki, idx - 5)];
      return pick(djLocal['mens-shirts'], idx) || [];
    }
    case 'Мужская обувь': {
      const combined = [
        djLocal['mens-shoes']?.[0],
        wiki[0] ? [wiki[0]] : null,
        wiki[1] ? [wiki[1]] : null,
        djLocal['mens-shoes']?.[2],
        wiki[2] ? [wiki[2]] : null,
        djLocal['mens-shoes']?.[3],
        djLocal['mens-shoes']?.[1],
        djLocal['mens-shoes']?.[4],
      ].filter(Boolean);
      return pick(combined, idx) || [];
    }
    case 'Женская обувь':
      return pick(djLocal['womens-shoes'], idx) || [];
    default: {
      if (!wiki.length) return [];
      return [pick(wiki, idx)];
    }
  }
}

async function resetDemoData(client) {
  const demoUsers = await client.query('SELECT id FROM users WHERE email LIKE $1', [`%${DEMO_EMAIL_DOMAIN}`]);
  const ids = demoUsers.rows.map((r) => r.id);
  if (!ids.length) {
    console.log('No demo sellers found to reset.');
    return;
  }
  const photos = await client.query(
    'SELECT lp.url FROM listing_photos lp JOIN listings l ON l.id = lp.listing_id WHERE l.author_id = ANY($1::int[])',
    [ids],
  );
  const removedFiles = new Set();
  for (const row of photos.rows) {
    const file = basename(row.url);
    if (!removedFiles.has(file)) {
      removedFiles.add(file);
      await rm(join(uploadsDir, file), { force: true });
    }
  }
  await client.query('DELETE FROM listing_photos WHERE listing_id IN (SELECT id FROM listings WHERE author_id = ANY($1::int[]))', [ids]);
  await client.query('DELETE FROM favorites WHERE listing_id IN (SELECT id FROM listings WHERE author_id = ANY($1::int[]))', [ids]);
  const delListings = await client.query('DELETE FROM listings WHERE author_id = ANY($1::int[])', [ids]);
  const delUsers = await client.query('DELETE FROM users WHERE id = ANY($1::int[])', [ids]);
  console.log(`Reset complete: deleted ${delListings.rowCount} listings, ${removedFiles.size} photo files, ${delUsers.rowCount} demo users.`);
}

async function main() {
  const env = await loadEnv();
  const client = new pg.Client({
    host: env.DB_HOST,
    port: Number(env.DB_PORT),
    user: env.DB_USER,
    password: env.DB_PASSWORD,
    database: env.DB_NAME,
  });
  await client.connect();

  try {
    if (isReset) {
      await resetDemoData(client);
      return;
    }

    const existingDemo = await client.query(
      'SELECT count(*)::int AS cnt FROM listings l JOIN users u ON u.id = l.author_id WHERE u.email LIKE $1',
      [`%${DEMO_EMAIL_DOMAIN}`],
    );
    if (existingDemo.rows[0].cnt > 0) {
      console.log(`Demo listings already exist (${existingDemo.rows[0].cnt}). Run with --reset to recreate.`);
      return;
    }

    const catRes = await client.query('SELECT id, name FROM categories');
    const catByName = new Map(catRes.rows.map((r) => [r.name, r.id]));

    for (const name of Object.keys(LISTINGS_BY_CATEGORY)) {
      if (!catByName.has(name)) {
        throw new Error(`Category not found in DB: ${name}`);
      }
    }

    // Create / fetch demo sellers
    const sellerIds = [];
    const passwordHash = await bcrypt.hash(randomUUID(), 10);
    for (const seller of DEMO_SELLERS) {
      const found = await client.query('SELECT id FROM users WHERE email = $1', [seller.email]);
      if (found.rows.length) {
        sellerIds.push(found.rows[0].id);
      } else {
        const ins = await client.query(
          'INSERT INTO users (name, email, password_hash, role) VALUES ($1, $2, $3, $4) RETURNING id',
          [seller.name, seller.email, passwordHash, 'user'],
        );
        sellerIds.push(ins.rows[0].id);
      }
    }

    const pools = await buildPhotoPools();
    console.log('Photo pools ready:', {
      wiki: Object.fromEntries(Object.entries(pools.wikiLocal).map(([k, v]) => [k, v.length])),
      dj: Object.fromEntries(Object.entries(pools.djLocal).map(([k, v]) => [k, v.length])),
    });

    await client.query('BEGIN');
    let inserted = 0;
    let totalPhotos = 0;
    let globalIdx = 0;

    for (const [catName, items] of Object.entries(LISTINGS_BY_CATEGORY)) {
      const categoryId = catByName.get(catName);
      for (let i = 0; i < items.length; i++) {
        const [title, price, baseDesc] = items[i];
        const city = pick(CITIES, globalIdx);
        const delivery = globalIdx % 2 === 0
          ? 'Возможна доставка по городу и отправка в регионы.'
          : 'Самовывоз, проверка перед покупкой.';
        const bargain = globalIdx % 3 === 0 ? 'Разумный торг при осмотре.' : 'Без торга, цена окончательная.';
        const description = `${baseDesc}\n\nГород: ${city}.\n${delivery} ${bargain}`;
        const authorId = pick(sellerIds, globalIdx);
        const phone = randomPhone();
        const createdAt = randomDateWithinDays(45, globalIdx);

        const ins = await client.query(
          `INSERT INTO listings (author_id, category_id, title, description, price, contact_phone, status, created_at)
           VALUES ($1, $2, $3, $4, $5, $6, 'active', $7) RETURNING id`,
          [authorId, categoryId, title, description, price.toFixed(2), phone, createdAt.toISOString()],
        );
        const listingId = ins.rows[0].id;

        const photos = getPhotosForListing(catName, i, pools);
        for (let pos = 0; pos < photos.length; pos++) {
          await client.query(
            'INSERT INTO listing_photos (listing_id, url, position) VALUES ($1, $2, $3)',
            [listingId, photos[pos], pos],
          );
          totalPhotos++;
        }

        inserted++;
        globalIdx++;
      }
    }

    for (let i = 0; i < PENDING_LISTINGS.length; i++) {
      const [catName, title, price, baseDesc] = PENDING_LISTINGS[i];
      const categoryId = catByName.get(catName);
      const city = pick(CITIES, globalIdx);
      const description = `${baseDesc}\n\nГород: ${city}.`;
      const authorId = pick(sellerIds, globalIdx);
      const phone = randomPhone();
      const createdAt = randomDateWithinDays(3, i);

      const ins = await client.query(
        `INSERT INTO listings (author_id, category_id, title, description, price, contact_phone, status, created_at)
         VALUES ($1, $2, $3, $4, $5, $6, 'pending', $7) RETURNING id`,
        [authorId, categoryId, title, description, price.toFixed(2), phone, createdAt.toISOString()],
      );
      const photos = getPhotosForListing(catName, i, pools);
      for (let pos = 0; pos < photos.length; pos++) {
        await client.query(
          'INSERT INTO listing_photos (listing_id, url, position) VALUES ($1, $2, $3)',
          [ins.rows[0].id, photos[pos], pos],
        );
        totalPhotos++;
      }
      inserted++;
      globalIdx++;
    }

    await client.query('COMMIT');

    // Quick verification on disk
    const checkPhotos = await client.query(
      'SELECT DISTINCT url FROM listing_photos lp JOIN listings l ON l.id = lp.listing_id WHERE l.author_id = ANY($1::int[])',
      [sellerIds],
    );
    let missingFiles = 0;
    for (const r of checkPhotos.rows) {
      try {
        await access(join(uploadsDir, basename(r.url)));
      } catch {
        missingFiles++;
      }
    }

    const summary = await client.query('SELECT status, count(*)::int AS cnt FROM listings GROUP BY status ORDER BY status');
    console.log(`\nDONE: inserted ${inserted} listings, ${totalPhotos} photo rows (${checkPhotos.rows.length} unique files, missing=${missingFiles}).`);
    console.log('Listings by status:', summary.rows);
  } catch (err) {
    await client.query('ROLLBACK').catch(() => {});
    throw err;
  } finally {
    await client.end();
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
