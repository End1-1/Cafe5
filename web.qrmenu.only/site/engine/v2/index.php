<?php
# © 2025 , Kudryashov Vasili
# Created: 2025-05-25 13:31:11
# Last Modified: 2026-03-28 11:47:17

$allowedOrigins = [
    'http://localhost:5173',
    'http://localhost:5180',
    'http://localhost:3000',
    'https://www.ararix.com',
    'https://ararix.com',
];

$origin = $_SERVER['HTTP_ORIGIN'] ?? '';
$isPublicOrderStatus = (bool)preg_match('#/ararix/order-status/#i', $_SERVER['REQUEST_URI'] ?? '');
$isPartnerOrderTracking = (bool)preg_match('#/ararix/order-tracking/#i', $_SERVER['REQUEST_URI'] ?? '');
$isPartnerMenu = (bool)preg_match('#/ararix/menu/#i', $_SERVER['REQUEST_URI'] ?? '');
$isPartnerGuestOrder = (bool)preg_match('#/ararix/order/#i', $_SERVER['REQUEST_URI'] ?? '');
$isPartnerGuestSession = (bool)preg_match('#/ararix/session/#i', $_SERVER['REQUEST_URI'] ?? '');
$isPartnerGuestBill = (bool)preg_match('#/ararix/bill/#i', $_SERVER['REQUEST_URI'] ?? '');
$isPartnerGuestTable = (bool)preg_match('#/ararix/table/#i', $_SERVER['REQUEST_URI'] ?? '');
$isPartnerGuestApi = $isPartnerMenu || $isPartnerGuestOrder || $isPartnerGuestSession || $isPartnerGuestBill || $isPartnerGuestTable;
$isQrMenuApi = (bool)preg_match('#/qrmenu/#i', $_SERVER['REQUEST_URI'] ?? '');
$isStoreWebApi = (bool)preg_match('#/store/#i', $_SERVER['REQUEST_URI'] ?? '');

if ($isPublicOrderStatus || $isPartnerGuestApi || $isQrMenuApi || $isStoreWebApi) {
    // Browser SPAs (guest / qrmenu / store web) call this API cross-origin; session or booklet is the gate.
    if ($origin !== '') {
        header('Access-Control-Allow-Origin: ' . $origin);
    } else {
        header('Access-Control-Allow-Origin: *');
    }
    header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Application-Name, X-Application-Version, Accept-Language');
    header('Access-Control-Max-Age: 86400');
    if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
        http_response_code(204);
        exit;
    }
} elseif (in_array($origin, $allowedOrigins, true)) {
    header('Access-Control-Allow-Origin: ' . $origin);
    header('Access-Control-Allow-Credentials: true');
    header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Application-Name, X-Application-Version, Accept-Language');
    if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
        http_response_code(204);
        exit;
    }
}

const DEBUG = true;
define("LANG", "hy");

error_reporting(E_ALL);
ini_set("display_errors", "On");
ini_set("memory_limit", "4512M");
date_default_timezone_set("Asia/Yerevan");
setlocale(LC_NUMERIC, 'C');
setlocale(LC_CTYPE, 'C.UTF-8');

if (!$isPublicOrderStatus && !$isPartnerOrderTracking && !$isPartnerGuestApi && !$isQrMenuApi) {
    require_once __DIR__ . "/check-app.php";
}
require_once __DIR__ . "/../cnf.php";
require_once __DIR__ . "/worker/die-with-code.php";
require_once __DIR__ . "/worker/validate.php";
require_once __DIR__ . "/worker/translator.php";

# Get bearer token from Authorization header
$bearerToken = "";
if (isset($_SERVER['HTTP_AUTHORIZATION'])) {

    $authHeader = $_SERVER['HTTP_AUTHORIZATION'];
} elseif (function_exists('getallheaders')) {

    $headers = getallheaders();
    $authHeader = $headers['Authorization'] ?? $headers['authorization'] ?? null;
}

if (isset($authHeader) && preg_match('/Bearer\s(\S+)/i', $authHeader, $matches)) {
    $bearerToken = $matches[1];
}

# Set all warnings to be treated as errors
function stacktrace_error_handler($errno, $message, $file, $line)
{
    if ($errno === E_WARNING) {
        debug_print_backtrace();
    }
    return false;
}
set_error_handler("stacktrace_error_handler");
# Correct error generation
register_shutdown_function(function () {
    $error = error_get_last();
    if ($error !== null && in_array($error['type'], [E_ERROR, E_PARSE, E_CORE_ERROR, E_COMPILE_ERROR])) {
        if (!headers_sent()) {
            http_response_code(500);
            header('Content-Type: text/plain'); // или application/json
        }
        echo "Fatal error: {$error['message']} in {$error['file']} on line {$error['line']}";
    }
});

function toPascalCase($str)
{
    return str_replace(' ', '', ucwords(str_replace(['-', '_'], ' ', $str)));
}

