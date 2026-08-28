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
        $sql = "SELECT * FROM books WHERE LOWER(category) = LOWER('$category')";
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
    // Check if form data is sent instead of JSON
    $category = isset($_POST['category']) ? trim($_POST['category']) : '';
    $book_name = isset($_POST['book_name']) ? trim($_POST['book_name']) : '';
    $book_link = isset($_POST['book_link']) ? trim($_POST['book_link']) : '';
    
    // If empty, try checking JSON
    if (empty($category) || empty($book_name)) {
        $data = json_decode(file_get_contents("php://input"), true);
        if ($data) {
            $category = isset($data['category']) ? trim($data['category']) : '';
            $book_name = isset($data['book_name']) ? trim($data['book_name']) : '';
            $book_link = isset($data['book_link']) ? trim($data['book_link']) : '';
        }
    }
    
    if (empty($category) || empty($book_name)) {
        echo json_encode(["status" => "error", "message" => "All fields (category, book_name) are required"]);
        exit();
    }

    // Handle PDF Upload
    if (isset($_FILES['pdf_file']) && $_FILES['pdf_file']['error'] === UPLOAD_ERR_OK) {
        $upload_dir = __DIR__ . '/../uploads/books/';
        if (!is_dir($upload_dir)) {
            mkdir($upload_dir, 0777, true);
        }
        
        $file_name = time() . '_' . basename($_FILES['pdf_file']['name']);
        $target_path = $upload_dir . $file_name;
        
        if (move_uploaded_file($_FILES['pdf_file']['tmp_name'], $target_path)) {
            // Generate a web accessible URL. Using a relative URL to allow it to work across IPs/localhost.
            // When fetched from app, frontend should prepend baseUrl if needed, or we just store full URL.
            // Since it's for studyapp, let's try to construct the base URL.
            $protocol = isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] === 'on' ? 'https' : 'http';
            $host = $_SERVER['HTTP_HOST']; // Usually localhost or IP
            $book_link = "$protocol://$host/studyapp/uploads/books/" . $file_name;
        } else {
            echo json_encode(["status" => "error", "message" => "Failed to move uploaded file"]);
            exit();
        }
    }
    
    if (empty($book_link)) {
        echo json_encode(["status" => "error", "message" => "A PDF file or a PDF URL is required"]);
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
