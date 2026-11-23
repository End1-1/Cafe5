# Kitchen Service Ready

Телефонное приложение кухни: список блюд по заказам, смена статусов
Accepted / Cooking / Ready / Served (`o_goods_process`).

Аналог Waiter `DlgKitchenInProgressFine`, упрощённый UI.

## Запуск

```bash
cd KitchenServiceReady
flutter pub get
flutter run
```

Default server: `development.picassocloud.com` (HTTPS).

Вход: только PIN сотрудника (`engine/v2/worker/user-login/pin-login`).

API:

- `engine/v2/waiter/in-progress/get`
- `engine/v2/waiter/in-progress/update-status`

В настройках — чекбоксы, какие статусы можно ставить с устройства.
При появлении нового заказа/линии — звук `assets/sounds/new_order.wav`.
