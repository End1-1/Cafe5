# Меню и заказ с буклета на столе

Гость сканирует QR на буклете **своего стола**. Сайт показывает меню и тем же ключом отправляет заказ на этот стол. Ключ не секрет кассы и не ключ трекинга QRNeto.

Базовый адрес: `https://<хост>/engine/v2`.

## Модель: один буклет = один стол

Ключ буклета привязан к `h_tables.f_id`. Стол в теле `order/create` передавать нельзя — сервер берёт его из ключа.

```text
QR на столе N  →  guest key (f_table_id=N)  →  menu/get + order/create  →  o_header.f_table = N
```

Пока заказ стола открыт, это одно сидение. Первый `order/create` открывает его. Следующие вызовы с того же QR дописывают блюда в тот же заказ и печатают на кухню только новое. Второй заказ на стол не создаётся.

Для сайта каждый такой заход — отдельный раунд: свой `seq` (1, 2, 3) и свой `f_public_token`. Номер заказа (`f_prefix`, например `A00012`) общий на всё сидение.

В QR кладётся сам ключ или ссылка: `https://<сайт-меню>/?key=<token>`. В QR не кладётся адрес API и не нужен отдельный `table=` в URL.

## Ключи (staff)

Нужна сессия сотрудника, Bearer как у кассы. Заголовок версии приложения для staff-методов — как обычно у FrontDesk.

### Список залов и столов

```http
POST /ararix/menu/tables
Authorization: Bearer <сессия сотрудника>
Content-Type: application/json

{}
```

Ответ: `halls[]` с вложенными `tables[]` (`f_id`, `f_name`, `f_has_key`, `f_token` если ключ уже выпущен).

### Выпуск / перепечатка ключа стола

```http
POST /ararix/menu/issue-key
Authorization: Bearer <сессия сотрудника>
Content-Type: application/json

{ "table_id": 5 }
```

```json
{
  "status": 1,
  "partner": "guest",
  "token": "................",
  "rotated": false,
  "table": { "f_id": 5, "f_name": "5" },
  "hall": { "f_id": 1, "f_name": "Зал" }
}
```

`rotate: true` заменяет ключ — старые QR этого стола перестают работать. Без `rotate` повторный вызов возвращает тот же токен.

Код `qrneto` в настройках API keys — только трекинг заказов, к буклету не относится.

## Меню

Сайт читает ключ из QR:

- заголовок `Authorization: Bearer <token>`
- поле JSON `key`
- query `?key=<token>`

```http
POST /ararix/menu/get
Authorization: Bearer <token>
Content-Type: application/json

{ "locale": "ru" }
```

`locale`: `hy`, `ru`, `en`.

Успех: `status = 1`, плюс `locale`, `groups`, `parts`, `dishes`, `dish_total`, `limit`, `offset`, **`table`**, **`hall`** (стол этого буклета).

Без `limit` — все блюда и картинки base64 в `f_image` (киоск). Для сайта гостя так не качать.

Порциями без base64:

```http
GET /ararix/menu/get?key=<token>&locale=hy&group=24&limit=10&offset=0&with_image=0
```

При `with_image=0` приходит `f_image_url` (PNG), только если картинка реально отдаётся:

```json
"f_image_url": "/engine/v2/ararix/menu/image?dish=315&key=<token>"
```

Группа: `?group=24`. Нет картинки — пустой `f_image_url`, у `/image` HTTP 404 `NOT_FOUND`.

| Код | Когда |
| --- | --- |
| 401 `UNAUTHORIZED` | ключ не передан |
| 403 `FORBIDDEN` | ключ не тот |
| 403 `INVALID_TABLE` | ключ без стола или стол удалён |

## Как собрать экран

Экран повторяет киоск. Правила разбора `f_data`, пакетов Type/Size, модификаторов и связанных напитков — без изменений относительно киоска (см. ниже).

**Группы** (`groups`) — колонка слева. **Блюда** (`dishes`): `f_group` = `f_id` группы. Id позиции — `f_dish`.

`f_type`: `1` товар, `2` напиток, `5` пакет.

`f_stoplist = -999` — можно в корзину. Иначе — стоп-лист, не класть.

### Разбор `f_data`

