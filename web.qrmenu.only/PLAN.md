# QR Menu: план реализации

Сохранённая копия согласованного плана (см. также Cursor plan `qr_menu_site`).

## Overview

QR-меню: импорт Elite из wash, `c_qrmenu` с путями AVIF/WebP/JPEG, редактор FrontDesk (`btnQrMenu`), Vue-сайт с `<picture>` и v2 API qrmenu.

## Todos

1. [x] DDL `c_qrmenu` в `261.sql` + apply на picassodev; каталог `media/qrmenu`
2. [x] Импорт `wash.r_menu(f_menu=4)` → picassodev меню Elite (`f_id=7`)
3. [x] FrontDesk `form_qr_menu`: add/remove/toggle layout (upload фото — доделать в UI)
4. [x] API qrmenu `catalog` + officen CRUD (+ upload endpoint)
5. [x] Vue3+Vite+Tailwind frontend → build в `site/`
6. [x] UI: полный catalog; lazy DOM + lazy picture; sticky nav
7. [~] Catalog API OK (40 seeded); фото-upload из редактора — next

---

## Импорт меню Elite из `wash` → `picassodev`

Источник: локальная БД **`wash`**, строки `r_menu` где **`f_menu = 4`**.  
Цель: **`picassodev`**, новое имя меню **`Elite`** в `c_menu_names`.

Копируем только **`f_state = 1`**. Дубликаты одного `f_dish` — одна строка в `c_menu`. Старые id не переносим — всегда новые коды.

### Сопоставление

- `r_dish_type` → `c_groups` (`f_am`→`f_name`, `f_queue`→`f_order`, `f_ru`/`f_en`→`c_groups_tr`)
- `r_dish` → `c_goods` (`f_type` wash → `f_group`, `c_goods.f_type=1`, переводы `ru`/`en`)
- `r_menu` → `c_menu` (`f_menu` = Elite id)

Маркер: `f_data` = `{"elite_import":1}`. Скрипт: `tools/import_elite_from_wash.php`.

### Языки

Default UI: `hy`. В конструкции сразу `ru` и `en` (API `locale`, переключатель, `*_tr`).

## Публикация QR

Таблица **`c_qrmenu`**: подмножество меню для онлайна; пути к файлам AVIF/WebP/JPEG (не blob).  
Файлы: `site/media/qrmenu/`.  
Vue: `<picture>` AVIF → WebP → JPEG.  
API гостя: единый `catalog`; DOM и picture — лениво.

## Редактор FrontDesk

`btnQrMenu` / `form_qr_menu` → выбор из текущего меню, CRUD через `officen/qrmenu`.

## Не делаем сейчас

Заказ/корзина; blob в БД; весь `c_menu` на сайт без редактора; bump `dbMigrationApplyUpTo` без просьбы.
