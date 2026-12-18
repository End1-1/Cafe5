<?php
# © 2026 , Kudryashov Vasili
# Created: 2026-11-18 00:40:00

# Миграции схемы: engine/v2/worker/db/256.sql … дальше.
# Текущий файл накопления — 274.sql (пока не попросили сменить номер).
# dbMigrationApplyUpTo() — только руками: когда нужен апгрейд у клиентов. Агент не трогает.
# Файлы с большим номером можно копировать на сервер: они не выполняются.
# Версии ниже 255 подтягиваются вручную. Ошибка — строка, логин не пускает.

function dbMigrationManualCeiling(): int
{
    return 255;
}

function dbMigrationApplyUpTo(): int
{
    return 273;
}

function ensureDbMigrations(): ?string
{
    global $appName;

    if (($appName ?? '') !== 'officen') {
        return null;
    }

    $ownConnection = false;
    $locked = false;
    $db = null;

    try {
        [$db, $ownConnection] = dbMigrationConnection();
        $files = dbMigrationFiles();
        $target = dbMigrationApplyUpTo();
        $current = dbMigrationCurrent($db);
        if ($current < dbMigrationManualCeiling() || $current >= $target) {
            return null;
        }

        $lockResult = dbMigrationQuery($db, "SELECT GET_LOCK('picasso_db_migrate', 30)");
        $locked = (int)$lockResult->fetch_row()[0] === 1;
        $lockResult->free();
        if (!$locked) {
            return 'Обновление базы уже выполняется. Повторите вход через полминуты.';
        }

        $current = dbMigrationCurrent($db);
        if ($current < dbMigrationManualCeiling() || $current >= $target) {
            return null;
        }

        while ($current < $target) {
            $version = $current + 1;
            if (!isset($files[$version])) {
                return "База на версии $current. Нет файла {$version}.sql в " . __DIR__ . '/db';
            }
            if (dbMigrationFileIsDraft($files[$version])) {
                return "Миграция $version помечена как draft и не выполнена.";
            }

            $errors = applyDbMigrationFile($db, $files[$version]);
            if ($errors !== []) {
                return 'Миграция ' . $version . ' не выполнена: ' . implode(' | ', array_slice($errors, 0, 5));
            }

            $value = (string)$version;
            $stmt = $db->prepare("UPDATE s_app SET f_version = ? WHERE LOWER(f_app) = 'db'");
            if (!$stmt) {
                return "Не удалось записать версию $version: " . $db->error;
            }
            $stmt->bind_param('s', $value);
            $ok = $stmt->execute();
            $stmt->close();
            if (!$ok) {
                return "Не удалось записать версию $version: " . $db->error;
            }
            if (dbMigrationCurrent($db) !== $version) {
                return "Миграция $version выполнена, но s_app.f_version не изменилась.";
            }
            $current = $version;
        }

        return null;
    } catch (Throwable $e) {
        error_log('db migration: ' . $e->getMessage());
        return 'Обновление базы не выполнено: ' . $e->getMessage();
    } finally {
        if ($locked && $db instanceof mysqli) {
            $release = $db->query("SELECT RELEASE_LOCK('picasso_db_migrate')");
            if ($release instanceof mysqli_result) {
                $release->free();
            }
        }
        if ($ownConnection && $db instanceof mysqli) {
            $db->close();
        }
    }
}

function dbMigrationConnection(): array
{
    global $db, $dbhost, $dbname, $dbuser, $dbpass;

    if ($db instanceof mysqli && $db->connect_errno === 0) {
        return [$db, false];
    }

    $mysqli = new mysqli($dbhost, $dbuser, $dbpass, $dbname);
    if ($mysqli->connect_errno) {
        throw new RuntimeException($mysqli->connect_error);
    }
    if (!$mysqli->set_charset('utf8mb4')) {
        throw new RuntimeException($mysqli->error);
    }

    return [$mysqli, true];
}

function dbMigrationQuery(mysqli $db, string $sql): mysqli_result
{
    $result = $db->query($sql);
    if (!$result instanceof mysqli_result) {
        throw new RuntimeException($db->error !== '' ? $db->error : $sql);
    }

    return $result;
}

function dbMigrationCurrent(mysqli $db): int
{
    $result = dbMigrationQuery($db, "SELECT f_version FROM s_app WHERE LOWER(f_app) = 'db' LIMIT 1");
    $row = $result->fetch_assoc();
    $result->free();
    if (!$row) {
        return 0;
    }

    return (int)$row['f_version'];
}

function dbMigrationFiles(): array
{
    $files = glob(__DIR__ . '/db/*.sql') ?: [];
    $byVersion = [];
    foreach ($files as $path) {
        if (!preg_match('/^(\d+)\.sql$/', basename($path), $match)) {
            continue;
        }
        $version = (int)$match[1];
        if ($version < 256) {
            continue;
        }
        $byVersion[$version] = $path;
    }
    ksort($byVersion, SORT_NUMERIC);

    return $byVersion;
}

function dbMigrationFileIsDraft(string $path): bool
{
    $lines = file($path, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    if (!$lines) {
        return true;
    }

    return strpos(trim($lines[0]), '-- draft') === 0;
}

function applyDbMigrationFile(mysqli $db, string $path): array
{
    $sql = file_get_contents($path);
    if ($sql === false) {
        return [basename($path) . ': cannot read file'];
    }

    // Strip -- / /* */ comments, then split on ';' outside quoted strings
    // (COMMENT '…;…' must stay one statement).
    $sql = dbMigrationStripComments($sql);

    $errors = [];
    foreach (dbMigrationSplitStatements($sql) as $statement) {
        $statement = trim($statement);
        if ($statement === '') {
            continue;
        }
        $result = $db->query($statement);
        if ($result === false) {
            $errors[] = basename($path) . ': ' . $db->error;
            break;
        }
        if ($result instanceof mysqli_result) {
            $result->free();
        }
    }

    return $errors;
}

/** Split SQL on ';' that are not inside single/double-quoted string literals. */
function dbMigrationSplitStatements(string $sql): array
{
    $statements = [];
    $buf = '';
    $len = strlen($sql);
    $quote = null;

    for ($i = 0; $i < $len; $i++) {
        $ch = $sql[$i];
        if ($quote !== null) {
            $buf .= $ch;
            if ($ch === '\\' && $i + 1 < $len) {
                $buf .= $sql[++$i];
                continue;
            }
            if ($ch === $quote) {
                // SQL '' / "" escape inside the same quote style
                if ($i + 1 < $len && $sql[$i + 1] === $quote) {
                    $buf .= $sql[++$i];
                    continue;
                }
                $quote = null;
            }
            continue;
        }
        if ($ch === '\'' || $ch === '"') {
            $quote = $ch;
            $buf .= $ch;
            continue;
        }
        if ($ch === ';') {
            $statements[] = $buf;
            $buf = '';
            continue;
        }
        $buf .= $ch;
    }
    if (trim($buf) !== '') {
        $statements[] = $buf;
    }

    return $statements;
}

function dbMigrationStripComments(string $sql): string
{
    $sql = preg_replace('/\/\*.*?\*\//s', '', $sql) ?? $sql;
    $sql = preg_replace('/^\s*--.*$/m', '', $sql) ?? $sql;

    return $sql;
}

function dbMigrationStatementIsBlank(string $sql): bool
{
    return trim(dbMigrationStripComments($sql)) === '';
}