$requestUri = parse_url($_SERVER['REQUEST_URI'] ?? '', PHP_URL_PATH);
if (!is_string($requestUri) || $requestUri === '') {
    $requestUri = '/';
}
$requestUri = preg_replace('#/+#', '/', $requestUri);

$pathInfo = $_SERVER['PATH_INFO'] ?? '';
if (!is_string($pathInfo)) {
    $pathInfo = '';
}
$pathInfo = preg_replace('#/+#', '/', $pathInfo);

/**
 * Resolve /app/controller/action from URI.
 * Prefer an explicit .../v2/app/controller/action match so double-slash hosts,
 * odd SCRIPT_NAME, and proxies that rewrite authority do not break routing.
 */
$pathArray = [];
if (preg_match('#(?:^|/)(?:engine/)?v2/([^/]+)/([^/]+)/([^/]+)/?$#i', $requestUri, $m)) {
    $pathArray = [$m[1], $m[2], $m[3]];
} elseif ($pathInfo !== '' && preg_match('#^/([^/]+)/([^/]+)/([^/]+)/?$#', $pathInfo, $m)) {
    $pathArray = [$m[1], $m[2], $m[3]];
} else {
    $scriptName = $_SERVER['SCRIPT_NAME'] ?? '';
    $basePath = dirname(is_string($scriptName) ? $scriptName : '');
    if ($basePath === '\\' || $basePath === '.') {
        $basePath = '/';
    }
    $path = $requestUri;
    if ($basePath !== '/' && str_starts_with($requestUri, $basePath)) {
        $path = substr($requestUri, strlen($basePath));
    }
    $pathArray = explode('/', $path);
    $pathArray = array_values(array_filter($pathArray, static fn($s) => $s !== ''));
}

if (count($pathArray) < 3) {
    dieWithCode("Invalid request path. Expected format: /app/controller/action");
}

$includeFileName = __DIR__ . "/apps/" . $pathArray[0] . "/" . $pathArray[1] . ".php";
if (!file_exists($includeFileName)) {
    dieWithCode("File not found: apps/{$pathArray[0]}/{$pathArray[1]}", 404);
}

$remote_host = $_SERVER['HTTP_X_APPLICATION_HOST'] ?? "host-undefined";
require_once $includeFileName;
$controllerName = toPascalCase($pathArray[1]);
if (($pathArray[0] ?? "") === "ararix" && ($pathArray[1] ?? "") === "order") {
    // waiter/order.php already owns class Order
    $controllerName = "GuestOrder";
}

if (!class_exists($controllerName)) {
    dieWithCode("Class not found: {$controllerName}");
}

$controller = new $controllerName();
$methodName = toPascalCase($pathArray[2]);
// Db::delete()/update() are SQL helpers. Map actions to controller methods.
if ($methodName === "Delete" && method_exists($controller, "Remove")) {
    $methodName = "Remove";
}
if ($methodName === "Update" && method_exists($controller, "Save")) {
    $methodName = "Save";
}
if (!method_exists($controller, $methodName)) {
    dieWithCode("Method not found: {$methodName}");
}

$actionMethod = new ReflectionMethod($controller, $methodName);
if ($actionMethod->getDeclaringClass()->getName() === Db::class) {
    dieWithCode("Method not found: {$methodName}");
}

if (!empty($_FILES) || isset($_POST['data'])) {
    $jsonString = $_POST['data'] ?? '{}';
    $jsonParams = json_decode($jsonString);

    if (json_last_error() !== JSON_ERROR_NONE) {
        dieWithCode("Invalid JSON in multipart 'data' field: $jsonString", 400);
    }

    $jsonParams->_files = $_FILES;
} else {
    $requestString = file_get_contents("php://input");
    if (($requestString === false || trim((string)$requestString) === '') && ($isPublicOrderStatus || $isPartnerOrderTracking || $isPartnerGuestApi || $isQrMenuApi)) {
        // Public guest / QR menu: allow GET/POST without body, token in query/header.
        $jsonParams = (object)$_REQUEST;
    } else {
        $jsonParams = json_decode($requestString);

        if (json_last_error() !== JSON_ERROR_NONE) {
            dieWithCode("Invalid JSON in request body $requestString", 400);
        }
    }
}

$publicMethods = ["Login", "CheckOtp", "PinLogin", "HashLogin", "Catalog", "ByToken"];
if (!in_array($methodName, $publicMethods, true)) {
    if (!$controller->auth()) {
        dieWithCode("Unauthorized", 401);
    }
}

$locale = (empty($jsonParams) || empty($jsonParams->locale)) ? LANG : (string)$jsonParams->locale;
$locale = strtolower(trim($locale));
if ($locale === "am") {
    $locale = "hy";
}
if (!in_array($locale, ["hy", "ru", "en"], true)) {
    $locale = LANG;
}
Translator::$locale = $locale;
$controller->{$methodName}($jsonParams);
