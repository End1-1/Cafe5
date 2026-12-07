# Store — мобильный склад

Часть `web.picassoapp`. В браузере: **http://127.0.0.1/store/**

Авторизация как FrontDesk (`login.php`, app `officen`).

## Исходники / сборка

```bash
cd store/frontend
npm run build
```

Сборка кладётся в [`web.picassoapp/store/`](../web.picassoapp/store/) (DocumentRoot Apache).

Dev (опционально): `npm run dev` → http://localhost:5180 с proxy на `/engine`.

## API

- `POST /engine/v2/store/init/get`
- `POST /engine/v2/store/goods-search/get`
- `POST /engine/v2/store/goods-create/create`
- документы: `common/store-move/*`, журналы: `officen/editors/get-all`
