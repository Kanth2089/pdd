<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS, DELETE");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

include __DIR__ . "/../db.php";

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $category = isset($_GET['category']) ? trim($_GET['category']) : '';
    
    if (!empty($category)) {
        $category = $conn->real_escape_string($category);
        $sql = "SELECT * FROM books WHERE category LIKE '%$category%'";
    } else {
        $sql = "SELECT * FROM books";
    }
    
    $result = $conn->query($sql);
    $books = [];
    
    if ($result && $result->num_rows > 0) {
        while ($row = $result->fetch_assoc()) {
            $books[] = [
                "id" => $row['id'],
                "category" => $row['category'],
                "book_name" => $row['book_name'],
                "book_link" => $row['book_link']
            ];
        }
    }
    
    echo json_encode(["status" => "success", "books" => $books]);
    
} elseif ($method === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    
    $category = "";
    $book_name = "";
    $book_link = "";
    
    if (isset($data['category'])) {
        $category = trim($data['category']);
        $book_name = trim($data['book_name']);
        $book_link = trim($data['book_link']);
    } else {
        if (isset($_POST['category'])) $category = trim($_POST['category']);
        if (isset($_POST['book_name'])) $book_name = trim($_POST['book_name']);
        if (isset($_POST['book_link'])) $book_link = trim($_POST['book_link']);
    }
    
    if (empty($category) || empty($book_name) || empty($book_link)) {
        echo json_encode(["status" => "error", "message" => "All fields (category, book_name, book_link) are required"]);
        exit();
    }
    
    $category = $conn->real_escape_string($category);
    $book_name = $conn->real_escape_string($book_name);
    $book_link = $conn->real_escape_string($book_link);
    
    $sql = "INSERT INTO books (category, book_name, book_link) VALUES ('$category', '$book_name', '$book_link')";
    
    if ($conn->query($sql) === TRUE) {
        echo json_encode([
            "status" => "success",
            "message" => "Book added successfully",
            "book" => [
                "id" => $conn->insert_id,
                "category" => $category,
                "book_name" => $book_name,
                "book_link" => $book_link
            ]
        ]);
    } else {
        echo json_encode(["status" => "error", "message" => "Failed to add book: " . $conn->error]);
    }
    
} elseif ($method === 'DELETE' || (isset($_GET['action']) && $_GET['action'] === 'delete')) {
    $id = isset($_GET['id']) ? intval($_GET['id']) : 0;
    
    if ($id <= 0) {
        $data = json_decode(file_get_contents("php://input"), true);
        if (isset($data['id'])) {
            $id = intval($data['id']);
        }
    }
    
    if ($id <= 0) {
        echo json_encode(["status" => "error", "message" => "Valid book ID is required"]);
        exit();
    }
    
    $sql = "DELETE FROM books WHERE id=$id";
    
    if ($conn->query($sql) === TRUE) {
        echo json_encode(["status" => "success", "message" => "Book deleted successfully"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Failed to delete book: " . $conn->error]);
    }
}
?>