`f_data` — строка JSON-объекта (`JSON.parse`). `null` / `""` / `[]` → `{}`.

- `f_cooking_time`, `f_dietary_badge`, `f_bju`, `f_dynamic_attributes` (Type/Size), `f_modificators`, `f_related_drink`, `f_related_other` — как у киоска.

Цена пакета без модификаторов: `f_price пакета + price Type + price Size`. В корзину кладётся `f_goods` выбранной строки комплектации.

## Валидация корзины

Если меню долго открыто, перед подтверждением вызовите validate. Сервер пересчитает цены, стоп-лист, type/size и модификаторы.

```http
POST /ararix/order/validate
Authorization: Bearer <token>
Content-Type: application/json
```

```json
{
  "locale": "hy",
  "dishes": [
    {
      "f_dish": 40,
      "qty": 1,
      "type": "Курица",
      "size": "Большой",
      "modifiers": [501],
      "f_price": 2500
    }
  ]
}
```

`f_price` в строке необязателен: если передан и не совпал с текущим — `ok=false`, `error.code=PRICE_CHANGED`, в `dishes` актуальные суммы.

Успех без смены цены: `ok=true`, `amount_total`, `dishes[]`.

`create` при расхождении цены отвечает HTTP 409 `PRICE_CHANGED` и заказ не создаёт.

## Заказ

```http
POST /ararix/order/create
Authorization: Bearer <token>
Content-Type: application/json
```

```json
{
  "locale": "hy",
  "idempotency_key": "8f3c2a1b-9d4e-4c7a-b012-abcdef012345",
  "dishes": [
    {
      "f_dish": 40,
      "qty": 1,
      "type": "Курица",
      "size": "Большой",
      "modifiers": [501, 502],
      "comment": "без лука"
    },
    {
      "f_dish": 88,
      "qty": 1
    }
  ]
}
```

Обязательно:

- `idempotency_key` — 8…64 символа (UUID клиента). Повтор с тем же ключом и тем же буклетом возвращает **тот же** заказ (`idempotent_replay: true`), второй раз на кухню не уходит.
- `dishes` — только блюда. Цену считает сервер.

Не передавать: `table`, `table_id`, зал, номер заказа, оплату.

Необязательно: `guest` — номер гостя за столом, целое от 1 до 30. См. раздел «Разделение по гостям». Без `guest` заказ остаётся общим, как раньше. `f_guests_count` в шапке заказа к этому номеру не относится: это только количество людей для статистики.

`f_dish` — id карточки меню. Для пакета (`f_type=5`) — id пакета; `type`/`size` — выбранные значения. Связанный напиток — отдельный элемент `dishes`.

Успех `status=1`: строки на кухню (печать service только новых позиций). Оплата этим методом не передаётся.

Если у стола ещё нет открытого заказа, создаётся заказ и раунд `seq = 1` (`appended: false`). Если открытый заказ уже есть, блюда дописываются в него, `seq` увеличивается, `appended: true`. Второй заказ на стол не открывается.

Отдельного `session/open` нет: сидение открывает первый успешный `order/create`. Пока открытого заказа нет, `session/current` возвращает `session: null`.

`POST /ararix/order/add` — тот же метод, то же тело и тот же ответ, что `order/create`. Дозаказ через 15 минут — снова `order/create` или `order/add` с **новым** `idempotency_key`. Второй заказ на стол не открывается.

`order.f_amounttotal` — сумма строк этого раунда. К оплате по столу — `session.amount_total` (с обслуживанием и округлением счёта). `session.amount_paid` и `session.amount_due` только для чтения.

```json
{
  "status": 1,
  "appended": false,
  "order": {
    "f_id": "uuid шапки",
    "f_round_id": "uuid раунда",
    "seq": 1,
    "f_prefix": "A00012",
    "f_state": 1,
    "f_amounttotal": 4500,
    "f_public_token": "................",
    "table": { "f_id": 5, "f_name": "5" },
    "hall": { "f_id": 1, "f_name": "Зал" },
    "dishes": []
  },
  "session": {
    "f_id": "uuid шапки",
    "number": "A00012",
    "state": 1,
    "state_code": "in_progress",
    "table": { "f_id": 5, "f_name": "5" },
    "hall": { "f_id": 1, "f_name": "Зал" },
    "amount_total": 4500,
    "amount_paid": 0,
    "amount_due": 4500,
    "orders_count": 1
  }
}
```

