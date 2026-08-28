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
        $sql = "SELECT * FROM exam_questions WHERE category LIKE '%$category%'";
    } else {
        $sql = "SELECT * FROM exam_questions";
    }
    
    $result = $conn->query($sql);
    $questions = [];
    
    if ($result && $result->num_rows > 0) {
        while ($row = $result->fetch_assoc()) {
            $questions[] = [
                "id" => $row['id'],
                "category" => $row['category'],
                "subject" => $row['subject'] ?? 'General',
                "question" => $row['question'],
                "option1" => $row['option_a'],
                "option2" => $row['option_b'],
                "option3" => $row['option_c'],
                "option4" => $row['option_d'],
                "answer" => $row['correct_answer'],
                "explanation" => $row['explanation'] ?? ''
            ];
        }
    }
    
    // Seed some questions if the database is completely empty
    if (empty($questions) && empty($category)) {
        $questions = [
            [
                "id" => 101,
                "category" => "Police SI",
                "question" => "Indian Constitution came into force in?",
                "option1" => "1947",
                "option2" => "1950",
                "option3" => "1945",
                "option4" => "1960",
                "answer" => "1950"
            ],
            [
                "id" => 102,
                "category" => "Police SI",
                "question" => "SI Full Form?",
                "option1" => "Sub Inspector",
                "option2" => "Senior Inspector",
                "option3" => "State Inspector",
                "option4" => "Security Inspector",
                "answer" => "Sub Inspector"
            ]
        ];
    }
    
    echo json_encode(["status" => "success", "questions" => $questions]);
    
} elseif ($method === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    
    $category = "";
    $question = "";
    $option1 = "";
    $option2 = "";
    $option3 = "";
    $option4 = "";
    $answer = "";
    
    if (isset($data['question'])) {
        $category = trim($data['category']);
        $question = trim($data['question']);
        $option1 = trim($data['option1']);
        $option2 = trim($data['option2']);
        $option3 = trim($data['option3']);
        $option4 = trim($data['option4']);
        $answer = trim($data['answer']);
    } else {
        if (isset($_POST['category'])) $category = trim($_POST['category']);
        if (isset($_POST['question'])) $question = trim($_POST['question']);
        if (isset($_POST['option1'])) $option1 = trim($_POST['option1']);
        if (isset($_POST['option2'])) $option2 = trim($_POST['option2']);
        if (isset($_POST['option3'])) $option3 = trim($_POST['option3']);
        if (isset($_POST['option4'])) $option4 = trim($_POST['option4']);
        if (isset($_POST['answer'])) $answer = trim($_POST['answer']);
    }
    
    if (empty($category) || empty($question) || empty($option1) || empty($option2) || empty($option3) || empty($option4) || empty($answer)) {
        echo json_encode(["status" => "error", "message" => "All fields are required"]);
        exit();
    }
    
    $category = $conn->real_escape_string($category);
    $question = $conn->real_escape_string($question);
    $option1 = $conn->real_escape_string($option1);
    $option2 = $conn->real_escape_string($option2);
    $option3 = $conn->real_escape_string($option3);
    $option4 = $conn->real_escape_string($option4);
    $answer = $conn->real_escape_string($answer);
    
    $sql = "INSERT INTO exams (category, question, option1, option2, option3, option4, answer) 
            VALUES ('$category', '$question', '$option1', '$option2', '$option3', '$option4', '$answer')";
    
    if ($conn->query($sql) === TRUE) {
        echo json_encode([
            "status" => "success",
            "message" => "Question added successfully",
            "question" => [
                "id" => $conn->insert_id,
                "category" => $category,
                "question" => $question,
                "option1" => $option1,
                "option2" => $option2,
                "option3" => $option3,
                "option4" => $option4,
                "answer" => $answer
            ]
        ]);
    } else {
        echo json_encode(["status" => "error", "message" => "Failed to add question: " . $conn->error]);
    }
}
?>
