DROP FUNCTION IF EXISTS sf_store2_output;
DELIMITER $$

CREATE FUNCTION sf_store2_output(params longtext)
    RETURNS longtext
BEGIN
    DECLARE current_version int DEFAULT 0;
    DECLARE current_status int DEFAULT 0;
    DECLARE doc_uuid char(36) COLLATE latin1_general_ci DEFAULT JSON_VALUE(params, '$.doc_uuid');
    DECLARE store_id int DEFAULT JSON_VALUE(params, '$.doc_store_out');
    DECLARE doc_date datetime DEFAULT JSON_VALUE(params, '$.doc_date');
    DECLARE new_status int DEFAULT CAST(JSON_VALUE(params, '$.doc_status') AS UNSIGNED);

    DECLARE total_cost DECIMAL(14, 2) DEFAULT 0;
    DECLARE lock_cnt BIGINT DEFAULT 0;
    DECLARE has_abs INT DEFAULT 0;

    -- 1. Получаем текущее состояние документа
    SET current_status = -1;

    -- Materialize the header first: locking a missing PK value would take a gap lock and
    -- deadlock against a parallel document inserting into the same gap.
    INSERT IGNORE INTO store_document (f_id, f_status, f_version) VALUES (doc_uuid, -1, 0);

    SELECT f_version, f_status
    INTO current_version, current_status
    FROM store_document
    WHERE f_id = doc_uuid FOR
    UPDATE;

    -- Проверка версии
    IF (current_version > 0 AND current_version <> CAST(JSON_VALUE(params, '$.doc_version') AS UNSIGNED)) THEN
        RETURN JSON_COMPACT(JSON_OBJECT('status', 1, 'msg', 'version_error'));
    END IF;

    -- 2. РЕВЕРС (как sf_store2_output_delete). Sale write-offs usually have no absorption —
    -- skip heavy qmerge and only restore f_qty_left.
    IF (current_status = 1) THEN
        IF EXISTS (
            SELECT 1
            FROM (SELECT DISTINCT f_batch_id AS bid
                  FROM store_moves
                  WHERE f_doc = doc_uuid) om
                     INNER JOIN store_moves sm_abs ON sm_abs.f_batch_id = om.bid
            WHERE sm_abs.f_qty_in > 0
              AND sm_abs.f_doc_row_id <> sm_abs.f_batch_id
        ) THEN
            SET has_abs = 1;
        END IF;

        IF has_abs = 1 THEN
            UPDATE store_moves sm_main
                INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                            FROM (SELECT am.f_doc_row_id                         AS rid,
                                         LEAST(o.qty_out, ss.f_qty_in, am.abs_q) AS qmerge
                                  FROM store_stock ss
                                           INNER JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                                       FROM store_moves
                                                       WHERE f_doc = doc_uuid
                                                       GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                           INNER JOIN (SELECT DISTINCT sm_in.f_batch_id
                                                       FROM store_moves sm_in
                                                                INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                                                                            FROM store_moves
                                                                            WHERE f_doc = doc_uuid) b
                                                                           ON b.bid = sm_in.f_batch_id
                                                       WHERE sm_in.f_qty_in > 0
                                                         AND sm_in.f_doc_row_id <> sm_in.f_batch_id) hx
                                                      ON hx.f_batch_id = ss.f_id
                                           INNER JOIN (SELECT sm.f_batch_id, sm.f_doc_row_id, SUM(sm.f_qty_in) AS abs_q
                                                       FROM store_moves sm
                                                                INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                                                                            FROM store_moves
                                                                            WHERE f_doc = doc_uuid) b
                                                                           ON b.bid = sm.f_batch_id
                                                       WHERE sm.f_qty_in > 0
                                                         AND sm.f_doc_row_id <> sm.f_batch_id
                                                       GROUP BY sm.f_batch_id, sm.f_doc_row_id) am
                                                      ON am.f_batch_id = ss.f_id
                                  WHERE ss.f_qty_left = 0
                                    AND ss.f_qty_in > 0) b
                            GROUP BY b.rid) x ON sm_main.f_batch_id = x.rid AND sm_main.f_doc_row_id = x.rid
            SET sm_main.f_qty_in = sm_main.f_qty_in + x.qmerge,
                sm_main.f_total  = (sm_main.f_qty_in + x.qmerge) * sm_main.f_price;

            UPDATE store_stock sr
                INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                            FROM (SELECT am.f_doc_row_id                         AS rid,
                                         LEAST(o.qty_out, ss.f_qty_in, am.abs_q) AS qmerge
                                  FROM store_stock ss
                                           INNER JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                                       FROM store_moves
                                                       WHERE f_doc = doc_uuid
                                                       GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                           INNER JOIN (SELECT DISTINCT sm_in.f_batch_id
                                                       FROM store_moves sm_in
                                                                INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                                                                            FROM store_moves
                                                                            WHERE f_doc = doc_uuid) b
                                                                           ON b.bid = sm_in.f_batch_id
                                                       WHERE sm_in.f_qty_in > 0
                                                         AND sm_in.f_doc_row_id <> sm_in.f_batch_id) hx
                                                      ON hx.f_batch_id = ss.f_id
                                           INNER JOIN (SELECT sm.f_batch_id, sm.f_doc_row_id, SUM(sm.f_qty_in) AS abs_q
                                                       FROM store_moves sm
                                                                INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                                                                            FROM store_moves
                                                                            WHERE f_doc = doc_uuid) b
                                                                           ON b.bid = sm.f_batch_id
                                                       WHERE sm.f_qty_in > 0
                                                         AND sm.f_doc_row_id <> sm.f_batch_id
                                                       GROUP BY sm.f_batch_id, sm.f_doc_row_id) am
                                                      ON am.f_batch_id = ss.f_id
                                  WHERE ss.f_qty_left = 0
                                    AND ss.f_qty_in > 0) b
                            GROUP BY b.rid) x ON sr.f_id = x.rid
            SET sr.f_qty_in   = sr.f_qty_in + x.qmerge,
                sr.f_qty_left = sr.f_qty_left + x.qmerge;

            UPDATE store_stock ss
                INNER JOIN (SELECT am.f_batch_id                                AS nid,
                                   SUM(LEAST(o.qty_out, ss.f_qty_in, am.abs_q)) AS qmerge
                            FROM store_stock ss
                                     INNER JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                                 FROM store_moves
                                                 WHERE f_doc = doc_uuid
                                                 GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                     INNER JOIN (SELECT DISTINCT sm_in.f_batch_id
                                                 FROM store_moves sm_in
                                                          INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                                                                      FROM store_moves
                                                                      WHERE f_doc = doc_uuid) b
                                                                     ON b.bid = sm_in.f_batch_id
                                                 WHERE sm_in.f_qty_in > 0
                                                   AND sm_in.f_doc_row_id <> sm_in.f_batch_id) hx
                                                ON hx.f_batch_id = ss.f_id
                                     INNER JOIN (SELECT sm.f_batch_id, sm.f_doc_row_id, SUM(sm.f_qty_in) AS abs_q
                                                 FROM store_moves sm
                                                          INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                                                                      FROM store_moves
                                                                      WHERE f_doc = doc_uuid) b
                                                                     ON b.bid = sm.f_batch_id
                                                 WHERE sm.f_qty_in > 0
                                                   AND sm.f_doc_row_id <> sm.f_batch_id
                                                 GROUP BY sm.f_batch_id, sm.f_doc_row_id) am
                                                ON am.f_batch_id = ss.f_id
                            WHERE ss.f_qty_left = 0
                              AND ss.f_qty_in > 0
                            GROUP BY am.f_batch_id) d ON ss.f_id = d.nid
            SET ss.f_qty_in   = ss.f_qty_in - d.qmerge,
                ss.f_qty_left = 0;

            UPDATE store_stock ss
                INNER JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                            FROM store_moves
                            WHERE f_doc = doc_uuid
                            GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
                LEFT JOIN (SELECT DISTINCT sm_in.f_batch_id
                           FROM store_moves sm_in
                                    INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                                                FROM store_moves
                                                WHERE f_doc = doc_uuid) b ON b.bid = sm_in.f_batch_id
                           WHERE sm_in.f_qty_in > 0
                             AND sm_in.f_doc_row_id <> sm_in.f_batch_id) hx ON hx.f_batch_id = ss.f_id
            SET ss.f_qty_left = ss.f_qty_left + sm.qty_out
            WHERE hx.f_batch_id IS NULL;

            DELETE sm_abs
            FROM store_moves sm_abs
                     INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                                 FROM store_moves
                                 WHERE f_doc = doc_uuid) om ON om.bid = sm_abs.f_batch_id
            WHERE sm_abs.f_qty_in > 0
              AND sm_abs.f_doc_row_id <> sm_abs.f_batch_id;
        ELSE
            UPDATE store_stock ss
                INNER JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                            FROM store_moves
                            WHERE f_doc = doc_uuid
                            GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
            SET ss.f_qty_left = ss.f_qty_left + sm.qty_out;
        END IF;
    END IF;

    -- Emptied batches are dropped while this document's moves still exist: joining them keeps
    -- the statement on idx_moves_doc instead of scanning and locking the whole store_stock.
    IF (current_status = 1) THEN
        DELETE ss
        FROM store_stock ss
            JOIN (SELECT DISTINCT f_batch_id AS bid FROM store_moves WHERE f_doc = doc_uuid) b ON b.bid = ss.f_id
        WHERE ss.f_qty_in = 0
          AND ss.f_qty_left = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves sm WHERE sm.f_batch_id = ss.f_id AND sm.f_doc <> doc_uuid);
    END IF;

    DELETE FROM store_moves WHERE f_doc = doc_uuid;
    DELETE FROM store_stock WHERE f_doc = doc_uuid AND f_qty_in = 0 AND f_qty_left < 0;

    -- 3. Сохраняем/Обновляем заголовок
    INSERT INTO store_document (f_id, f_status, f_doc_type, f_doc_date, f_store_out, f_user_id, f_version, f_data)
    VALUES (doc_uuid, new_status, 2, doc_date, store_id, JSON_VALUE(params, '$.doc_user_id'), 1,
            JSON_EXTRACT(params, '$.doc_data'))
    ON DUPLICATE KEY UPDATE f_status    = VALUES(f_status),
                            f_doc_type  = VALUES(f_doc_type),
                            f_doc_date  = VALUES(f_doc_date),
                            f_store_out = VALUES(f_store_out),
                            f_user_id   = VALUES(f_user_id),
                            f_data      = VALUES(f_data),
                            f_version   = f_version + 1;

    -- 4. Заполняем пользовательские строки
    DELETE FROM store_user WHERE f_doc = doc_uuid;
    INSERT INTO store_user (f_id, f_doc, f_item_id, f_qty, f_comment, f_row)
    SELECT jt.row_uuid, doc_uuid, jt.item_id, jt.qty, jt.comment, jt.row
    FROM JSON_TABLE(params, '$.items[*]'
                    COLUMNS (row_uuid CHAR(36) PATH '$.id', item_id INT PATH '$.item_id',
                        qty DECIMAL(14, 4) PATH '$.qty', comment varchar(255) PATH '$.comment', row int PATH '$.row')
         ) AS jt;

    -- 5. Set-based FIFO (row granularity preserved for store_user / f_doc_row_id;
    --    same totals as aggregating by item_id; MariaDB FUNCTION cannot use TEMPORARY TABLE,
    --    so allocations are materialized in store_fifo_alloc before updating store_stock).
    IF (new_status = 1) THEN
        DELETE FROM store_fifo_alloc WHERE f_doc = doc_uuid;

        -- Lock positive batches for items in this document (race with parallel posts).
        SELECT COUNT(*)
        INTO lock_cnt
        FROM store_stock ss
        WHERE ss.f_store_id = store_id
          AND ss.f_qty_left > 0
          AND ss.f_item_id IN (
            SELECT DISTINCT COALESCE(
                                 NULLIF(IFNULL(NULLIF(g.f_storeid, 0), g.f_id), 0),
                                 jt.user_item_id
                             )
            FROM JSON_TABLE(params, '$.items[*]'
                            COLUMNS (user_item_id INT PATH '$.item_id')
                 ) AS jt
                     LEFT JOIN c_goods g ON g.f_id = jt.user_item_id
        )
        FOR UPDATE;

        INSERT INTO store_fifo_alloc (f_doc, f_row_id, f_batch_id, f_item_id, f_qty, f_price)
        WITH needs AS (
            SELECT jt.ord,
                   jt.row_id,
                   CAST(jt.qty AS DECIMAL(14, 4)) AS qty,
                   COALESCE(
                       NULLIF(IFNULL(NULLIF(g.f_storeid, 0), g.f_id), 0),
                       jt.user_item_id
                   ) AS item_id
            FROM JSON_TABLE(params, '$.items[*]'
                            COLUMNS (
                                ord FOR ORDINALITY,
                                user_item_id INT PATH '$.item_id',
                                qty DECIMAL(14, 4) PATH '$.qty',
                                row_id CHAR(36) PATH '$.id'
                                )
                 ) AS jt
                     LEFT JOIN c_goods g ON g.f_id = jt.user_item_id
        ),
             need_cum AS (
                 SELECT n.ord,
                        n.row_id,
                        n.item_id,
                        n.qty,
                        CAST(SUM(n.qty) OVER (PARTITION BY n.item_id ORDER BY n.ord) - n.qty AS DECIMAL(14, 4))
                            AS cum_need_start,
                        CAST(SUM(n.qty) OVER (PARTITION BY n.item_id ORDER BY n.ord) AS DECIMAL(14, 4))
                            AS cum_need_end
                 FROM needs n
                 WHERE n.qty > 0
             ),
             batches AS (
                 SELECT ss.f_id,
                        ss.f_item_id,
                        CAST(ss.f_qty_left AS DECIMAL(14, 4)) AS f_qty_left,
                        CAST(ss.f_price AS DECIMAL(14, 2)) AS f_price,
                        CAST(SUM(ss.f_qty_left)
                                 OVER (PARTITION BY ss.f_item_id ORDER BY ss.f_batch_date ASC, ss.f_id ASC) -
                             ss.f_qty_left AS DECIMAL(14, 4)) AS cum_batch_start,
                        CAST(SUM(ss.f_qty_left)
                                 OVER (PARTITION BY ss.f_item_id ORDER BY ss.f_batch_date ASC, ss.f_id ASC)
                             AS DECIMAL(14, 4)) AS cum_batch_end
                 FROM store_stock ss
                 WHERE ss.f_store_id = store_id
                   AND ss.f_qty_left > 0
                   AND ss.f_item_id IN (SELECT DISTINCT item_id FROM need_cum)
             ),
             alloc AS (
                 SELECT nc.row_id,
                        nc.item_id,
                        b.f_id AS batch_id,
                        b.f_price,
                        CAST(GREATEST(
                                 0,
                                 LEAST(nc.cum_need_end, b.cum_batch_end) -
                                 GREATEST(nc.cum_need_start, b.cum_batch_start)
                             ) AS DECIMAL(14, 4)) AS take_qty
                 FROM need_cum nc
                          INNER JOIN batches b ON b.f_item_id = nc.item_id
             )
        SELECT doc_uuid,
               a.row_id,
               a.batch_id,
               a.item_id,
               a.take_qty,
               a.f_price
        FROM alloc a
        WHERE a.take_qty > 0;

        UPDATE store_stock ss
            INNER JOIN (SELECT f_batch_id, CAST(SUM(f_qty) AS DECIMAL(14, 4)) AS qty_out
                        FROM store_fifo_alloc
                        WHERE f_doc = doc_uuid
                        GROUP BY f_batch_id) m ON m.f_batch_id = ss.f_id
        SET ss.f_qty_left = ss.f_qty_left - m.qty_out;

        INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_out,
                                 f_price, f_total)
        SELECT UUID(),
               doc_uuid,
               a.f_row_id,
               a.f_batch_id,
               store_id,
               a.f_item_id,
               a.f_qty,
               a.f_price,
               CAST(a.f_qty * a.f_price AS DECIMAL(14, 2))
        FROM store_fifo_alloc a
        WHERE a.f_doc = doc_uuid;

        INSERT INTO store_stock (f_id, f_doc, f_doc_row_id, f_batch_date, f_store_id, f_item_id, f_qty_in,
                                 f_qty_left, f_price)
        WITH needs AS (
            SELECT jt.row_id,
                   CAST(jt.qty AS DECIMAL(14, 4)) AS qty,
                   COALESCE(
                       NULLIF(IFNULL(NULLIF(g.f_storeid, 0), g.f_id), 0),
                       jt.user_item_id
                   ) AS item_id
            FROM JSON_TABLE(params, '$.items[*]'
                            COLUMNS (
                                user_item_id INT PATH '$.item_id',
                                qty DECIMAL(14, 4) PATH '$.qty',
                                row_id CHAR(36) PATH '$.id'
                                )
                 ) AS jt
                     LEFT JOIN c_goods g ON g.f_id = jt.user_item_id
        ),
             got AS (
                 SELECT f_row_id, CAST(SUM(f_qty) AS DECIMAL(14, 4)) AS qty_got
                 FROM store_fifo_alloc
                 WHERE f_doc = doc_uuid
                 GROUP BY f_row_id
             )
        SELECT UUID(),
               doc_uuid,
               n.row_id,
               doc_date,
               store_id,
               n.item_id,
               0,
               CAST(-(n.qty - IFNULL(g.qty_got, 0)) AS DECIMAL(14, 4)),
               CAST(IFNULL(cg.f_lastinputprice, 0) AS DECIMAL(14, 2))
        FROM needs n
                 LEFT JOIN got g ON g.f_row_id = n.row_id
                 LEFT JOIN c_goods cg ON cg.f_id = n.item_id
        WHERE n.qty > IFNULL(g.qty_got, 0);

        INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_out,
                                 f_price, f_total)
        SELECT UUID(),
               doc_uuid,
               ss.f_doc_row_id,
               ss.f_id,
               store_id,
               ss.f_item_id,
               CAST(-ss.f_qty_left AS DECIMAL(14, 4)),
               CAST(ss.f_price AS DECIMAL(14, 2)),
               CAST((-ss.f_qty_left) * ss.f_price AS DECIMAL(14, 2))
        FROM store_stock ss
        WHERE ss.f_doc = doc_uuid
          AND ss.f_qty_in = 0
          AND ss.f_qty_left < 0
          AND NOT EXISTS (SELECT 1 FROM store_moves sm WHERE sm.f_batch_id = ss.f_id);

        DELETE FROM store_fifo_alloc WHERE f_doc = doc_uuid;

        SELECT CAST(IFNULL(SUM(f_total), 0) AS DECIMAL(14, 2))
        INTO total_cost
        FROM store_moves
        WHERE f_doc = doc_uuid;

        UPDATE store_user su
            JOIN (SELECT f_doc_row_id,
                         CAST(SUM(f_total) AS DECIMAL(14, 2)) AS row_total,
                         CAST(SUM(f_qty_out) AS DECIMAL(14, 4)) AS row_qty
                  FROM store_moves
                  WHERE f_doc = doc_uuid
                  GROUP BY f_doc_row_id) AS sm
            ON su.f_id = sm.f_doc_row_id
        SET su.f_price = sm.row_total / NULLIF(sm.row_qty, 0),
            su.f_total = sm.row_total
        WHERE su.f_doc = doc_uuid;
    END IF;

    -- Финальное обновление суммы документа
    UPDATE store_document SET f_sum = total_cost WHERE f_id = doc_uuid;

    RETURN JSON_COMPACT(JSON_OBJECT('status', 0, 'cost', total_cost));
END$$
DELIMITER ;