`f_id` в `order` и в `session` — один и тот же открытый заказ стола. Повтор с тем же `idempotency_key` возвращает тот же раунд (`idempotent_replay: true`) и не печатает его на кухню ещё раз. Блок `session` при повторе — живой счёт стола, он может вырасти из-за следующего дозаказа.

В `order` и в каждой строке `dishes` есть `guest`: номер этого захода или `0`, если гостя не указывали. В `session` есть `guests_split` и краткий `guests` (без строк блюд).

## Разделение счёта по местам (by seat)

Один QR стола, один открытый заказ. Место — число `guest` на заказе и на каждой новой строке. Отдельного заказа на место нет.

`guest` — целое от 1 до 30: «я первый», «я второй». Не id человека и не телефон. Сервер не проверяет, что номер свободен: два телефона могут выбрать одно и то же место. Верный номер выбирает гость.

Поле читается так:

| Поле | Где | Смысл |
| --- | --- | --- |
| `guest` | тело `order/create`, `order/add`, `bill/request` | на какое место записать блюда или чей счёт закрыть |
| `order.guest`, `dishes[].guest`, `orders[].items[].guest` | ответы | место этой строки. `0` — строка без места |
| `session.guests_split` | `session/current` и краткий `session` | `true` — стол ведётся по местам, `guest` обязателен |
| `session.guests[]` | там же | счета мест: `no`, `amount_total`, `bill_closed`, в полном `session/current` ещё `items` |
| `session.amount_total` | там же | сумма всего стола, вместе с обслуживанием и скидкой |

`guests[].amount_total` — только блюда этого места. Обслуживание и скидку по местам не делите и не прибавляйте сами. Гостю показывайте `items` его `no` и `guests[].amount_total`. `session.amount_total` показывайте как итог стола, не как счёт одного места.

### После скана QR

Вызовите `session/current` и выберите один экран.

**Заказа нет** (`session: null`) **или заказ открыт, но позиций нет** (`guests_split: false` и в `orders` нет `items`).

Спросите номер места и сохраните его на этом телефоне. Первый успешный `order/create` отправьте с `"guest": N`. В ответе `session.guests_split` станет `true`.

`order/create` без `guest` тоже открывает стол, но тогда `guests_split` останется `false`. Следующие запросы с `guest` сервер не примет.

**Стол уже по местам** (`guests_split: true`).

Покажите `session.guests`: номер, блюда, сумма, `bill_closed`. Гость выбирает своё место или новый номер от 1 до 30. Каждый `order/create` и `order/add` с этого телефона передаёт этот `"guest"`. Без поля — `422 GUEST_REQUIRED`, блюда не пишутся.

Если у выбранного номера `bill_closed: true`, заказ с него не отправляйте. Сервер ответит `409 GUEST_BILL_CLOSED`. Другие номера заказывают как раньше.

**Стол без мест** (`guests_split: false` и в заказе уже есть блюда).

Номер места не спрашивайте. `order/create` без `guest`. Если передать `guest`, ответ `409 GUEST_SPLIT_LOCKED`, заказ не изменится. Кнопка счёта на таком столе — `mode: "one"`.

| `session/current` | Запрос |
| --- | --- |
| `session: null`, гость выбрал номер | `order/create` с `guest` |
| `session: null`, номер не передаёте | `order/create` без `guest`, дальше только общий счёт |
| открытый заказ без позиций | можно начать места: `order/create` с `guest` |
| `guests_split: true` | каждый запрос с `guest` |
| `guests_split: false` и блюда уже есть | без `guest` |
| у номера `bill_closed: true` | `order/create` с этим `guest` не слать |

Заказ гостя 2, дозапись в тот же стол:

```json
{
  "locale": "hy",
  "idempotency_key": "guest-2-2026-11-13-001",
  "guest": 2,
  "dishes": [
    { "f_dish": 88, "qty": 1 }
  ]
}
```

Ответ: один `order.f_id` на весь стол, свой `seq` этого захода, `order.guest: 2`, у каждой строки `dishes[].guest: 2`. `session.guests` без `items` (только `no`, `amount_total`, `bill_closed`). Полные блюда места — в следующем `session/current`.

