DROP FUNCTION IF EXISTS sf_store2_make_draft;
DELIMITER $$

-- Posted → draft without rewriting store_user. Reverse stock/cash only, then set f_status=2.
CREATE FUNCTION sf_store2_make_draft(p_doc_uuid CHAR(36))
    RETURNS longtext
BEGIN
    DECLARE v_status INT DEFAULT NULL;
    DECLARE v_doc_type INT DEFAULT 0;
    DECLARE v_version INT DEFAULT 0;
    DECLARE v_new_version INT DEFAULT 0;

    SET sql_safe_updates = 0;

    IF NOT EXISTS (SELECT 1 FROM store_document WHERE f_id = p_doc_uuid) THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'document_not_found');
    END IF;

    SELECT f_status, f_doc_type, f_version
    INTO v_status, v_doc_type, v_version
    FROM store_document
    WHERE f_id = p_doc_uuid
        FOR UPDATE;

    IF v_status IS NULL THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'document_not_found');
    END IF;

    -- Legacy draft was 0; treat 0/2 as already draft.
    IF v_status = 0 OR v_status = 2 THEN
        IF v_status = 0 THEN
            UPDATE store_document SET f_status = 2 WHERE f_id = p_doc_uuid;
        END IF;
        RETURN JSON_OBJECT('status', 0, 'version', IFNULL(v_version, 0));
    END IF;

    IF v_status <> 1 THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'invalid_status', 'doc_status', v_status);
    END IF;

    IF v_doc_type = 1 THEN
        -- ===== INPUT reverse (same as sf_store2_input when unposting) =====
        UPDATE store_stock ss
            JOIN (SELECT sm.f_batch_id, SUM(sm.f_qty_in) AS healed
                  FROM store_moves sm
                  WHERE sm.f_doc = p_doc_uuid
                    AND sm.f_qty_in > 0
                    AND sm.f_doc_row_id <> sm.f_batch_id
                  GROUP BY sm.f_batch_id) h ON h.f_batch_id = ss.f_id
        SET ss.f_qty_in     = ss.f_qty_in - h.healed,
            ss.f_qty_left   = ss.f_qty_left - h.healed,
            ss.f_price      = IF(ss.f_qty_in > 0, ss.f_price, 0),
            ss.f_doc        = IF(ss.f_qty_in > 0 AND ss.f_doc <> p_doc_uuid, ss.f_doc, NULL),
            ss.f_doc_row_id = IF(ss.f_doc IS NOT NULL, ss.f_doc_row_id, NULL);

        own_batches:
        BEGIN
            DECLARE done_own INT DEFAULT FALSE;
            DECLARE o_id CHAR(36);
            DECLARE o_consumed DECIMAL(14, 4);
            DECLARE o_store INT;
            DECLARE o_item INT;
            DECLARE o_date DATETIME;
            DECLARE o_hole CHAR(36);
            DECLARE cur_own CURSOR FOR
                SELECT ss.f_id, ss.f_qty_in - ss.f_qty_left, ss.f_store_id, ss.f_item_id, ss.f_batch_date
                FROM store_stock ss
                WHERE ss.f_doc = p_doc_uuid
                  AND ss.f_id = ss.f_doc_row_id
                  AND EXISTS (SELECT 1
                              FROM store_moves sm
                              WHERE sm.f_batch_id = ss.f_id
                                AND sm.f_doc <> p_doc_uuid);
            DECLARE CONTINUE HANDLER FOR NOT FOUND SET done_own = TRUE;

            OPEN cur_own;
            own_loop:
            LOOP
                FETCH cur_own INTO o_id, o_consumed, o_store, o_item, o_date;
                IF done_own THEN
                    LEAVE own_loop;
                END IF;
                IF o_consumed > 0 THEN
                    SET o_hole = UUID();
                    INSERT INTO store_stock (f_id, f_doc, f_doc_row_id, f_batch_date, f_store_id, f_item_id,
                                             f_qty_in, f_qty_left, f_price)
                    VALUES (o_hole, NULL, NULL, o_date, o_store, o_item, 0, -o_consumed, 0);
                    UPDATE store_moves
                    SET f_batch_id = o_hole
                    WHERE f_batch_id = o_id
                      AND f_doc <> p_doc_uuid;
                END IF;
            END LOOP;
            CLOSE cur_own;
        END own_batches;

        DELETE FROM store_moves WHERE f_doc = p_doc_uuid;
        DELETE FROM store_stock WHERE f_doc = p_doc_uuid;

        -- Cash float restore (as in sf_store2_input_delete), then drop cash/debt rows.
        cash_rev:
        BEGIN
            DECLARE done_rev INT DEFAULT FALSE;
            DECLARE rev_session_id INT DEFAULT 0;
            DECLARE rev_float_credit DECIMAL(14, 2) DEFAULT 0;
            DECLARE cur_rev CURSOR FOR
                SELECT f_session_id, COALESCE(SUM(f_credit), 0)
                FROM cash_operations
                WHERE f_order_id = p_doc_uuid
                  AND f_session_id > 0
                  AND f_affects_float = 1
                GROUP BY f_session_id;
            DECLARE CONTINUE HANDLER FOR NOT FOUND SET done_rev = TRUE;
            OPEN cur_rev;
            rev_loop:
            LOOP
                FETCH cur_rev INTO rev_session_id, rev_float_credit;
                IF done_rev THEN
                    LEAVE rev_loop;
                END IF;
                UPDATE cash_session
                SET f_amount_expected = f_amount_expected + rev_float_credit
                WHERE f_id = rev_session_id;
            END LOOP;
            CLOSE cur_rev;
        END cash_rev;

        DELETE FROM cash_operations WHERE f_order_id = p_doc_uuid;
        DELETE FROM cash_debts WHERE f_doc_uuid = p_doc_uuid;
        DELETE FROM b_clients_debts WHERE f_storedoc = p_doc_uuid;

    ELSEIF v_doc_type = 2 THEN
        -- ===== OUTPUT reverse (same as sf_store2_output) =====
        UPDATE store_moves sm_main
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q) AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = p_doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN
                                              (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx
                                      ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN
                                              (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sm_main.f_batch_id = x.rid AND sm_main.f_doc_row_id = x.rid
        SET sm_main.f_qty_in = sm_main.f_qty_in + x.qmerge,
            sm_main.f_total  = (sm_main.f_qty_in + x.qmerge) * sm_main.f_price;

        UPDATE store_stock sr
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q) AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = p_doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN
                                              (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx
                                      ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN
                                              (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sr.f_id = x.rid
        SET sr.f_qty_in   = sr.f_qty_in + x.qmerge,
            sr.f_qty_left = sr.f_qty_left + x.qmerge;

        UPDATE store_stock ss
            INNER JOIN (SELECT am.f_batch_id AS nid,
                               SUM(LEAST(o.qty_out, ss.f_qty_in, am.abs_q)) AS qmerge
                        FROM store_stock ss
                            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                  FROM store_moves
                                  WHERE f_doc = p_doc_uuid
                                  GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                            JOIN (SELECT DISTINCT sm_in.f_batch_id
                                  FROM store_moves sm_in
                                  WHERE sm_in.f_qty_in > 0
                                    AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                    AND sm_in.f_batch_id IN
                                        (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx
                                ON hx.f_batch_id = ss.f_id
                            JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                  FROM store_moves
                                  WHERE f_qty_in > 0
                                    AND f_doc_row_id <> f_batch_id
                                    AND f_batch_id IN
                                        (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                  GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                        WHERE ss.f_qty_left = 0
                          AND ss.f_qty_in > 0
                        GROUP BY am.f_batch_id) d ON ss.f_id = d.nid
        SET ss.f_qty_in   = ss.f_qty_in - d.qmerge,
            ss.f_qty_left = 0;

        UPDATE store_stock ss
            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                  FROM store_moves
                  WHERE f_doc = p_doc_uuid
                  GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
            LEFT JOIN (SELECT DISTINCT sm_in.f_batch_id
                       FROM store_moves sm_in
                       WHERE sm_in.f_qty_in > 0
                         AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                         AND sm_in.f_batch_id IN
                             (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx
                ON hx.f_batch_id = ss.f_id
        SET ss.f_qty_left = ss.f_qty_left + sm.qty_out
        WHERE hx.f_batch_id IS NULL;

        DELETE sm_abs
        FROM store_moves sm_abs
            INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                        FROM store_moves
                        WHERE f_doc = p_doc_uuid) om ON om.bid = sm_abs.f_batch_id
        WHERE sm_abs.f_qty_in > 0
          AND sm_abs.f_doc_row_id <> sm_abs.f_batch_id;

        DELETE ss
        FROM store_stock ss
            JOIN (SELECT DISTINCT f_batch_id AS bid FROM store_moves WHERE f_doc = p_doc_uuid) b ON b.bid = ss.f_id
        WHERE ss.f_qty_in = 0
          AND ss.f_qty_left = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves sm WHERE sm.f_batch_id = ss.f_id AND sm.f_doc <> p_doc_uuid);

        DELETE FROM store_moves WHERE f_doc = p_doc_uuid;
        DELETE FROM store_stock WHERE f_doc = p_doc_uuid AND f_qty_in = 0 AND f_qty_left < 0;

    ELSEIF v_doc_type = 3 THEN
        -- ===== MOVE reverse =====
        IF EXISTS (SELECT 1
                   FROM store_moves sm
                            JOIN store_stock ss ON sm.f_batch_id = ss.f_id
                   WHERE ss.f_doc = p_doc_uuid
                     AND ss.f_qty_in > 0
                     AND sm.f_doc <> p_doc_uuid) THEN
            RETURN JSON_OBJECT('status', 2, 'msg', 'already_sold_cannot_edit');
        END IF;

        UPDATE store_stock ss
            JOIN (SELECT sm.f_batch_id, SUM(sm.f_qty_in) AS healed
                  FROM store_moves sm
                  WHERE sm.f_doc = p_doc_uuid
                    AND sm.f_qty_in > 0
                    AND sm.f_doc_row_id <> sm.f_batch_id
                  GROUP BY sm.f_batch_id) h ON h.f_batch_id = ss.f_id
        SET ss.f_qty_in     = ss.f_qty_in - h.healed,
            ss.f_qty_left   = ss.f_qty_left - h.healed,
            ss.f_price      = IF(ss.f_qty_in > 0, ss.f_price, 0),
            ss.f_doc        = IF(ss.f_qty_in > 0 AND ss.f_doc <> p_doc_uuid, ss.f_doc, NULL),
            ss.f_doc_row_id = IF(ss.f_doc IS NOT NULL, ss.f_doc_row_id, NULL);

        DELETE FROM store_stock WHERE f_doc = p_doc_uuid AND f_qty_in > 0;
        DELETE FROM store_moves WHERE f_doc = p_doc_uuid AND f_qty_in > 0;

        UPDATE store_moves sm_main
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q) AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = p_doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN
                                              (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx
                                      ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN
                                              (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sm_main.f_batch_id = x.rid AND sm_main.f_doc_row_id = x.rid
        SET sm_main.f_qty_in = sm_main.f_qty_in + x.qmerge,
            sm_main.f_total  = (sm_main.f_qty_in + x.qmerge) * sm_main.f_price;

        UPDATE store_stock sr
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q) AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = p_doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN
                                              (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx
                                      ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN
                                              (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sr.f_id = x.rid
        SET sr.f_qty_in   = sr.f_qty_in + x.qmerge,
            sr.f_qty_left = sr.f_qty_left + x.qmerge;

        UPDATE store_stock ss
            INNER JOIN (SELECT am.f_batch_id AS nid,
                               SUM(LEAST(o.qty_out, ss.f_qty_in, am.abs_q)) AS qmerge
                        FROM store_stock ss
                            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                  FROM store_moves
                                  WHERE f_doc = p_doc_uuid
                                  GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                            JOIN (SELECT DISTINCT sm_in.f_batch_id
                                  FROM store_moves sm_in
                                  WHERE sm_in.f_qty_in > 0
                                    AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                    AND sm_in.f_batch_id IN
                                        (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx
                                ON hx.f_batch_id = ss.f_id
                            JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                  FROM store_moves
                                  WHERE f_qty_in > 0
                                    AND f_doc_row_id <> f_batch_id
                                    AND f_batch_id IN
                                        (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                  GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                        WHERE ss.f_qty_left = 0
                          AND ss.f_qty_in > 0
                        GROUP BY am.f_batch_id) d ON ss.f_id = d.nid
        SET ss.f_qty_in   = ss.f_qty_in - d.qmerge,
            ss.f_qty_left = 0;

        UPDATE store_stock ss
            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                  FROM store_moves
                  WHERE f_doc = p_doc_uuid
                  GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
            LEFT JOIN (SELECT DISTINCT sm_in.f_batch_id
                       FROM store_moves sm_in
                       WHERE sm_in.f_qty_in > 0
                         AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                         AND sm_in.f_batch_id IN
                             (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx
                ON hx.f_batch_id = ss.f_id
        SET ss.f_qty_left = ss.f_qty_left + sm.qty_out
        WHERE hx.f_batch_id IS NULL;

        DELETE sm_abs
        FROM store_moves sm_abs
            INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                        FROM store_moves
                        WHERE f_doc = p_doc_uuid) om ON om.bid = sm_abs.f_batch_id
        WHERE sm_abs.f_qty_in > 0
          AND sm_abs.f_doc_row_id <> sm_abs.f_batch_id;

        DELETE ss
        FROM store_stock ss
            JOIN (SELECT DISTINCT f_batch_id AS bid FROM store_moves WHERE f_doc = p_doc_uuid) b ON b.bid = ss.f_id
        WHERE ss.f_qty_in = 0
          AND ss.f_qty_left = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves sm WHERE sm.f_batch_id = ss.f_id AND sm.f_doc <> p_doc_uuid);

        DELETE FROM store_moves WHERE f_doc = p_doc_uuid;
        DELETE FROM store_stock WHERE f_doc = p_doc_uuid AND f_qty_in = 0 AND f_qty_left < 0;

    ELSEIF v_doc_type = 4 THEN
        -- ===== COMPLECT reverse =====
        IF EXISTS (SELECT 1
                   FROM store_moves sm
                            JOIN store_stock ss ON sm.f_batch_id = ss.f_id
                   WHERE ss.f_doc = p_doc_uuid
                     AND ss.f_qty_in > 0
                     AND sm.f_doc <> p_doc_uuid) THEN
            RETURN JSON_OBJECT('status', 2, 'msg', 'already_sold_cannot_edit');
        END IF;

        UPDATE store_stock ss
            JOIN (SELECT sm.f_batch_id, SUM(sm.f_qty_in) AS healed
                  FROM store_moves sm
                  WHERE sm.f_doc = p_doc_uuid
                    AND sm.f_qty_in > 0
                    AND sm.f_doc_row_id <> sm.f_batch_id
                  GROUP BY sm.f_batch_id) h ON h.f_batch_id = ss.f_id
        SET ss.f_qty_in     = ss.f_qty_in - h.healed,
            ss.f_qty_left   = ss.f_qty_left - h.healed,
            ss.f_price      = IF(ss.f_qty_in > 0, ss.f_price, 0),
            ss.f_doc        = IF(ss.f_qty_in > 0 AND ss.f_doc <> p_doc_uuid, ss.f_doc, NULL),
            ss.f_doc_row_id = IF(ss.f_doc IS NOT NULL, ss.f_doc_row_id, NULL);

        DELETE FROM store_stock WHERE f_doc = p_doc_uuid AND f_qty_in > 0;
        DELETE FROM store_moves WHERE f_doc = p_doc_uuid AND f_qty_in > 0;

        UPDATE store_moves sm_main
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q) AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = p_doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN
                                              (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx
                                      ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN
                                              (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sm_main.f_batch_id = x.rid AND sm_main.f_doc_row_id = x.rid
        SET sm_main.f_qty_in = sm_main.f_qty_in + x.qmerge,
            sm_main.f_total  = (sm_main.f_qty_in + x.qmerge) * sm_main.f_price;

        UPDATE store_stock sr
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q) AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = p_doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN
                                              (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx
                                      ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN
                                              (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sr.f_id = x.rid
        SET sr.f_qty_in   = sr.f_qty_in + x.qmerge,
            sr.f_qty_left = sr.f_qty_left + x.qmerge;

        UPDATE store_stock ss
            INNER JOIN (SELECT am.f_batch_id AS nid,
                               SUM(LEAST(o.qty_out, ss.f_qty_in, am.abs_q)) AS qmerge
                        FROM store_stock ss
                            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                  FROM store_moves
                                  WHERE f_doc = p_doc_uuid
                                  GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                            JOIN (SELECT DISTINCT sm_in.f_batch_id
                                  FROM store_moves sm_in
                                  WHERE sm_in.f_qty_in > 0
                                    AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                    AND sm_in.f_batch_id IN
                                        (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx
                                ON hx.f_batch_id = ss.f_id
                            JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                  FROM store_moves
                                  WHERE f_qty_in > 0
                                    AND f_doc_row_id <> f_batch_id
                                    AND f_batch_id IN
                                        (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                  GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                        WHERE ss.f_qty_left = 0
                          AND ss.f_qty_in > 0
                        GROUP BY am.f_batch_id) d ON ss.f_id = d.nid
        SET ss.f_qty_in   = ss.f_qty_in - d.qmerge,
            ss.f_qty_left = 0;

        UPDATE store_stock ss
            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                  FROM store_moves
                  WHERE f_doc = p_doc_uuid
                  GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
            LEFT JOIN (SELECT DISTINCT sm_in.f_batch_id
                       FROM store_moves sm_in
                       WHERE sm_in.f_qty_in > 0
                         AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                         AND sm_in.f_batch_id IN
                             (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx
                ON hx.f_batch_id = ss.f_id
        SET ss.f_qty_left = ss.f_qty_left + sm.qty_out
        WHERE hx.f_batch_id IS NULL;

        DELETE sm_abs
        FROM store_moves sm_abs
            INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                        FROM store_moves
                        WHERE f_doc = p_doc_uuid) om ON om.bid = sm_abs.f_batch_id
        WHERE sm_abs.f_qty_in > 0
          AND sm_abs.f_doc_row_id <> sm_abs.f_batch_id;

        DELETE ss
        FROM store_stock ss
            JOIN (SELECT DISTINCT f_batch_id AS bid FROM store_moves WHERE f_doc = p_doc_uuid) b ON b.bid = ss.f_id
        WHERE ss.f_qty_in = 0
          AND ss.f_qty_left = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves sm WHERE sm.f_batch_id = ss.f_id AND sm.f_doc <> p_doc_uuid);

        DELETE FROM store_moves WHERE f_doc = p_doc_uuid;
        DELETE FROM store_stock WHERE f_doc = p_doc_uuid AND f_qty_in = 0 AND f_qty_left < 0;

    ELSE
        RETURN JSON_OBJECT('status', 1, 'msg', 'unknown_doc_type', 'doc_type', v_doc_type);
    END IF;

    SET v_new_version = IFNULL(v_version, 0) + 1;
    UPDATE store_document
    SET f_status  = 2,
        f_version = v_new_version
    WHERE f_id = p_doc_uuid;

    RETURN JSON_OBJECT('status', 0, 'version', v_new_version);
END$$
DELIMITER ;
