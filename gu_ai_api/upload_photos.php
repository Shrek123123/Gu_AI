<?php

require_once __DIR__ . "/cors.php";

header("Content-Type: application/json; charset=UTF-8");

function respond($statusCode, $success, $message, $images = null)
{
    http_response_code($statusCode);
    $response = [
        "success" => $success,
        "message" => $message
    ];
    if ($images !== null) {
        $response["images"] = $images;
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
    respond(401, false, "Please log in before uploading images");
}

require "db.php";
$userStatement = $pdo->prepare("SELECT id FROM users WHERE id = ?");
$userStatement->execute([$userId]);
if (!$userStatement->fetch()) {
    session_destroy();
    respond(401, false, "The authenticated user no longer exists");
}

$flowId = $_POST["flow_id"] ?? "";
$expectedCounts = [
    "option_1" => 1,
    "option_2" => 2,
    "option_3" => 2,
    "option_4" => 2,
    "option_5" => 3
];
if (!is_string($flowId) || !isset($expectedCounts[$flowId])) {
    respond(400, false, "A valid upload option is required");
}

$imageLimit = $_POST["image_limit"] ?? "";
if (!is_string($imageLimit) ||
    !preg_match('/^[1-3]$/D', $imageLimit) ||
    (int) $imageLimit !== $expectedCounts[$flowId]) {
    respond(400, false, "The image limit does not match the selected option");
}
$imageLimit = (int) $imageLimit;

$imageLabels = json_decode($_POST["image_labels"] ?? "", true);
if (!is_array($imageLabels) || count($imageLabels) !== $imageLimit) {
    respond(400, false, "The image slots do not match the selected option");
}
foreach ($imageLabels as $label) {
    if (!is_string($label) || trim($label) === "" || strlen($label) > 160) {
        respond(400, false, "An image slot label is invalid");
    }
}

$collectionId = $_POST["collection_id"] ?? "";
if ($flowId === "option_1" || $flowId === "option_4") {
    if (!is_string($collectionId) ||
        !preg_match('/^[A-Za-z0-9_-]{1,64}$/D', $collectionId)) {
        respond(400, false, "A valid collection ID is required");
    }
} elseif ($collectionId !== "" &&
    (!is_string($collectionId) ||
    !preg_match('/^[A-Za-z0-9_-]{1,64}$/D', $collectionId))) {
    respond(400, false, "A valid collection ID is required");
}

$uploads = $_FILES["images"] ?? null;
if (!is_array($uploads) ||
    !isset($uploads["name"], $uploads["error"], $uploads["size"], $uploads["tmp_name"]) ||
    !is_array($uploads["name"]) ||
    !is_array($uploads["error"]) ||
    !is_array($uploads["size"]) ||
    !is_array($uploads["tmp_name"])) {
    respond(400, false, "The selected images are missing");
}

$uploadCount = count($uploads["name"]);
if ($uploadCount !== $imageLimit) {
    respond(400, false, "Upload exactly the number of images required by this option");
}

$maxBytes = 15 * 1024 * 1024;
$extensionsByMime = [
    "image/jpeg" => "jpg",
    "image/png" => "png",
    "image/webp" => "webp"
];
$validatedUploads = [];
for ($index = 0; $index < $uploadCount; $index++) {
    if (!isset(
        $uploads["error"][$index],
        $uploads["size"][$index],
        $uploads["tmp_name"][$index]
    )) {
        respond(400, false, "The uploaded image data is invalid");
    }

    $error = $uploads["error"][$index];
    if ($error !== UPLOAD_ERR_OK) {
        $statusCode = $error === UPLOAD_ERR_INI_SIZE ||
            $error === UPLOAD_ERR_FORM_SIZE ? 413 : 400;
        respond($statusCode, false, "An image could not be uploaded");
    }

    $size = $uploads["size"][$index];
    if ($size <= 0 || $size > $maxBytes) {
        respond(413, false, "Each image must be between 1 byte and 15 MB");
    }

    $temporaryPath = $uploads["tmp_name"][$index];
    if (!is_string($temporaryPath) || !is_uploaded_file($temporaryPath)) {
        respond(400, false, "An uploaded image is invalid");
    }

    $mimeType = (new finfo(FILEINFO_MIME_TYPE))->file($temporaryPath);
    $imageInfo = @getimagesize($temporaryPath);
    if (!isset($extensionsByMime[$mimeType]) ||
        $imageInfo === false ||
        $imageInfo["mime"] !== $mimeType) {
        respond(415, false, "Only valid JPEG, PNG, and WebP images are accepted");
    }

    $validatedUploads[] = [
        "tmp_name" => $temporaryPath,
        "extension" => $extensionsByMime[$mimeType]
    ];
}

$userDirectory = __DIR__ . DIRECTORY_SEPARATOR . "uploads" .
    DIRECTORY_SEPARATOR . $userId;
if (!is_dir($userDirectory) &&
    !mkdir($userDirectory, 0750, true) &&
    !is_dir($userDirectory)) {
    respond(500, false, "The user upload directory could not be created");
}

$imagePaths = [];
$savedFiles = [];
foreach ($validatedUploads as $upload) {
    $filename = bin2hex(random_bytes(16)) . "." . $upload["extension"];
    $destination = $userDirectory . DIRECTORY_SEPARATOR . $filename;
    if (!move_uploaded_file($upload["tmp_name"], $destination)) {
        foreach ($savedFiles as $savedFile) {
            unlink($savedFile);
        }
        respond(500, false, "The uploaded images could not be saved");
    }

    $savedFiles[] = $destination;
    $imagePaths[] = "uploads/" . $userId . "/" . $filename;
}

respond(201, true, "Images uploaded successfully", $imagePaths);
