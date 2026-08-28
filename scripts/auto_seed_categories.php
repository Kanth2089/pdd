<?php
/**
 * auto_seed_categories.php
 *
 * Seeds the question_bank with static offline question stubs for each category.
 * Uses local data only — no external API calls.
 * Run: php scripts/auto_seed_categories.php
 */
if (php_sapi_name() !== 'cli') {
    die("This script must be run from the command line.\n");
}

include __DIR__ . "/../db.php";

$categories = [
    'Police'  => 'General Knowledge and Reasoning',
    'Banking' => 'Quantitative Aptitude and English',
    'Railway' => 'General Awareness and Math',
    'SSC'     => 'General Intelligence and English',
    'Groups'  => 'State History and Polity',
    'TSPSC'   => 'Telangana Movement and History',
    'APPSC'   => 'Andhra Pradesh History and Economy',
    'UPSC'    => 'Indian History and Geography',
];

// ------------------------------------------------------------------
// Seed question template — extend this with real questions per category
// ------------------------------------------------------------------
function make_sample_questions(string $cat, string $subject, int $count): array {
    $questions = [];
    for ($i = 1; $i <= $count; $i++) {
        $questions[] = [
            'question'       => "Sample $subject question #$i for $cat",
            'option_a'       => "Option A for Q$i",
            'option_b'       => "Option B for Q$i",
            'option_c'       => "Option C for Q$i",
            'option_d'       => "Option D for Q$i",
            'correct_answer' => "A",
            'explanation'    => "This is a placeholder question. Replace with real questions for $cat.",
            'difficulty'     => "Medium",
            'source'         => "LocalSeed",
        ];
    }
    return $questions;
}

$targetPerCategory = 10; // placeholder seeds per category

foreach ($categories as $cat => $subject) {
    echo "\n=== Seeding $cat ($subject) ===\n";

    $res          = $conn->query("SELECT COUNT(*) as c FROM question_bank WHERE exam_category = '$cat'");
    $currentCount = (int)($res->fetch_assoc()['c'] ?? 0);

    echo "Currently has $currentCount questions.\n";

    if ($currentCount >= $targetPerCategory) {
        echo "Already has enough questions, skipping.\n";
        continue;
    }

    $needed    = $targetPerCategory - $currentCount;
    $questions = make_sample_questions($cat, $subject, $needed);
    $added     = 0;

    foreach ($questions as $q) {
        $q_text = $conn->real_escape_string($q['question']);
        $opt_a  = $conn->real_escape_string($q['option_a']);
        $opt_b  = $conn->real_escape_string($q['option_b']);
        $opt_c  = $conn->real_escape_string($q['option_c']);
        $opt_d  = $conn->real_escape_string($q['option_d']);
        $ans    = $conn->real_escape_string($q['correct_answer']);
        $exp    = $conn->real_escape_string($q['explanation']);
        $src    = $conn->real_escape_string($q['source']);

        // Skip duplicates
        $dup = $conn->query("SELECT id FROM question_bank WHERE question = '$q_text'");
        if ($dup && $dup->num_rows > 0) continue;

        $sql = "INSERT INTO question_bank 
                    (exam_category, subject, topic, difficulty, question, 
                     option_a, option_b, option_c, option_d, correct_answer, 
                     explanation, language, source)
                VALUES 
                    ('$cat', '$subject', 'General', 'Medium', '$q_text',
                     '$opt_a', '$opt_b', '$opt_c', '$opt_d', '$ans',
                     '$exp', 'English', '$src')";
        if ($conn->query($sql)) {
            $added++;
        }
    }

    echo "Added $added questions for $cat.\n";
}

echo "\nSeeding complete! (No external API used)\n";
?>