### Экран «мой счёт»

Берите не весь `session.amount_total`, а один элемент `session.guests`, у которого `no` равен месту, выбранному на этом телефоне.

```json
{
  "guests_split": true,
  "guests": [
    {
      "no": 1,
      "amount_total": 2500,
      "bill_closed": false,
      "items": [
        { "f_dish": 40, "name": "Пицца", "qty": 1, "total": 2500, "guest": 1 }
      ]
    },
    {
      "no": 2,
      "amount_total": 1200,
      "bill_closed": true,
      "items": [
        { "f_dish": 88, "name": "Кофе", "qty": 1, "total": 1200, "guest": 2 }
      ]
    }
  ]
}
```

Экран места стройте из `guests[]`, где `no` равен номеру на этом телефоне. `orders[]` — та же еда по времени захода (`seq`), у строк то же поле `guest`.

`no: 0` — строки без места. Отдельной кнопкой места их не показывайте. В сумму чужого места они не входят.

### Закрыть счёт места

Гость на своём месте нажимает Request Bill. Это не общий счёт стола.

```http
POST /ararix/bill/request
Authorization: Bearer <token>
Content-Type: application/json

{ "locale": "hy", "mode": "by_seat", "guest": 2 }
```

Успех: `mode: "by_seat"`, `guest: 2`, `bill_closed: true`, `seat_supported: true`. В `session.guests` у номера 2 теперь `bill_closed: true`. Повтор: `already_closed: true`.

После этого место 2 больше не заказывает. Места 1 и 3 продолжают. Метод оплату не принимает: `amount_paid` и `amount_due` в ответе только для чтения.

`mode: "one"` (или поле `mode` не передано) — сигнал «принесите общий счёт», **ни одно место не закрывается**. Его используйте только на столе без разделения (`guests_split: false`). На разделённом столе кнопка счёта гостя — всегда `by_seat` и его `guest`.

На общем заказе `by_seat` отвечает `422 SEAT_UNSUPPORTED`. Тогда оставьте одну кнопку Request Bill с `mode: "one"`.

### Пример полного заказа (пицца + добавки + напиток)

Клиентский запрос (подставьте реальные `f_dish` / модификаторы из `menu/get` вашего стенда):

```json
{
  "locale": "hy",
  "idempotency_key": "demo-order-2026-04-01-001",
  "dishes": [
    {
      "f_dish": 40,
      "qty": 1,
      "type": "ԼԱ ՊԻՑՑԱ",
      "size": "Մեծ",
      "modifiers": [501, 502],
      "comment": "լավ տապակած"
    },
    {
      "f_dish": 88,
      "qty": 2
    }
  ]
}
```

Ожидание: в ArariX один открытый заказ на столе буклета; на кухне service-чек этого раунда; `order.table.f_id` совпадает со столом ключа. Повторный `order/create` через 15 минут (новое пиво) увеличивает `seq` и не открывает второй заказ.

## Текущее сидение

Весь открытый заказ стола, не один раунд.

```http
POST /ararix/session/current
Authorization: Bearer <token>
Content-Type: application/json

{ "locale": "hy" }
```

Тот же ключ буклета, что у меню. Стол в теле не передаётся. `GET /ararix/session/current?key=<token>&locale=hy` тоже подходит.

`POST /ararix/session/status` — тот же ответ, что `session/current`.

Стол свободен (заказ закрыт или ещё не открыт):

```json
{
  "status": 1,
  "polling_hint_sec": 4,
  "webhook": false,
  "session": null
}
```

Стол открыт:

