-- 258: f_login_window → INT (TINYINT ломал PHP→JSON→Qt, mysqli type 1).
ALTER TABLE s_user MODIFY COLUMN f_login_window INT NOT NULL DEFAULT 0;

UPDATE s_app SET f_version = '258' WHERE LOWER(f_app) = 'db';
