DROP FUNCTION IF EXISTS sf_store2_post_draft;
DELIMITER $$

-- Draft → posted without rewriting store_user. Posts from existing store_user + header/f_data.
CREATE FUNCTION sf_store2_post_draft(p_doc_uuid CHAR(36))
    RETURNS longtext
BEGIN
    DECLARE v_status INT DEFAULT NULL;
    DECLARE v_doc_type INT DEFAULT 0;
    DECLARE v_version INT DEFAULT 0;
    DECLARE v_new_version INT DEFAULT 0;
    DECLARE v_store_in INT DEFAULT 0;
    DECLARE v_store_out INT DEFAULT 0;
    DECLARE v_doc_date DATETIME DEFAULT NULL;
    DECLARE v_partner INT DEFAULT 0;
    DECLARE v_sum DECIMAL(14, 2) DEFAULT 0;
    DECLARE v_data LONGTEXT DEFAULT NULL;
    DECLARE v_line_count INT DEFAULT 0;

    DECLARE paid_amount DECIMAL(14, 2) DEFAULT 0;
    DECLARE debt_amount DECIMAL(14, 2) DEFAULT 0;
    DECLARE cashbox_id INT DEFAULT 0;
    DECLARE payment_type_id INT DEFAULT 0;
    DECLARE currency_id INT DEFAULT 1;
    DECLARE create_user INT DEFAULT 0;
    DECLARE session_id INT DEFAULT 0;
    DECLARE method_is_cash INT DEFAULT 0;
    DECLARE cash_op_dt DATETIME DEFAULT NULL;
    DECLARE paid_raw LONGTEXT DEFAULT NULL;

    DECLARE p_user_item_id INT;
    DECLARE p_item_id INT;
    DECLARE p_qty_arrived DECIMAL(14, 4);
    DECLARE p_price DECIMAL(14, 2);
    DECLARE p_row_uuid CHAR(36);
    DECLARE done_items INT DEFAULT FALSE;
    DECLARE covered_qty DECIMAL(14, 4) DEFAULT 0;
    DECLARE neg_total INT DEFAULT 0;

    DECLARE curr_item_id INT;
    DECLARE curr_user_item_id INT;
    DECLARE curr_qty_needed DECIMAL(14, 4);
    DECLARE curr_qty_orig DECIMAL(14, 4);
    DECLARE curr_row_id CHAR(36);
    DECLARE take_qty DECIMAL(14, 4);
    DECLARE total_cost DECIMAL(14, 2) DEFAULT 0;
    DECLARE row_cost DECIMAL(14, 2);
    DECLARE unit_price DECIMAL(14, 2) DEFAULT 0;
    DECLARE v_neg_id CHAR(36);
    DECLARE last_input_price DECIMAL(14, 2);

    DECLARE complect_goods INT DEFAULT 0;
    DECLARE complect_stock_id INT DEFAULT 0;
    DECLARE complect_qty DECIMAL(14, 4) DEFAULT 0;
    DECLARE complect_row_id CHAR(36) DEFAULT NULL;

    DECLARE cur_input CURSOR FOR
        SELECT su.f_item_id, su.f_qty, IFNULL(su.f_price, 0), su.f_id
        FROM store_user su
        WHERE su.f_doc = p_doc_uuid
          AND su.f_item_id > 0
          AND su.f_qty >= 0.0001
        ORDER BY su.f_row, su.f_id;

    DECLARE cur_lines CURSOR FOR
        SELECT su.f_item_id, su.f_qty, su.f_id
        FROM store_user su
        WHERE su.f_doc = p_doc_uuid
          AND su.f_item_id > 0
          AND su.f_qty >= 0.0001
        ORDER BY su.f_row, su.f_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done_items = TRUE;

    SET sql_safe_updates = 0;

    IF NOT EXISTS (SELECT 1 FROM store_document WHERE f_id = p_doc_uuid) THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'document_not_found');
    END IF;

    SELECT f_status, f_doc_type, f_version, IFNULL(f_store_in, 0), IFNULL(f_store_out, 0),
           f_doc_date, IFNULL(f_partner, 0), IFNULL(f_sum, 0), f_data
    INTO v_status, v_doc_type, v_version, v_store_in, v_store_out,
         v_doc_date, v_partner, v_sum, v_data
    FROM store_document
    WHERE f_id = p_doc_uuid
        FOR UPDATE;

    IF v_status IS NULL THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'document_not_found');
    END IF;

    IF v_status = 1 THEN
        RETURN JSON_OBJECT('status', 0, 'version', IFNULL(v_version, 0));
    END IF;

    IF v_status <> 0 AND v_status <> 2 THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'invalid_status', 'doc_status', v_status);
    END IF;

    SELECT COUNT(*) INTO v_line_count
    FROM store_user
    WHERE f_doc = p_doc_uuid AND f_item_id > 0 AND f_qty >= 0.0001;
    IF IFNULL(v_line_count, 0) = 0 THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'Empty document');
    END IF;

    SET create_user = IFNULL(CAST(JSON_VALUE(v_data, '$.create_user_id') AS UNSIGNED), 0);
    SET cashbox_id = IFNULL(CAST(JSON_VALUE(v_data, '$.cashbox_id') AS UNSIGNED), 0);
    SET payment_type_id = IFNULL(CAST(JSON_VALUE(v_data, '$.payment_type_id') AS UNSIGNED), 0);
    SET currency_id = IFNULL(CAST(JSON_VALUE(v_data, '$.currency_id') AS UNSIGNED), 1);
    IF IFNULL(currency_id, 0) = 0 THEN SET currency_id = 1; END IF;
    SET paid_raw = JSON_VALUE(v_data, '$.paid_amount');

    IF v_doc_type = 1 THEN
        IF IFNULL(v_store_in, 0) <= 0 THEN
            RETURN JSON_OBJECT('status', 1, 'msg', 'stores_required');
        END IF;
        IF (paid_raw IS NULL OR paid_raw = '') THEN
            SET paid_amount = IF(IFNULL(payment_type_id, 0) > 0 OR IFNULL(cashbox_id, 0) > 0, v_sum, 0);
        ELSE
            SET paid_amount = CAST(paid_raw AS DECIMAL(14, 2));
        END IF;
        IF paid_amount < 0 THEN SET paid_amount = 0; END IF;
        IF paid_amount > v_sum THEN
            RETURN JSON_OBJECT('status', 1, 'msg', 'paid_exceeds_sum');
        END IF;
        SET debt_amount = v_sum - paid_amount;

        IF paid_amount > 0 THEN
            IF IFNULL(payment_type_id, 0) <= 0 THEN
                RETURN JSON_OBJECT('status', 1, 'msg', 'cashbox_required_for_paid');
            END IF;
            SET cashbox_id = payment_type_id;
            SET session_id = IFNULL((SELECT f_id FROM cash_session
                                     WHERE f_state = 1 AND f_cashbox_id = cashbox_id
                                     ORDER BY f_id DESC LIMIT 1), 0);
            SET method_is_cash = IFNULL((SELECT f_is_cash FROM cash_box WHERE f_id = payment_type_id),
                                        IF(payment_type_id = 1, 1, 0));
            SET cash_op_dt = IF(TIME(IFNULL(v_doc_date, NOW())) = '00:00:00',
                                TIMESTAMP(DATE(IFNULL(v_doc_date, NOW())), CURTIME()),
                                v_doc_date);
            INSERT INTO cash_operations (f_cashbox_id, f_session_id, f_order_id, f_user, f_operation_type,
                                         f_datetime, f_credit, f_currency_id, f_affects_float)
            VALUES (cashbox_id, NULLIF(session_id, 0), p_doc_uuid, create_user, 3, cash_op_dt,
                    paid_amount, currency_id, IF(method_is_cash = 1, 1, 0));
            IF method_is_cash = 1 AND IFNULL(session_id, 0) > 0 THEN
                UPDATE cash_session SET f_amount_expected = f_amount_expected - paid_amount WHERE f_id = session_id;
            END IF;
        END IF;
        IF debt_amount > 0 THEN
            IF IFNULL(v_partner, 0) <= 0 THEN
                RETURN JSON_OBJECT('status', 1, 'msg', 'partner_required_for_debt');
            END IF;
            INSERT INTO cash_debts (f_date, f_partner, f_doc_type, f_doc_uuid, f_credit, f_debit, f_currency_id)
            VALUES (v_doc_date, v_partner, 1, p_doc_uuid, debt_amount, 0, currency_id);
        END IF;

        SET done_items = FALSE;
        OPEN cur_input;
        input_loop:
        LOOP
            FETCH cur_input INTO p_user_item_id, p_qty_arrived, p_price, p_row_uuid;
            IF done_items THEN LEAVE input_loop; END IF;

            SELECT IFNULL(NULLIF(f_storeid, 0), f_id) INTO p_item_id FROM c_goods WHERE f_id = p_user_item_id;
            IF IFNULL(p_item_id, 0) = 0 THEN SET p_item_id = p_user_item_id; END IF;
            SET done_items = FALSE;
            SET covered_qty = 0;
            SET neg_total = 0;
            SELECT COUNT(*) INTO neg_total
            FROM store_stock
            WHERE f_item_id = p_item_id AND f_store_id = v_store_in AND f_qty_left < 0;
            SET done_items = FALSE;

            IF neg_total > 0 AND p_qty_arrived > 0 THEN
                SELECT IFNULL(SUM(h.heal_qty), 0) INTO covered_qty
                FROM (SELECT LEAST(hole, p_qty_arrived - (running - hole)) AS heal_qty
                      FROM (SELECT ABS(f_qty_left) AS hole,
                                   SUM(ABS(f_qty_left)) OVER (ORDER BY f_batch_date, f_id ROWS UNBOUNDED PRECEDING) AS running
                            FROM store_stock
                            WHERE f_item_id = p_item_id AND f_store_id = v_store_in AND f_qty_left < 0) holes
                      WHERE running - hole < p_qty_arrived) h;
                SET done_items = FALSE;
                IF covered_qty > p_qty_arrived THEN SET covered_qty = p_qty_arrived; END IF;

                INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_in, f_price, f_total)
                SELECT UUID(), p_doc_uuid, p_row_uuid, h.f_id, v_store_in, p_item_id, h.heal_qty, p_price, h.heal_qty * p_price
                FROM (SELECT f_id, LEAST(hole, p_qty_arrived - (running - hole)) AS heal_qty
                      FROM (SELECT f_id, ABS(f_qty_left) AS hole,
                                   SUM(ABS(f_qty_left)) OVER (ORDER BY f_batch_date, f_id ROWS UNBOUNDED PRECEDING) AS running
                            FROM store_stock
                            WHERE f_item_id = p_item_id AND f_store_id = v_store_in AND f_qty_left < 0) holes
                      WHERE running - hole < p_qty_arrived) h
                WHERE covered_qty > 0;

                UPDATE store_stock ss
                    JOIN (SELECT f_batch_id, SUM(f_qty_in) AS heal_qty
                          FROM store_moves
                          WHERE f_doc = p_doc_uuid AND f_doc_row_id = p_row_uuid
                            AND f_batch_id <> p_row_uuid AND f_qty_in > 0
                          GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
                SET ss.f_qty_in = ss.f_qty_in + sm.heal_qty,
                    ss.f_qty_left = ss.f_qty_left + sm.heal_qty,
                    ss.f_price = p_price;

                SET p_qty_arrived = p_qty_arrived - covered_qty;

                UPDATE store_moves sm
                    JOIN store_moves heal ON heal.f_batch_id = sm.f_batch_id
                     AND heal.f_doc = p_doc_uuid AND heal.f_doc_row_id = p_row_uuid
                     AND heal.f_batch_id <> p_row_uuid AND heal.f_qty_in > 0
                SET sm.f_price = p_price, sm.f_total = sm.f_qty_out * p_price
                WHERE sm.f_qty_out > 0;
            END IF;

            IF p_qty_arrived > 0 THEN
                INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_in, f_price, f_total)
                VALUES (UUID(), p_doc_uuid, p_row_uuid, p_row_uuid, v_store_in, p_item_id, p_qty_arrived, p_price,
                        p_qty_arrived * p_price);
                INSERT INTO store_stock (f_id, f_doc, f_doc_row_id, f_batch_date, f_store_id, f_item_id,
                                         f_qty_in, f_qty_left, f_price)
                VALUES (p_row_uuid, p_doc_uuid, p_row_uuid, v_doc_date, v_store_in, p_item_id,
                        p_qty_arrived, p_qty_arrived, p_price);
            END IF;
        END LOOP;
        CLOSE cur_input;

    ELSEIF v_doc_type = 2 THEN
        IF IFNULL(v_store_out, 0) <= 0 THEN
            RETURN JSON_OBJECT('status', 1, 'msg', 'stores_required');
        END IF;
        SET total_cost = 0;
        SET done_items = FALSE;
        OPEN cur_lines;
        out_loop:
        LOOP
            FETCH cur_lines INTO curr_user_item_id, curr_qty_needed, curr_row_id;
            IF done_items THEN LEAVE out_loop; END IF;

            SELECT IFNULL(NULLIF(f_storeid, 0), f_id) INTO curr_item_id FROM c_goods WHERE f_id = curr_user_item_id;
            IF IFNULL(curr_item_id, 0) = 0 THEN SET curr_item_id = curr_user_item_id; END IF;
            SET done_items = FALSE;

            fifo_out:
            BEGIN
                DECLARE b_done INT DEFAULT FALSE;
                DECLARE b_id CHAR(36);
                DECLARE b_qty_left DECIMAL(14, 4);
                DECLARE b_price DECIMAL(14, 2);
                DECLARE batch_cursor CURSOR FOR
                    SELECT f_id, f_qty_left, f_price FROM store_stock
                    WHERE f_item_id = curr_item_id AND f_store_id = v_store_out AND f_qty_left > 0
                    ORDER BY f_batch_date ASC;
                DECLARE CONTINUE HANDLER FOR NOT FOUND SET b_done = TRUE;
                OPEN batch_cursor;
                batch_loop:
                LOOP
                    FETCH batch_cursor INTO b_id, b_qty_left, b_price;
                    IF b_done OR curr_qty_needed <= 0 THEN LEAVE batch_loop; END IF;
                    SET take_qty = LEAST(curr_qty_needed, b_qty_left);
                    UPDATE store_stock SET f_qty_left = f_qty_left - take_qty WHERE f_id = b_id;
                    INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_out, f_price, f_total)
                    VALUES (UUID(), p_doc_uuid, curr_row_id, b_id, v_store_out, curr_item_id, take_qty, b_price, take_qty * b_price);
                    SET curr_qty_needed = curr_qty_needed - take_qty;
                    SET total_cost = total_cost + (take_qty * b_price);
                END LOOP;
                CLOSE batch_cursor;
            END fifo_out;
            SET done_items = FALSE;

            IF curr_qty_needed > 0 THEN
                SET v_neg_id = UUID();
                SELECT IFNULL(f_lastinputprice, 0) INTO last_input_price FROM c_goods WHERE f_id = curr_item_id;
                INSERT INTO store_stock (f_id, f_doc, f_doc_row_id, f_batch_date, f_store_id, f_item_id, f_qty_in, f_qty_left, f_price)
                VALUES (v_neg_id, p_doc_uuid, curr_row_id, v_doc_date, v_store_out, curr_item_id, 0, -curr_qty_needed, last_input_price);
                INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_out, f_price, f_total)
                VALUES (UUID(), p_doc_uuid, curr_row_id, v_neg_id, v_store_out, curr_item_id, curr_qty_needed,
                        last_input_price, curr_qty_needed * last_input_price);
                SET total_cost = total_cost + (curr_qty_needed * last_input_price);
            END IF;
        END LOOP;
        CLOSE cur_lines;

        UPDATE store_user su
            JOIN (SELECT f_doc_row_id, SUM(f_total) AS row_total, SUM(f_qty_out) AS row_qty
                  FROM store_moves WHERE f_doc = p_doc_uuid GROUP BY f_doc_row_id) sm
            ON su.f_id = sm.f_doc_row_id
        SET su.f_price = sm.row_total / NULLIF(sm.row_qty, 0), su.f_total = sm.row_total
        WHERE su.f_doc = p_doc_uuid;
        UPDATE store_document SET f_sum = total_cost WHERE f_id = p_doc_uuid;

    ELSEIF v_doc_type = 3 THEN
        IF IFNULL(v_store_out, 0) <= 0 OR IFNULL(v_store_in, 0) <= 0 THEN
            RETURN JSON_OBJECT('status', 4, 'msg', 'stores_required');
        END IF;
        IF v_store_out = v_store_in THEN
            RETURN JSON_OBJECT('status', 5, 'msg', 'stores_must_differ');
        END IF;
        SET total_cost = 0;
        SET done_items = FALSE;
        OPEN cur_lines;
        move_loop:
        LOOP
            FETCH cur_lines INTO curr_user_item_id, curr_qty_needed, curr_row_id;
            IF done_items THEN LEAVE move_loop; END IF;

            SELECT IFNULL(NULLIF(f_storeid, 0), f_id) INTO curr_item_id FROM c_goods WHERE f_id = curr_user_item_id;
            IF IFNULL(curr_item_id, 0) = 0 THEN SET curr_item_id = curr_user_item_id; END IF;
            SET done_items = FALSE;
            SET curr_qty_orig = curr_qty_needed;
            SET row_cost = 0;

            fifo_move:
            BEGIN
                DECLARE b_done INT DEFAULT FALSE;
                DECLARE b_id CHAR(36);
                DECLARE b_qty_left DECIMAL(14, 4);
                DECLARE b_price DECIMAL(14, 2);
                DECLARE batch_cursor CURSOR FOR
                    SELECT f_id, f_qty_left, f_price FROM store_stock
                    WHERE f_item_id = curr_item_id AND f_store_id = v_store_out AND f_qty_left > 0
                    ORDER BY f_batch_date ASC;
                DECLARE CONTINUE HANDLER FOR NOT FOUND SET b_done = TRUE;
                OPEN batch_cursor;
                batch_loop:
                LOOP
                    FETCH batch_cursor INTO b_id, b_qty_left, b_price;
                    IF b_done OR curr_qty_needed <= 0 THEN LEAVE batch_loop; END IF;
                    SET take_qty = LEAST(curr_qty_needed, b_qty_left);
                    UPDATE store_stock SET f_qty_left = f_qty_left - take_qty WHERE f_id = b_id;
                    INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_out, f_price, f_total)
                    VALUES (UUID(), p_doc_uuid, curr_row_id, b_id, v_store_out, curr_item_id, take_qty, b_price, take_qty * b_price);
                    SET curr_qty_needed = curr_qty_needed - take_qty;
                    SET row_cost = row_cost + (take_qty * b_price);
                END LOOP;
                CLOSE batch_cursor;
            END fifo_move;
            SET done_items = FALSE;

            IF curr_qty_needed > 0 THEN
                RETURN JSON_OBJECT('status', 6, 'msg', 'insufficient_stock', 'item_id', curr_user_item_id, 'shortage', curr_qty_needed);
            END IF;

            SET unit_price = CASE WHEN curr_qty_orig > 0 THEN row_cost / curr_qty_orig ELSE 0 END;
            SET p_qty_arrived = curr_qty_orig;
            SET total_cost = total_cost + row_cost;
            UPDATE store_user SET f_price = unit_price, f_total = row_cost
            WHERE f_id = curr_row_id AND f_doc = p_doc_uuid;

            neg_move:
            BEGIN
                DECLARE done_neg INT DEFAULT FALSE;
                DECLARE neg_id CHAR(36);
                DECLARE neg_qty_abs DECIMAL(14, 4);
                DECLARE cur_neg CURSOR FOR
                    SELECT f_id, ABS(f_qty_left) FROM store_stock
                    WHERE f_item_id = curr_item_id AND f_store_id = v_store_in AND f_qty_left < 0
                    ORDER BY f_batch_date ASC;
                DECLARE CONTINUE HANDLER FOR NOT FOUND SET done_neg = TRUE;
                OPEN cur_neg;
                neg_loop:
                LOOP
                    FETCH cur_neg INTO neg_id, neg_qty_abs;
                    IF done_neg OR p_qty_arrived <= 0 THEN LEAVE neg_loop; END IF;
                    SET neg_qty_abs = CASE WHEN p_qty_arrived >= neg_qty_abs THEN neg_qty_abs ELSE p_qty_arrived END;
                    INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_in, f_price, f_total)
                    VALUES (UUID(), p_doc_uuid, curr_row_id, neg_id, v_store_in, curr_item_id, neg_qty_abs, unit_price, neg_qty_abs * unit_price);
                    UPDATE store_stock
                    SET f_qty_in = f_qty_in + neg_qty_abs, f_qty_left = f_qty_left + neg_qty_abs,
                        f_price = unit_price, f_doc = p_doc_uuid, f_doc_row_id = curr_row_id
                    WHERE f_id = neg_id;
                    UPDATE store_moves SET f_price = unit_price, f_total = f_qty_out * unit_price WHERE f_batch_id = neg_id;
                    SET p_qty_arrived = p_qty_arrived - neg_qty_abs;
                END LOOP;
                CLOSE cur_neg;
            END neg_move;

            IF p_qty_arrived > 0 THEN
                INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_in, f_price, f_total)
                VALUES (UUID(), p_doc_uuid, curr_row_id, curr_row_id, v_store_in, curr_item_id, p_qty_arrived, unit_price, p_qty_arrived * unit_price);
                INSERT INTO store_stock (f_id, f_doc, f_doc_row_id, f_batch_date, f_store_id, f_item_id, f_qty_in, f_qty_left, f_price)
                VALUES (curr_row_id, p_doc_uuid, curr_row_id, v_doc_date, v_store_in, curr_item_id, p_qty_arrived, p_qty_arrived, unit_price);
            END IF;
        END LOOP;
        CLOSE cur_lines;
        UPDATE store_document SET f_sum = total_cost WHERE f_id = p_doc_uuid;

    ELSEIF v_doc_type = 4 THEN
        IF IFNULL(v_store_out, 0) <= 0 OR IFNULL(v_store_in, 0) <= 0 THEN
            RETURN JSON_OBJECT('status', 4, 'msg', 'stores_required');
        END IF;
        SET complect_goods = IFNULL(CAST(JSON_VALUE(v_data, '$.complect_goods') AS UNSIGNED), 0);
        SET complect_qty = IFNULL(CAST(JSON_VALUE(v_data, '$.complect_qty') AS DECIMAL(14, 4)), 0);
        SET complect_row_id = JSON_VALUE(v_data, '$.complect_row_id');
        IF IFNULL(complect_goods, 0) <= 0 OR complect_qty < 0.0001 THEN
            RETURN JSON_OBJECT('status', 1, 'msg', 'Complectation goods and qty required');
        END IF;
        IF IFNULL(complect_row_id, '') = '' THEN SET complect_row_id = UUID(); END IF;
        SELECT IFNULL(NULLIF(f_storeid, 0), f_id) INTO complect_stock_id FROM c_goods WHERE f_id = complect_goods;
        IF IFNULL(complect_stock_id, 0) = 0 THEN SET complect_stock_id = complect_goods; END IF;

        SET total_cost = 0;
        SET done_items = FALSE;
        OPEN cur_lines;
        complect_loop:
        LOOP
            FETCH cur_lines INTO curr_user_item_id, curr_qty_needed, curr_row_id;
            IF done_items THEN LEAVE complect_loop; END IF;

            SELECT IFNULL(NULLIF(f_storeid, 0), f_id) INTO curr_item_id FROM c_goods WHERE f_id = curr_user_item_id;
            IF IFNULL(curr_item_id, 0) = 0 THEN SET curr_item_id = curr_user_item_id; END IF;
            SET done_items = FALSE;

            fifo_c:
            BEGIN
                DECLARE b_done INT DEFAULT FALSE;
                DECLARE b_id CHAR(36);
                DECLARE b_qty_left DECIMAL(14, 4);
                DECLARE b_price DECIMAL(14, 2);
                DECLARE batch_cursor CURSOR FOR
                    SELECT f_id, f_qty_left, f_price FROM store_stock
                    WHERE f_item_id = curr_item_id AND f_store_id = v_store_out AND f_qty_left > 0
                    ORDER BY f_batch_date ASC;
                DECLARE CONTINUE HANDLER FOR NOT FOUND SET b_done = TRUE;
                OPEN batch_cursor;
                batch_loop:
                LOOP
                    FETCH batch_cursor INTO b_id, b_qty_left, b_price;
                    IF b_done OR curr_qty_needed <= 0 THEN LEAVE batch_loop; END IF;
                    SET take_qty = LEAST(curr_qty_needed, b_qty_left);
                    UPDATE store_stock SET f_qty_left = f_qty_left - take_qty WHERE f_id = b_id;
                    INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_out, f_price, f_total)
                    VALUES (UUID(), p_doc_uuid, curr_row_id, b_id, v_store_out, curr_item_id, take_qty, b_price, take_qty * b_price);
                    SET curr_qty_needed = curr_qty_needed - take_qty;
                    SET total_cost = total_cost + (take_qty * b_price);
                END LOOP;
                CLOSE batch_cursor;
            END fifo_c;
            SET done_items = FALSE;

            IF curr_qty_needed > 0 THEN
                RETURN JSON_OBJECT('status', 6, 'msg', 'insufficient_stock', 'item_id', curr_user_item_id, 'shortage', curr_qty_needed);
            END IF;
        END LOOP;
        CLOSE cur_lines;

        UPDATE store_user su
            JOIN (SELECT f_doc_row_id, SUM(f_total) AS row_total, SUM(f_qty_out) AS row_qty
                  FROM store_moves WHERE f_doc = p_doc_uuid AND f_qty_out > 0 GROUP BY f_doc_row_id) sm
            ON su.f_id = sm.f_doc_row_id
        SET su.f_price = sm.row_total / NULLIF(sm.row_qty, 0), su.f_total = sm.row_total
        WHERE su.f_doc = p_doc_uuid;

        SET unit_price = CASE WHEN complect_qty > 0 THEN total_cost / complect_qty ELSE 0 END;
        SET p_qty_arrived = complect_qty;

        neg_c:
        BEGIN
            DECLARE done_neg INT DEFAULT FALSE;
            DECLARE neg_id CHAR(36);
            DECLARE neg_qty_abs DECIMAL(14, 4);
            DECLARE cur_neg CURSOR FOR
                SELECT f_id, ABS(f_qty_left) FROM store_stock
                WHERE f_item_id = complect_stock_id AND f_store_id = v_store_in AND f_qty_left < 0
                ORDER BY f_batch_date ASC;
            DECLARE CONTINUE HANDLER FOR NOT FOUND SET done_neg = TRUE;
            OPEN cur_neg;
            neg_loop:
            LOOP
                FETCH cur_neg INTO neg_id, neg_qty_abs;
                IF done_neg OR p_qty_arrived <= 0 THEN LEAVE neg_loop; END IF;
                SET neg_qty_abs = CASE WHEN p_qty_arrived >= neg_qty_abs THEN neg_qty_abs ELSE p_qty_arrived END;
                INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_in, f_price, f_total)
                VALUES (UUID(), p_doc_uuid, complect_row_id, neg_id, v_store_in, complect_stock_id, neg_qty_abs, unit_price, neg_qty_abs * unit_price);
                UPDATE store_stock
                SET f_qty_in = f_qty_in + neg_qty_abs, f_qty_left = f_qty_left + neg_qty_abs,
                    f_price = unit_price, f_doc = p_doc_uuid, f_doc_row_id = complect_row_id
                WHERE f_id = neg_id;
                UPDATE store_moves SET f_price = unit_price, f_total = f_qty_out * unit_price WHERE f_batch_id = neg_id;
                SET p_qty_arrived = p_qty_arrived - neg_qty_abs;
            END LOOP;
            CLOSE cur_neg;
        END neg_c;

        IF p_qty_arrived > 0 THEN
            INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_in, f_price, f_total)
            VALUES (UUID(), p_doc_uuid, complect_row_id, complect_row_id, v_store_in, complect_stock_id, p_qty_arrived, unit_price, p_qty_arrived * unit_price);
            INSERT INTO store_stock (f_id, f_doc, f_doc_row_id, f_batch_date, f_store_id, f_item_id, f_qty_in, f_qty_left, f_price)
            VALUES (complect_row_id, p_doc_uuid, complect_row_id, v_doc_date, v_store_in, complect_stock_id, p_qty_arrived, p_qty_arrived, unit_price);
        END IF;
        UPDATE store_document SET f_sum = total_cost WHERE f_id = p_doc_uuid;

    ELSE
        RETURN JSON_OBJECT('status', 1, 'msg', 'unknown_doc_type', 'doc_type', v_doc_type);
    END IF;

    SET v_new_version = IFNULL(v_version, 0) + 1;
    UPDATE store_document SET f_status = 1, f_version = v_new_version WHERE f_id = p_doc_uuid;

    RETURN JSON_OBJECT('status', 0, 'version', v_new_version, 'paid_amount', paid_amount);
END$$
DELIMITER ;