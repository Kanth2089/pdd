<?php
include 'db.php';

$categories = ['Police', 'Banking', 'Railway', 'SSC', 'Groups', 'TSPSC', 'APPSC', 'UPSC'];
$num_categories = count($categories);

// Fetch all question IDs
$res = $conn->query("SELECT id FROM exam_questions ORDER BY id ASC");
$ids = [];
while ($row = $res->fetch_assoc()) {
    $ids[] = $row['id'];
}

$total = count($ids);
echo "Found $total questions to update.\n";

$conn->begin_transaction();
try {
    $stmt = $conn->prepare("UPDATE exam_questions SET category = ? WHERE id = ?");
    
    foreach ($ids as $index => $id) {
        $cat = $categories[$index % $num_categories];
        $stmt->bind_param("si", $cat, $id);
        $stmt->execute();
    }
    
    $conn->commit();
    echo "Successfully updated $total questions, distributing them evenly among the 8 categories.\n";
} catch (Exception $e) {
    $conn->rollback();
    echo "Error: " . $e->getMessage() . "\n";
}
?>
