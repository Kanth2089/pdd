<?php
$sql = "INSERT INTO question_bank (exam_category, subject, topic, difficulty, question, option_a, option_b, option_c, option_d, correct_answer, explanation, language, source) VALUES\n";
$values = [];
for($i=1; $i<=100; $i++) {
    $values[] = "('Police', 'General Knowledge', 'General', 'Medium', 'Sample Question $i for Police SI exam?', 'Option A', 'Option B', 'Option C', 'Option D', 'Option A', 'This is the explanation for question $i', 'English', 'Seed')";
}
for($i=1; $i<=100; $i++) {
    $values[] = "('Banking', 'Quantitative Aptitude', 'Math', 'Medium', 'Sample Question $i for Banking exam?', 'Option A', 'Option B', 'Option C', 'Option D', 'Option A', 'This is the explanation for question $i', 'English', 'Seed')";
}
for($i=1; $i<=100; $i++) {
    $values[] = "('Railway', 'General Awareness', 'General', 'Medium', 'Sample Question $i for Railway exam?', 'Option A', 'Option B', 'Option C', 'Option D', 'Option A', 'This is the explanation for question $i', 'English', 'Seed')";
}
file_put_contents('seed_questions.sql', $sql . implode(",\n", $values) . ';');
echo "Created seed_questions.sql with 300 questions!\n";
?>
