<?php
# © 2026 , Kudryashov Vasili
# Created: 2026-11-18 00:05:00

# Версия процедур и функций.
# Менять storedRoutinesVersion() только когда это явно попросили.
# Вход FrontDesk пересоздаёт процедуры, если строки s_app (f_app = 'sp') нет
# или f_version меньше этого числа. Иначе ничего не делает.

function storedRoutinesVersion(): int
{
    return 6;
}

function ensureStoredRoutines(): ?string
{
    global $appName;

    if (($appName ?? '') !== 'officen') {
        return null;
    }

    $ownConnection = false;
    $locked = false;
    $db = null;

    try {
        [$db, $ownConnection] = storedRoutinesConnection();
        $version = storedRoutinesVersion();
        if (!storedRoutinesNeedReload($db, $version)) {
            return null;
        }

        $lockResult = storedRoutinesQuery($db, "SELECT GET_LOCK('picasso_sp_routines', 30)");
        $locked = (int)$lockResult->fetch_row()[0] === 1;
        $lockResult->free();
        if (!$locked) {
            return 'Обновление процедур уже выполняется. Повторите вход через полминуты.';
        }

        if (!storedRoutinesNeedReload($db, $version)) {
            return null;
        }

        $errors = reloadStoredRoutines($db);
        if ($errors !== []) {
            return 'Процедуры не обновлены: ' . implode(' | ', array_slice($errors, 0, 5));
        }

        $value = (string)$version;
        $exists = storedRoutinesQuery(
            $db,
            "SELECT f_app FROM s_app WHERE LOWER(f_app) = 'sp' LIMIT 1"
        );
        $row = $exists->fetch_assoc();
        $exists->free();
        if (!$row) {
            $stmt = $db->prepare("INSERT INTO s_app (f_app, f_version) VALUES ('sp', ?)");
        } else {
            $stmt = $db->prepare("UPDATE s_app SET f_version = ? WHERE LOWER(f_app) = 'sp'");
        }
        if (!$stmt) {
            return 'Не удалось записать версию процедур: ' . $db->error;
        }
        $stmt->bind_param('s', $value);
        $ok = $stmt->execute();
        $stmt->close();
        if (!$ok) {
            return 'Не удалось записать версию процедур: ' . $db->error;
        }

        $state = storedRoutinesState($db);
        if (!$state['exists'] || $state['version'] < $version) {
            return 'Процедуры выполнены, но строка s_app для f_app = sp не записана.';
        }

        return null;
    } catch (Throwable $e) {
        error_log('stored routines: ' . $e->getMessage());
        return 'Обновление процедур не выполнено: ' . $e->getMessage();
    } finally {
        if ($locked && $db instanceof mysqli) {
            $release = $db->query("SELECT RELEASE_LOCK('picasso_sp_routines')");
            if ($release instanceof mysqli_result) {
                $release->free();
            }
        }
        if ($ownConnection && $db instanceof mysqli) {
            $db->close();
        }
    }
}

function storedRoutinesNeedReload(mysqli $db, int $version): bool
{
    $state = storedRoutinesState($db);

    return !$state['exists'] || $state['version'] < $version;
}

function storedRoutinesState(mysqli $db): array
{
    $result = storedRoutinesQuery($db, "SELECT f_version FROM s_app WHERE LOWER(f_app) = 'sp' LIMIT 1");
    $row = $result->fetch_assoc();
    $result->free();
    if (!$row) {
        return ['exists' => false, 'version' => 0];
    }

    return ['exists' => true, 'version' => (int)$row['f_version']];
}

function storedRoutinesConnection(): array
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

function storedRoutinesQuery(mysqli $db, string $sql): mysqli_result
{
    $result = $db->query($sql);
    if (!$result instanceof mysqli_result) {
        throw new RuntimeException($db->error !== '' ? $db->error : $sql);
    }

    return $result;
}

function reloadStoredRoutines(mysqli $db): array
{
    $errors = [];
    foreach (storedRoutineFiles() as $path) {
        if (storedRoutineFileIsDraft($path)) {
            continue;
        }

        $sql = file_get_contents($path);
        if ($sql === false) {
            $errors[] = basename($path) . ': cannot read file';
            continue;
        }

        foreach (storedRoutineStatements($sql) as $statement) {
            $result = $db->query($statement);
            if ($result === false) {
                $errors[] = basename($path) . ': ' . $db->error;
                continue;
            }
            if ($result instanceof mysqli_result) {
                $result->free();
            }
        }
    }

    return $errors;
}

function storedRoutineFiles(): array
{
    $files = glob(__DIR__ . '/sp/*.sql') ?: [];
    $files = array_values(array_filter($files, static function (string $path): bool {
        // Skip scratch/verify scripts: _name.sql
        return strpos(basename($path), '_') !== 0;
    }));
    sort($files, SORT_STRING);

    return $files;
}

function storedRoutineFileIsDraft(string $path): bool
{
    $lines = file($path, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    if (!$lines) {
        return true;
    }

    return strpos(trim($lines[0]), '-- draft') === 0;
}

function storedRoutineStatements(string $sql): array
{
    $sql = preg_replace('/^delimiter\s+\$\$/mi', '', $sql);
    $sql = preg_replace('/^delimiter\s+;/mi', '', $sql);
    $sql = str_replace('DELIMITER $$', '', $sql);
    $sql = str_replace('DELIMITER ;', '', $sql);

    $statements = [];
    foreach (explode('$$', $sql) as $chunk) {
        foreach (storedRoutineChunkStatements($chunk) as $statement) {
            $statements[] = $statement;
        }
    }

    return $statements;
}

function storedRoutineChunkStatements(string $chunk): array
{
    $chunk = trim($chunk);
    if ($chunk === '') {
        return [];
    }

    $statements = [];
    while (preg_match('/^(DROP\s+(?:FUNCTION|PROCEDURE)\s+.+?;)\s*/is', $chunk, $match)) {
        $statements[] = trim($match[1]);
        $chunk = trim(substr($chunk, strlen($match[0])));
    }
    if ($chunk !== '') {
        $statements[] = $chunk;
    }

    return $statements;
}
