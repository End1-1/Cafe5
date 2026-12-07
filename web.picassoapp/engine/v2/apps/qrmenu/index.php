<?php
# QR menu guest API — static bearer from qrmenu.cnf.php

require_once __DIR__ . "/../../worker/db.php";

abstract class QrmenuAuth extends Db
{
    public function auth()
    {
        global $bearerToken, $qrmenu_api_token;
        $this->loadQrConfig();
        $expected = trim((string)($qrmenu_api_token ?? ""));
        $presented = trim((string)($bearerToken ?? ""));
        if ($expected === "" || $presented === "") {
            return false;
        }
        return hash_equals($expected, $presented);
    }

    protected function loadQrConfig(): void
    {
        static $loaded = false;
        if ($loaded) {
            return;
        }
        $path = __DIR__ . "/../../../qrmenu.cnf.php";
        if (is_file($path)) {
            require $path;
            // Included file locals must be promoted — require from a method is not global scope.
            $GLOBALS["qrmenu_api_token"] = $qrmenu_api_token ?? ($GLOBALS["qrmenu_api_token"] ?? "");
            $GLOBALS["qrmenu_media_url"] = $qrmenu_media_url ?? ($GLOBALS["qrmenu_media_url"] ?? "/media/qrmenu");
        }
        $loaded = true;
    }

    protected function mediaBase(): string
    {
        global $qrmenu_media_url;
        $this->loadQrConfig();
        $base = trim((string)($qrmenu_media_url ?? "/media/qrmenu"));
        return rtrim($base, "/");
    }

    protected function absoluteMediaUrl(?string $path): string
    {
        $path = trim((string)$path);
        if ($path === "") {
            return "";
        }
        if (preg_match('#^https?://#i', $path) || str_starts_with($path, "/")) {
            return $path;
        }
        return $this->mediaBase() . "/" . ltrim($path, "/");
    }
}
