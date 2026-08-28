<?php
/**
 * Admin Add Question API
 * POST /api/admin_add_question.php
 */
ob_start(); // Buffer output to prevent HTML leak
header("Content-Type: application/json; charset=utf-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { exit(0); }

try {
    include __DIR__ . "/../db.php";

    $raw_input = file_get_contents("php://input");
    $data = json_decode($raw_input, true);
    if (!$data) {
        ob_clean();
        echo json_encode(["success" => false, "message" => "Invalid JSON"]);
        exit();
    }

    // Admin auth
    $admin_key = isset($data['admin_key']) ? trim($data['admin_key']) : '';
    if ($admin_key !== 'admin_uid_20') {
        ob_clean();
        http_response_code(403);
        echo json_encode(["success" => false, "message" => "Admin access required"]);
        exit();
    }

    $question   = isset($data['question'])   ? trim($data['question'])   : '';
    $option_a   = isset($data['option_a'])   ? trim($data['option_a'])   : '';
    $option_b   = isset($data['option_b'])   ? trim($data['option_b'])   : '';
    $option_c   = isset($data['option_c'])   ? trim($data['option_c'])   : '';
    $option_d   = isset($data['option_d'])   ? trim($data['option_d'])   : '';
    $correct    = isset($data['correct_answer']) ? strtoupper(trim($data['correct_answer'])) : '';
    $explanation= isset($data['explanation']) ? trim($data['explanation']) : '';
    $category   = isset($data['category'])   ? trim($data['category'])   : 'General';
    $subject    = isset($data['subject'])    ? trim($data['subject'])    : 'General';
    $topic      = isset($data['topic'])      ? trim($data['topic'])      : 'General';
    $difficulty = isset($data['difficulty']) ? trim($data['difficulty']) : 'Medium';
    $language   = isset($data['language'])   ? trim($data['language'])   : 'English';

    // Handle edit mode
    $edit_id = isset($data['id']) ? intval($data['id']) : 0;

    if (empty($question) || empty($option_a) || empty($option_b) || empty($option_c) || empty($option_d) || empty($correct)) {
        ob_clean();
        echo json_encode(["success" => false, "message" => "Question, all 4 options, and correct_answer are required"]);
        exit();
    }

    if ($edit_id > 0) {
        // UPDATE existing question
        $stmt = $conn->prepare(
            "UPDATE exam_questions SET 
                category=?, subject=?, topic=?, difficulty=?, question=?,
                option_a=?, option_b=?, option_c=?, option_d=?,
                correct_answer=?, explanation=?, language=?
             WHERE id=?"
        );
        if (!$stmt) {
            throw new Exception("Prepare failed: " . $conn->error);
        }
        $stmt->bind_param(
            "ssssssssssssi",
            $category, $subject, $topic, $difficulty, $question,
            $option_a, $option_b, $option_c, $option_d,
            $correct, $explanation, $language, $edit_id
        );
        if ($stmt->execute()) {
            ob_clean();
            echo json_encode(["success" => true, "message" => "Question updated successfully", "data" => ["id" => $edit_id]]);
        } else {
            throw new Exception("Update failed: " . $stmt->error);
        }
    } else {
        // INSERT new question
        $stmt = $conn->prepare(
            "INSERT INTO exam_questions 
             (exam_id, category, subject, topic, difficulty, question, option_a, option_b, option_c, option_d, correct_answer, explanation, language)
             VALUES (0, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
        );
        if (!$stmt) {
            throw new Exception("Prepare failed: " . $conn->error);
        }
        $stmt->bind_param(
            "ssssssssssss",
            $category, $subject, $topic, $difficulty, $question,
            $option_a, $option_b, $option_c, $option_d,
            $correct, $explanation, $language
        );
        if ($stmt->execute()) {
            ob_clean();
            echo json_encode([
                "success" => true,
                "message" => "Question added successfully",
                "data"    => ["id" => $stmt->insert_id]
            ]);
        } else {
            throw new Exception("Insert failed: " . $stmt->error);
        }
    }
    $stmt->close();
} catch (Throwable $e) {
    ob_clean();
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Server error: " . $e->getMessage()
    ]);
}
?>
