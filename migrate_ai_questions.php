<?php
// migrate_ai_questions.php
// Disable throwing exception to handle connection error gracefully
mysqli_report(MYSQLI_REPORT_OFF);

$conn = mysqli_init();
if (!$conn) {
    die("mysqli_init failed\n");
}
$conn->options(MYSQLI_OPT_CONNECT_TIMEOUT, 2);
@$conn->real_connect("127.0.0.1", "root", "", "pdd");

if ($conn->connect_error) {
    die("Database Connection Failed: " . $conn->connect_error . "\n");
}

echo "Connected to database successfully.\n";

function getOrCreateCategory($conn, $originalCat) {
    $map = [
        "Police / SI" => "Police",
        "Competitive Exams" => "Groups" // Map generic competitive to Groups or UPSC
    ];
    
    $cleanName = isset($map[$originalCat]) ? $map[$originalCat] : $originalCat;
    
    $stmt = $conn->prepare("SELECT id FROM exam_categories WHERE name = ?");
    $stmt->bind_param("s", $cleanName);
    $stmt->execute();
    $res = $stmt->get_result();
    if ($row = $res->fetch_assoc()) {
        return $row['id'];
    }
    
    $stmt = $conn->prepare("INSERT INTO exam_categories (name, description) VALUES (?, '')");
    $stmt->bind_param("s", $cleanName);
    $stmt->execute();
    return $conn->insert_id;
}

function getOrCreateExam($conn, $categoryId, $originalCat) {
    $map = [
        "Police / SI" => "Police SI Practice",
        "School" => "School Basics",
        "College" => "College General",
        "Competitive Exams" => "General Competitive Test"
    ];
    $examName = isset($map[$originalCat]) ? $map[$originalCat] : $originalCat . " Test";
    
    $stmt = $conn->prepare("SELECT id FROM exams WHERE category_id = ? AND exam_name = ?");
    $stmt->bind_param("is", $categoryId, $examName);
    $stmt->execute();
    $res = $stmt->get_result();
    if ($row = $res->fetch_assoc()) {
        return $row['id'];
    }
    
    $cstmt = $conn->query("SELECT name FROM exam_categories WHERE id = $categoryId");
    $cname = $cstmt->fetch_assoc()['name'];
    
    $stmt = $conn->prepare("INSERT INTO exams (category_id, category_name, exam_name) VALUES (?, ?, ?)");
    $stmt->bind_param("iss", $categoryId, $cname, $examName);
    $stmt->execute();
    return $conn->insert_id;
}

function isPlaceholder($qText) {
    $qText = strtolower(trim($qText));
    if (strpos($qText, 'sample question') !== false) return true;
    if (strpos($qText, 'test question') !== false) return true;
    if (preg_match('/^question\s*\d+$/i', $qText)) return true;
    if (empty($qText)) return true;
    return false;
}

function insertQuestion($conn, $examId, $q, $o1, $o2, $o3, $o4, $ans, $exp) {
    // Check for duplicate
    $stmt = $conn->prepare("SELECT id FROM exam_questions WHERE exam_id = ? AND question = ?");
    $stmt->bind_param("is", $examId, $q);
    $stmt->execute();
    if ($stmt->get_result()->num_rows > 0) {
        return false; // Duplicate
    }
    
    $stmt = $conn->prepare("INSERT INTO exam_questions (exam_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
    $stmt->bind_param("isssssss", $examId, $q, $o1, $o2, $o3, $o4, $ans, $exp);
    $stmt->execute();
    return true;
}

$totalInserted = 0;
$totalSkipped = 0;

// 1. Process generated_questions
echo "Processing generated_questions...\n";
$res = $conn->query("SELECT * FROM generated_questions");
while ($row = $res->fetch_assoc()) {
    $qText = $row['question'];
    if (isPlaceholder($qText)) {
        $totalSkipped++;
        continue;
    }
    
    $catId = getOrCreateCategory($conn, $row['exam_category']);
    $examId = getOrCreateExam($conn, $catId, $row['exam_category']);
    
    if (insertQuestion($conn, $examId, $qText, $row['option_a'], $row['option_b'], $row['option_c'], $row['option_d'], $row['correct_answer'], $row['explanation'])) {
        $totalInserted++;
    } else {
        $totalSkipped++;
    }
}

// 2. Process generated_question_bank
echo "Processing generated_question_bank...\n";
$res = $conn->query("SELECT * FROM generated_question_bank");
while ($row = $res->fetch_assoc()) {
    $qText = $row['question'];
    if (isPlaceholder($qText)) {
        $totalSkipped++;
        continue;
    }
    
    $catId = getOrCreateCategory($conn, $row['category']);
    $examId = getOrCreateExam($conn, $catId, $row['category']);
    
    if (insertQuestion($conn, $examId, $qText, $row['option_a'], $row['option_b'], $row['option_c'], $row['option_d'], $row['correct_answer'], $row['explanation'])) {
        $totalInserted++;
    } else {
        $totalSkipped++;
    }
}

echo "Migration completed.\n";
echo "Total Questions Inserted: $totalInserted\n";
echo "Total Questions Skipped (Duplicates/Placeholders): $totalSkipped\n";

$conn->close();
?>