```json
{
  "status": 1,
  "polling_hint_sec": 4,
  "webhook": false,
  "session": {
    "f_id": "uuid шапки",
    "number": "A00012",
    "state": 1,
    "state_code": "in_progress",
    "state_name": "In progress",
    "opened_at": "2026-10-29 14:10:00",
    "table": { "f_id": 5, "f_name": "5" },
    "hall": { "f_id": 1, "f_name": "Зал" },
    "amount_total": 7500,
    "amount_subtotal": 7000,
    "amount_service": 500,
    "amount_discount": 0,
    "amount_paid": 0,
    "amount_due": 7500,
    "orders_count": 2,
    "guests_split": true,
    "guests": [
      {
        "no": 1,
        "amount_total": 4500,
        "bill_closed": false,
        "items": [
          { "f_dish": 40, "name": "Пицца", "qty": 1, "total": 2500, "guest": 1 }
        ]
      }
    ],
    "orders": [
      {
        "seq": 1,
        "source": "guest",
        "f_round_id": "uuid",
        "f_public_token": "................",
        "appended": false,
        "created_at": "2026-10-29 14:10:05",
        "amount_total": 4500,
        "kitchen_status": 2,
        "kitchen_status_code": "cooking",
        "kitchen_status_name": "Cooking",
        "items": [
          {
            "f_dish": 40,
            "name": "Пицца",
            "qty": 1,
            "price": 2500,
            "total": 2500,
            "comment": "",
            "guest": 1,
            "kitchen_status": 2,
            "kitchen_status_code": "cooking"
          }
        ]
      },
      {
        "seq": 2,
        "source": "guest",
        "f_round_id": "uuid",
        "f_public_token": "................",
        "appended": true,
        "created_at": "2026-10-29 14:25:40",
        "amount_total": 3000,
        "kitchen_status": 1,
        "kitchen_status_code": "accepted",
        "items": []
      }
    ]
  }
}
```

| Поле | Смысл |
| --- | --- |
| `amount_total` | итог всего стола, с обслуживанием и скидкой |
| `amount_paid` | уже оплачено; этот API оплату не создаёт |
| `amount_due` | остаток, не меньше нуля |
| `precheck` | `true`, если по столу уже запрошен общий счёт |
| `orders_count` | сколько раундов пришло с буклета |
| `orders[].seq` | номер захода гостя: 1, 2, 3 |
| `orders[].amount_total` | сумма строк этого раунда |
| `orders[].kitchen_status` | самый ранний статус среди строк раунда |
| `guests_split` | `true`, если заказ ведётся по номерам гостей |
| `guests[]` | суммы и строки по номерам; пустой массив, если заказ общий |
| `guests[].bill_closed` | этот номер уже закрыл свой счёт и не может дозаказать |
| `guests[].amount_total` | сумма строк номера, без сервиса и скидки заказа |
| `orders[].items[].guest` | номер гостя строки, `0` если номера нет |

`source: "staff"` и `seq: 0` — строки стола, которые пришли не раундом этого API. Отдельного токена у них нет. Они входят в `amount_total`. Если у строки `guest: 0`, в `guests[]` она попадёт отдельным `no: 0` только когда `guests_split: true`.

Коды кухни те же, что у статуса заказа: `0 pending`, `1 accepted`, `2 cooking`, `3 ready`, `4 served`. Опрос: каждые **3–5 секунд**. Webhook нет.

Закрытый и отменённый заказ сюда не попадает: для этого ключа снова `session: null`, пока стол не откроют следующим заказом.

## Статус заказа

```http
POST /ararix/order-status/by-token
Content-Type: application/json

{ "token": "<f_public_token>", "locale": "hy" }
```

Ключ буклета не нужен — доступ по энтропии токена. CORS открыт.

Токен из `order/create` — токен **одного раунда**. В `items` только его строки, `amount_total` — сумма этого раунда. Счёт всего стола в этом ответе: `session_amount_total`, `session_amount_paid`, `session_amount_due`. Номер (`number`) — общий `f_prefix` сидения, заход отличает `seq`.

Заказ, созданный до раундов, по-прежнему отдаётся целиком по `o_header.f_public_token`.

Полный список раундов — `session/current`, не этот метод.

## Запрос счёта

Гость нажимает Request Bill только если в `session/current` есть заказ (`session` не `null` и в `orders` есть позиции). Иначе кнопку не показывать.

Если `guests_split: true`, кнопка гостя закрывает его место: `mode: "by_seat"` и `guest`. `mode: "one"` место не закрывает. Поля и экраны — в разделе «Разделение счёта по местам (by seat)».

```http
POST /ararix/bill/request
Authorization: Bearer <token>
Content-Type: application/json

{ "locale": "hy", "mode": "one" }
```

