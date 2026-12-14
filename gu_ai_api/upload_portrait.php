<?php

require_once __DIR__ . "/cors.php";

header("Content-Type: application/json; charset=UTF-8");

function respond($statusCode, $success, $message, $image = null)
{
    http_response_code($statusCode);
    $response = [
        "success" => $success,
        "message" => $message
    ];
    if ($image !== null) {
        $response["image"] = $image;
    }
    echo json_encode($response);
    exit;
}

session_set_cookie_params([
    "lifetime" => 0,
    "path" => "/AI_Studio/gu_ai_api",
    "secure" => !empty($_SERVER["HTTPS"]) && $_SERVER["HTTPS"] !== "off",
    "httponly" => true,
    "samesite" => "Lax"
]);
session_start();

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    header("Allow: POST");
    respond(405, false, "Only POST requests are accepted");
}

$userId = $_SESSION["user_id"] ?? null;
if (!is_int($userId) || $userId <= 0) {
    respond(401, false, "Please log in before uploading an image");
}

require "db.php";
$userStatement = $pdo->prepare("SELECT id FROM users WHERE id = ?");
$userStatement->execute([$userId]);
if (!$userStatement->fetch()) {
    session_destroy();
    respond(401, false, "The authenticated user no longer exists");
}

$collectionId = $_POST["collection_id"] ?? "";
if (!is_string($collectionId) ||
    !preg_match('/^[A-Za-z0-9_-]{1,64}$/D', $collectionId)) {
    respond(400, false, "A valid collection ID is required");
}

if (!isset($_FILES["portrait"]) || !is_array($_FILES["portrait"])) {
    respond(400, false, "The portrait image is missing");
}

$upload = $_FILES["portrait"];
if ($upload["error"] !== UPLOAD_ERR_OK) {
    $statusCode = $upload["error"] === UPLOAD_ERR_INI_SIZE ||
        $upload["error"] === UPLOAD_ERR_FORM_SIZE ? 413 : 400;
    respond($statusCode, false, "The portrait image could not be uploaded");
}

$maxBytes = 15 * 1024 * 1024;
if ($upload["size"] <= 0 || $upload["size"] > $maxBytes) {
    respond(413, false, "Image size must be between 1 byte and 15 MB");
}

$temporaryPath = $upload["tmp_name"];
if (!is_uploaded_file($temporaryPath)) {
    respond(400, false, "The uploaded file is invalid");
}

$mimeType = (new finfo(FILEINFO_MIME_TYPE))->file($temporaryPath);
$extensionsByMime = [
    "image/jpeg" => "jpg",
    "image/png" => "png",
    "image/webp" => "webp"
];
$imageInfo = @getimagesize($temporaryPath);
if (!isset($extensionsByMime[$mimeType]) ||
    $imageInfo === false ||
    $imageInfo["mime"] !== $mimeType) {
    respond(415, false, "Only valid JPEG, PNG, and WebP images are accepted");
}

$userDirectory = __DIR__ . DIRECTORY_SEPARATOR . "uploads" .
    DIRECTORY_SEPARATOR . $userId;
if (!is_dir($userDirectory) &&
    !mkdir($userDirectory, 0750, true) &&
    !is_dir($userDirectory)) {
    respond(500, false, "The user upload directory could not be created");
}

$filename = bin2hex(random_bytes(16)) . "." . $extensionsByMime[$mimeType];
$destination = $userDirectory . DIRECTORY_SEPARATOR . $filename;
if (!move_uploaded_file($temporaryPath, $destination)) {
    respond(500, false, "The uploaded image could not be saved");
}

respond(201, true, "Portrait uploaded successfully", [
    "path" => "uploads/" . $userId . "/" . $filename
]);
