# Stored procedures / functions

## Как работать

1. **Смотри и правь** отдельные файлы здесь (`engine/v2/worker/sp/*.sql`).
2. `storedRoutinesVersion()` в `engine/v2/worker/routines.php` меняется только по отдельной просьбе. Пока номер прежний, FrontDesk процедуры заново не создаёт.
3. **Собери один скрипт** из каталога `engine/db/`:

```bat
build_sp.bat
```

или

```bash
python build_sp_sql.py
```

4. **На сервере выполни только** `engine/db/sp.sql` — он пересоздаёт все рутины (`DROP` + `CREATE`).

```bash
mysql -uroot -p YOUR_DB < sp.sql
```

`sp.sql` руками не править — он перезаписывается сборщиком.