`mode` можно не передавать. `one` — один счёт на стол, номера гостей не закрываются. `by_seat` — закрыть счёт одного номера: вместе с `mode` передайте `guest`. На общем заказе `by_seat` отвечает `422 SEAT_UNSUPPORTED`.

Ответ `status=1`:

- `payment_status`: `unpaid`, `partial` или `paid`
- `already_requested`: такой запрос счёта уже висит
- `seat_supported`: `true`, если стол разделён по местам
- для `by_seat`: `guest`, `bill_closed: true`, `already_closed` если этот номер уже закрывал счёт
- `table`, `hall`
- `call` — открытый вызов `type: "bill"` на стол
- `session` — тот же объект, что в `session/current`

Метод оплату не принимает. При `by_seat` закрывается только переданный `guest`: дальше `order/create` с этим номером отвечает `409 GUEST_BILL_CLOSED`. Остальные места не закрываются. Пока вызов висит, повтор возвращает тот же `call` и `already_requested: true`.

`amount_paid` и `amount_due` меняются сами, когда оплата отмечена на заказе. Чтобы увидеть остаток, снова вызовите `session/current` или `bill/request`.

Нет открытого заказа или в нём нет позиций: `409 NO_ORDERS`.

## Вызов официанта

Отдельно от заказа. Стол из ключа. Заказ может ещё не быть открыт, кроме типа `bill`.

```http
POST /ararix/table/call-waiter
Authorization: Bearer <token>
Content-Type: application/json

{ "type": "waiter" }
```

`type`: `waiter` (по умолчанию), `bill`, `assistance`.

```json
{
  "status": 1,
  "call": {
    "f_id": "uuid",
    "type": "waiter",
    "state": "open",
    "created_at": "2026-11-03 13:10:00",
    "already_open": false
  },
  "table": { "f_id": 5, "f_name": "5" },
  "hall": { "f_id": 1, "f_name": "Зал" },
  "session_id": null
}
```

`session_id` — открытый заказ стола или `null`. Повтор, пока вызов не закрыт, возвращает тот же `call.f_id` и `already_open: true`.

Суммы этот метод не возвращает. Счёт места или стола берите из `bill/request`. Тип `bill` без позиций — `409 NO_ORDERS`. Вызов `waiter` и `assistance` можно сделать и до первого заказа.

## Что показать гостю

Код ошибки гостю не показывать.

| code | Текст на сайте |
| --- | --- |
| `SESSION_CLOSED` | Заказ временно недоступен. Позовите официанта. |
| `NO_ORDERS` | Сначала сделайте заказ. |
| `SEAT_UNSUPPORTED` | Счёт один на весь стол. |
| `GUEST_REQUIRED` | Выберите свой номер гостя. |
| `GUEST_SPLIT_LOCKED` | Этот стол без мест. Закажите без выбора номера. |
| `GUEST_BILL_CLOSED` | Счёт этого гостя уже закрыт. Новые блюда на этот номер не добавляются. |
| `STOPLIST` | Это блюдо сейчас недоступно. |
| `PRICE_CHANGED` | Цена изменилась. Проверьте корзину. |
| `TABLE_BUSY` | Подождите и нажмите ещё раз. Не очищайте данные сайта: тот же `idempotency_key` не создаст второй заказ. |

`SESSION_CLOSED` значит, что смена кассы закрыта. Это не ошибка сессии гостя и не повод показывать `SESSION_CLOSED` на экране.

| Поле | Значения |
| --- | --- |
| `order.state` / `state_code` | `1` `in_progress`, `2` `closed`, `3` `cancelled`, `5` `preorder` |
| `kitchen_status` / `kitchen_status_code` | `0` `pending`, `1` `accepted`, `2` `cooking`, `3` `ready`, `4` `served` |

По позициям — те же `kitchen_status_*`. Статус раунда — самый ранний среди его строк (`pending`, если хотя бы одна строка ещё не принята).

Опрос: каждые **3–5 секунд** (`polling_hint_sec` в ответе). **Webhook нет.**

Пример ответа:

```json
{
  "status": 1,
  "polling_hint_sec": 4,
  "webhook": false,
  "order": {
    "token": "...",
    "number": "A00012",
    "state": 1,
    "state_code": "in_progress",
    "state_name": "In progress",
    "kitchen_status": 2,
    "kitchen_status_code": "cooking",
    "table_name": "5",
    "hall_name": "Зал",
    "seq": 1,
    "amount_total": 4500,
    "session_amount_total": 7500,
    "session_amount_paid": 0,
    "session_amount_due": 7500,
    "items": []
  }
}
```

## Коды ошибок (JSON)

Всегда:

```json
{ "error": { "code": "STOPLIST", "message": "...", "details": {} } }
```

| code | HTTP | Когда |
| --- | --- | --- |
| `UNAUTHORIZED` | 401 | нет ключа |
| `FORBIDDEN` | 403 | неверный ключ |
| `INVALID_TABLE` | 403/404 | ключ без стола / стол не найден |
| `TABLE_NOT_ALLOWED` | 400 | в create передали table |
| `TABLE_BUSY` | 409 | стол сейчас занят другим запросом с этого QR, повторите тот же `idempotency_key` |
| `SESSION_CLOSED` | 409 | нет открытой смены кассы. Гостю не показывать код, текст в разделе «Что показать гостю» |
| `NO_ORDERS` | 409 | запрос счёта или `type=bill` без позиций |
| `SEAT_UNSUPPORTED` | 422 | `bill/request` с `mode=by_seat` на заказе без номеров гостей |
| `GUEST_REQUIRED` | 422 | разделённый заказ: в `order/create` или `bill/request` нет `guest` |
| `GUEST_SPLIT_LOCKED` | 409 | стол уже без мест (`guests_split: false` и блюда есть), а в запросе передан `guest` |
| `GUEST_BILL_CLOSED` | 409 | этот номер уже закрыл свой счёт |
| `EMPTY_DISHES` | 400 | пустой список |
| `DISH_NOT_FOUND` | 422 | блюда нет в меню |
| `STOPLIST` | 409 | стоп-лист |
| `TYPE_REQUIRED` / `SIZE_REQUIRED` | 422 | не выбран тип/размер пакета |
| `COMBO_UNAVAILABLE` | 422 | нет такой пары Type/Size |
| `REQUIRED_MODIFIER` | 422 | нет обязательной добавки |
| `UNKNOWN_MODIFIER` | 422 | чужой id модификатора |
| `PRICE_CHANGED` | 409 | цена устарела (create) |
| `VALIDATION_FAILED` | 400/500 | прочая валидация / конфиг |
| `NOT_FOUND` | 404 | картинка / статус токена |

## Тестовая среда

- Рабочая станция сайта: `webapi_config_id` в `cnf.php` (тип shop/webapi с `f_cashbox_id`).
- Нужна **открытая смена** этой кассы.
- Заказ уходит на кухню (service print). Для теста берите свободный стол.
- Ключи столов выпускайте только через staff `issue-key`; не светите токены в публичных чатах.
- `SESSION_CLOSED` гостю не показывают. На сайте текст: «Заказ временно недоступен. Позовите официанта.»
- Миграция БД: `run_update.php` (v252) — `guest_order_round`, `guest_order_idempotency.f_round_id`, `guest_table_signal`. Раньше v251: `external_api_key.f_table_id`, `guest_order_idempotency`.

## Вне скоупа сейчас

Оплата с этого API (`payment/create`, `payment/status`, `payment/confirm`) и webhook. Когда оплата прошла снаружи, `session.amount_paid` и `session.amount_due` меняются сами, отдельного события нет.

Счёт по местам входит в этот API: раздел «Разделение счёта по местам (by seat)». `order/create` с `guest` пишет блюда на место, `session.guests` отдаёт суммы мест, `bill/request` с `mode: "by_seat"` закрывает одно место.

---

## Справка киоска: модификаторы и пакеты

### Модификаторы

Из `f_data` карточки, по которой нажали. Независимые галочки. `f_required: true` обязателен в `modifiers` при create. Цена штуки += сумма `f_price` отмеченных.

### Пакет Type / Size

Выбор показывать, если различных Type (или Size) больше одного. Пара допустима только если есть строка комплектации с обоими значениями.

### Связанные напитки / добавки

`f_related_drink` / `f_related_other` — отдельные строки корзины (отдельные элементы `dishes`), не модификаторы пакета.
