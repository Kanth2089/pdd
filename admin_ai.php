<?php
session_start();
include "db.php";

// Simple authentication check
if (!isset($_SESSION['role']) || $_SESSION['role'] !== 'admin') {
    header("Location: login.html");
    exit();
}

$dataset_file = __DIR__ . "/ai_model/dataset/questions.json";
$python_nlp_url = "http://127.0.0.1:8001";

// 1. Start model training (calls Python NLP server)
if (isset($_POST['start_training'])) {
    $ch = curl_init($python_nlp_url . "/train");
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_TIMEOUT, 60);
    $response = curl_exec($ch);
    $http_code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);
    
    if ($response && $http_code === 200) {
        $res = json_decode($response, true);
        if ($res && isset($res['success']) && $res['success']) {
            $msg = "NLP Model training completed successfully! Accuracy metrics improved.";
        } else {
            $error = "Model training failed: " . ($res['message'] ?? 'Unknown error');
        }
    } else {
        $error = "Failed to connect to Python NLP service. Is it running on port 8000?";
    }
}

// 2. Remove duplicate questions
if (isset($_POST['remove_duplicates'])) {
    $conn->query("DELETE q1 FROM question_bank q1 INNER JOIN question_bank q2 WHERE q1.id > q2.id AND q1.question = q2.question");
    $conn->query("DELETE q1 FROM generated_question_bank q1 INNER JOIN generated_question_bank q2 WHERE q1.id > q2.id AND q1.question = q2.question");
    $msg = "Duplicate questions removed successfully.";
}

// 3. Add manual question
if (isset($_POST['add_question'])) {
    $category = $conn->real_escape_string($_POST['category']);
    $subject = $conn->real_escape_string($_POST['subject']);
    $topic = $conn->real_escape_string($_POST['topic']);
    $difficulty = $conn->real_escape_string($_POST['difficulty']);
    $question = $conn->real_escape_string($_POST['question']);
    $option_a = $conn->real_escape_string($_POST['option_a']);
    $option_b = $conn->real_escape_string($_POST['option_b']);
    $option_c = $conn->real_escape_string($_POST['option_c']);
    $option_d = $conn->real_escape_string($_POST['option_d']);
    $correct_answer = $conn->real_escape_string(strtoupper($_POST['correct_answer']));
    $explanation = $conn->real_escape_string($_POST['explanation']);
    $language = $conn->real_escape_string($_POST['language'] ?? 'English');
    
    $sql = "INSERT INTO question_bank (exam_category, subject, topic, difficulty, question, option_a, option_b, option_c, option_d, correct_answer, explanation, language) 
            VALUES ('$category', '$subject', '$topic', '$difficulty', '$question', '$option_a', '$option_b', '$option_c', '$option_d', '$correct_answer', '$explanation', '$language')";
    if ($conn->query($sql)) {
        $msg = "Question added to Question Bank successfully.";
    } else {
        $error = "Failed to add question: " . $conn->error;
    }
}

// 4. Edit question
if (isset($_POST['edit_question'])) {
    $id = intval($_POST['id']);
    $category = $conn->real_escape_string($_POST['category']);
    $subject = $conn->real_escape_string($_POST['subject']);
    $topic = $conn->real_escape_string($_POST['topic']);
    $difficulty = $conn->real_escape_string($_POST['difficulty']);
    $question = $conn->real_escape_string($_POST['question']);
    $option_a = $conn->real_escape_string($_POST['option_a']);
    $option_b = $conn->real_escape_string($_POST['option_b']);
    $option_c = $conn->real_escape_string($_POST['option_c']);
    $option_d = $conn->real_escape_string($_POST['option_d']);
    $correct_answer = $conn->real_escape_string(strtoupper($_POST['correct_answer']));
    $explanation = $conn->real_escape_string($_POST['explanation']);
    
    $sql = "UPDATE question_bank SET 
                exam_category='$category', subject='$subject', topic='$topic', difficulty='$difficulty', 
                question='$question', option_a='$option_a', option_b='$option_b', option_c='$option_c', 
                option_d='$option_d', correct_answer='$correct_answer', explanation='$explanation' 
            WHERE id=$id";
    if ($conn->query($sql)) {
        $msg = "Question updated successfully.";
    } else {
        $error = "Failed to update question: " . $conn->error;
    }
}

// 5. Delete question
if (isset($_GET['delete'])) {
    $id = intval($_GET['delete']);
    $conn->query("DELETE FROM question_bank WHERE id=$id");
    $msg = "Question deleted successfully.";
}

// 6. Upload Dataset (JSON or CSV)
if (isset($_POST['upload_dataset']) && isset($_FILES['dataset_file'])) {
    $file = $_FILES['dataset_file'];
    $ext = pathinfo($file['name'], PATHINFO_EXTENSION);
    $inserted = 0;
    
    if ($file['error'] === UPLOAD_ERR_OK) {
        if ($ext === 'json') {
            $content = file_get_contents($file['tmp_name']);
            $json_data = json_decode($content, true);
            if (is_array($json_data)) {
                foreach ($json_data as $q) {
                    $category = $conn->real_escape_string($q['category'] ?? '');
                    $subject = $conn->real_escape_string($q['subject'] ?? '');
                    $topic = $conn->real_escape_string($q['topic'] ?? '');
                    $difficulty = $conn->real_escape_string($q['difficulty'] ?? 'Medium');
                    $question = $conn->real_escape_string($q['question'] ?? '');
                    $option_a = $conn->real_escape_string($q['option_a'] ?? '');
                    $option_b = $conn->real_escape_string($q['option_b'] ?? '');
                    $option_c = $conn->real_escape_string($q['option_c'] ?? '');
                    $option_d = $conn->real_escape_string($q['option_d'] ?? '');
                    $correct = $conn->real_escape_string(strtoupper($q['correct_answer'] ?? ''));
                    $explanation = $conn->real_escape_string($q['explanation'] ?? '');
                    $language = $conn->real_escape_string($q['language'] ?? 'English');
                    
                    if (!empty($question) && !empty($option_a)) {
                        $conn->query("INSERT INTO question_bank (exam_category, subject, topic, difficulty, question, option_a, option_b, option_c, option_d, correct_answer, explanation, language) 
                                      VALUES ('$category', '$subject', '$topic', '$difficulty', '$question', '$option_a', '$option_b', '$option_c', '$option_d', '$correct', '$explanation', '$language')");
                        $inserted++;
                    }
                }
                $msg = "JSON Dataset uploaded! Imported $inserted questions.";
            } else {
                $error = "Invalid JSON structure.";
            }
        } elseif ($ext === 'csv') {
            $handle = fopen($file['tmp_name'], "r");
            if ($handle !== FALSE) {
                $header = fgetcsv($handle, 1000, ",");
                while (($data = fgetcsv($handle, 1000, ",")) !== FALSE) {
                    // Assuming CSV format: category, subject, topic, difficulty, question, option_a, option_b, option_c, option_d, correct_answer, explanation, language
                    if (count($data) >= 11) {
                        $category = $conn->real_escape_string($data[0] ?? '');
                        $subject = $conn->real_escape_string($data[1] ?? '');
                        $topic = $conn->real_escape_string($data[2] ?? '');
                        $difficulty = $conn->real_escape_string($data[3] ?? 'Medium');
                        $question = $conn->real_escape_string($data[4] ?? '');
                        $option_a = $conn->real_escape_string($data[5] ?? '');
                        $option_b = $conn->real_escape_string($data[6] ?? '');
                        $option_c = $conn->real_escape_string($data[7] ?? '');
                        $option_d = $conn->real_escape_string($data[8] ?? '');
                        $correct = $conn->real_escape_string(strtoupper($data[9] ?? ''));
                        $explanation = $conn->real_escape_string($data[10] ?? '');
                        $language = $conn->real_escape_string($data[11] ?? 'English');
                        
                        if (!empty($question)) {
                            $conn->query("INSERT INTO question_bank (exam_category, subject, topic, difficulty, question, option_a, option_b, option_c, option_d, correct_answer, explanation, language) 
                                          VALUES ('$category', '$subject', '$topic', '$difficulty', '$question', '$option_a', '$option_b', '$option_c', '$option_d', '$correct', '$explanation', '$language')");
                            $inserted++;
                        }
                    }
                }
                fclose($handle);
                $msg = "CSV Dataset uploaded! Imported $inserted questions.";
            }
        } else {
            $error = "Unsupported file format. Please upload JSON or CSV.";
        }
    } else {
        $error = "File upload failed.";
    }
}

// Fetch NLP Server Status
$training_status = ["status" => "Unknown", "message" => "Checking connection..."];
$ch = curl_init($python_nlp_url . "/health");
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_TIMEOUT, 2);
$health_res = curl_exec($ch);
if ($health_res) {
    $h = json_decode($health_res, true);
    if ($h && isset($h['status']) && $h['status'] === 'ok') {
        $training_status = ["status" => "Active", "message" => "NLP service is online and ready.", "progress" => 100];
    } else {
        $training_status = ["status" => "Error", "message" => "NLP service online but model failed to load.", "progress" => 50];
    }
} else {
    $training_status = ["status" => "Offline", "message" => "Python NLP service is not running on port 8000.", "progress" => 0];
}

// Fetch Stats
$total_qb = $conn->query("SELECT COUNT(*) as total FROM question_bank")->fetch_assoc()['total'] ?? 0;
$total_ai = $conn->query("SELECT COUNT(*) as total FROM generated_questions")->fetch_assoc()['total'] ?? 0;
$cat_count = $conn->query("SELECT COUNT(DISTINCT exam_category) as total FROM question_bank")->fetch_assoc()['total'] ?? 0;

// Fetch Questions List
$questions_list = $conn->query("SELECT * FROM question_bank ORDER BY id DESC LIMIT 50");
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AI Question Management - Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css?v=1.2">
    <style>
        body {
            display: block;
            padding: 0;
            background: radial-gradient(circle at top right, rgba(99, 102, 241, 0.12), transparent 600px),
                        radial-gradient(circle at bottom left, rgba(139, 92, 246, 0.12), transparent 600px),
                        #090d16;
        }
        .header {
            background: rgba(17, 24, 39, 0.75);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid rgba(255, 255, 255, 0.08);
            padding: 20px 40px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .header h1 {
            font-size: 24px;
            margin: 0;
        }
        .grid {
            display: grid;
            grid-template-columns: 1fr 1.5fr;
            gap: 30px;
            max-width: 1200px;
            margin: 40px auto;
            padding: 0 20px;
        }
        @media(max-width: 900px) {
            .grid {
                grid-template-columns: 1fr;
            }
        }
        .admin-card {
            background: rgba(17, 24, 39, 0.65);
            backdrop-filter: blur(16px);
            border: 1px solid rgba(255, 255, 255, 0.08);
            border-radius: 20px;
            padding: 30px;
            margin-bottom: 30px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.3);
        }
        .admin-card h3 {
            margin-bottom: 20px;
            border-bottom: 1px solid rgba(255,255,255,0.08);
            padding-bottom: 10px;
        }
        .alert {
            padding: 15px;
            border-radius: 12px;
            margin-bottom: 20px;
            font-weight: 500;
        }
        .alert-success {
            background: rgba(16, 185, 129, 0.15);
            color: #34d399;
            border: 1px solid rgba(16, 185, 129, 0.3);
        }
        .alert-danger {
            background: rgba(239, 68, 68, 0.15);
            color: #f87171;
            border: 1px solid rgba(239, 68, 68, 0.3);
        }
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 15px;
            margin-bottom: 25px;
        }
        .stat-box {
            background: rgba(15, 23, 42, 0.5);
            border: 1px solid rgba(255,255,255,0.05);
            border-radius: 12px;
            padding: 15px;
            text-align: center;
        }
        .stat-box .num {
            font-size: 24px;
            font-weight: 800;
            color: #6366f1;
        }
        .stat-box .lbl {
            font-size: 12px;
            color: #94a3b8;
        }
        .progress-bar-container {
            width: 100%;
            height: 10px;
            background: rgba(255,255,255,0.1);
            border-radius: 5px;
            overflow: hidden;
            margin: 15px 0;
        }
        .progress-bar {
            height: 100%;
            background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%);
            transition: width 0.4s ease;
        }
        .q-list {
            max-height: 500px;
            overflow-y: auto;
        }
        .q-item {
            background: rgba(15, 23, 42, 0.4);
            border: 1px solid rgba(255,255,255,0.05);
            border-radius: 12px;
            padding: 15px;
            margin-bottom: 15px;
            font-size: 14px;
        }
        .q-item .meta {
            display: flex;
            justify-content: space-between;
            color: #818cf8;
            font-weight: 600;
            margin-bottom: 8px;
            font-size: 12px;
        }
        .q-item .actions {
            margin-top: 10px;
            display: flex;
            gap: 10px;
        }
        .btn-small {
            padding: 6px 12px;
            font-size: 12px;
            width: auto;
            margin: 0;
            border-radius: 8px;
        }
        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
        }
    </style>
</head>
<body>

    <div class="header">
        <h1>⚙️ Admin AI Question Hub</h1>
        <div>
            <a href="admin.html" class="btn btn-secondary btn-small" style="margin-right: 10px;">📚 Manage Books</a>
            <a href="dashboard.php" class="btn btn-secondary btn-small">🏠 Dashboard</a>
        </div>
    </div>

    <div class="grid">
        <!-- LEFT COLUMN: CONTROLS & ADD FORM -->
        <div>
            <?php if (isset($msg)): ?>
                <div class="alert alert-success"><?php echo htmlspecialchars($msg); ?></div>
            <?php endif; ?>
            <?php if (isset($error)): ?>
                <div class="alert alert-danger"><?php echo htmlspecialchars($error); ?></div>
            <?php endif; ?>

            <!-- STATS CARD -->
            <div class="admin-card">
                <h3>📊 Dashboard Metrics</h3>
                <div class="stats-grid">
                    <div class="stat-box">
                        <div class="num"><?php echo $total_qb; ?></div>
                        <div class="lbl">Question Bank</div>
                    </div>
                    <div class="stat-box">
                        <div class="num"><?php echo $total_ai; ?></div>
                        <div class="lbl">AI Generated</div>
                    </div>
                    <div class="stat-box">
                        <div class="num"><?php echo $cat_count; ?></div>
                        <div class="lbl">Categories</div>
                    </div>
                </div>

                <form method="POST" style="display: flex; gap: 10px;">
                    <button type="submit" name="remove_duplicates" class="secondary" style="margin: 0;">🧹 Remove Duplicates</button>
                </form>
            </div>

            <!-- TRAINING CARD -->
            <div class="admin-card">
                <h3>🤖 NLP Model Status</h3>
                <p style="font-size: 13px; color: #94a3b8; margin-bottom: 15px;">
                    Local scikit-learn intent classifier running on port 8000.
                </p>
                <div style="background: rgba(15, 23, 42, 0.6); padding: 15px; border-radius: 12px; border: 1px solid rgba(255,255,255,0.05);">
                    <div style="display: flex; justify-content: space-between; font-size: 14px;">
                        <span>Status: <strong style="color: <?php echo $training_status['status'] === 'Active' ? '#34d399' : '#f87171'; ?>"><?php echo htmlspecialchars($training_status['status']); ?></strong></span>
                    </div>
                    <div class="progress-bar-container">
                        <div class="progress-bar" style="width: <?php echo intval($training_status['progress'] ?? 0); ?>%; background: <?php echo $training_status['status'] === 'Active' ? 'linear-gradient(135deg, #10b981 0%, #059669 100%)' : '#ef4444'; ?>"></div>
                    </div>
                    <p style="font-size: 12px; color: #cbd5e1; margin: 0;"><?php echo htmlspecialchars($training_status['message']); ?></p>
                </div>

                <form method="POST" style="margin-top: 15px;">
                    <button type="submit" name="start_training" style="margin: 0; background: linear-gradient(135deg, #10b981 0%, #059669 100%); box-shadow: 0 4px 14px rgba(16, 185, 129, 0.35);">
                        🚀 Retrain Model
                    </button>
                </form>
            </div>

            <!-- UPLOAD CARD -->
            <div class="admin-card">
                <h3>📤 Upload Dataset (JSON/CSV)</h3>
                <form method="POST" enctype="multipart/form-data">
                    <label style="font-size: 14px; color: #94a3b8; display: block; margin-bottom: 8px;">Select Dataset File</label>
                    <input type="file" name="dataset_file" accept=".json,.csv" required style="margin-bottom: 15px; color: white;">
                    <button type="submit" name="upload_dataset" style="margin: 0;">Upload & Import</button>
                </form>
            </div>
        </div>

        <!-- RIGHT COLUMN: MANAGE / LIST QUESTIONS -->
        <div>
            <!-- ADD/EDIT FORM -->
            <div class="admin-card">
                <h3 id="form-title">📝 Add to Question Bank</h3>
                <form method="POST" id="question-form">
                    <input type="hidden" name="id" id="q-id">
                    
                    <div class="form-row">
                        <div>
                            <label style="font-size:13px; color:#94a3b8;">Category</label>
                            <select name="category" id="q-category" required>
                                <option value="Police / SI">Police / SI</option>
                                <option value="Railway">Railway</option>
                                <option value="Banking">Banking</option>
                                <option value="State Government Groups">State Govt Groups (Group 1, 2)</option>
                                <option value="UPSC">UPSC</option>
                                <option value="SSC">SSC</option>
                                <option value="School">School</option>
                                <option value="College">College</option>
                                <option value="Competitive Exams">General Competitive</option>
                            </select>
                        </div>
                        <div>
                            <label style="font-size:13px; color:#94a3b8;">Difficulty</label>
                            <select name="difficulty" id="q-difficulty" required>
                                <option value="Easy">Easy</option>
                                <option value="Medium" selected>Medium</option>
                                <option value="Hard">Hard</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-row">
                        <div>
                            <label style="font-size:13px; color:#94a3b8;">Subject</label>
                            <input type="text" name="subject" id="q-subject" placeholder="e.g. Indian History" required style="margin: 5px 0 15px 0;">
                        </div>
                        <div>
                            <label style="font-size:13px; color:#94a3b8;">Topic</label>
                            <input type="text" name="topic" id="q-topic" placeholder="e.g. Mughal Empire" required style="margin: 5px 0 15px 0;">
                        </div>
                    </div>

                    <label style="font-size:13px; color:#94a3b8;">Question Text</label>
                    <input type="text" name="question" id="q-text" placeholder="Who built the Taj Mahal?" required style="margin: 5px 0 15px 0;">

                    <div class="form-row">
                        <div>
                            <label style="font-size:13px; color:#94a3b8;">Option A</label>
                            <input type="text" name="option_a" id="q-opta" required style="margin: 5px 0 15px 0;">
                        </div>
                        <div>
                            <label style="font-size:13px; color:#94a3b8;">Option B</label>
                            <input type="text" name="option_b" id="q-optb" required style="margin: 5px 0 15px 0;">
                        </div>
                    </div>

                    <div class="form-row">
                        <div>
                            <label style="font-size:13px; color:#94a3b8;">Option C</label>
                            <input type="text" name="option_c" id="q-optc" required style="margin: 5px 0 15px 0;">
                        </div>
                        <div>
                            <label style="font-size:13px; color:#94a3b8;">Option D</label>
                            <input type="text" name="option_d" id="q-optd" required style="margin: 5px 0 15px 0;">
                        </div>
                    </div>

                    <div class="form-row">
                        <div>
                            <label style="font-size:13px; color:#94a3b8;">Correct Answer</label>
                            <select name="correct_answer" id="q-correct" required style="margin: 5px 0 15px 0;">
                                <option value="A">A</option>
                                <option value="B">B</option>
                                <option value="C">C</option>
                                <option value="D">D</option>
                            </select>
                        </div>
                        <div>
                            <label style="font-size:13px; color:#94a3b8;">Language</label>
                            <select name="language" id="q-language" required style="margin: 5px 0 15px 0;">
                                <option value="English">English</option>
                                <option value="Telugu">Telugu</option>
                                <option value="Hindi">Hindi</option>
                            </select>
                        </div>
                    </div>

                    <label style="font-size:13px; color:#94a3b8;">Explanation</label>
                    <input type="text" name="explanation" id="q-explanation" placeholder="Explanation of correct answer" required style="margin: 5px 0 15px 0;">

                    <div style="display: flex; gap: 15px;">
                        <button type="submit" name="add_question" id="btn-save" style="margin: 0;">Save Question</button>
                        <button type="button" onclick="resetForm()" class="secondary" style="margin: 0;">Cancel</button>
                    </div>
                </form>
            </div>

            <!-- QUESTIONS LIST -->
            <div class="admin-card">
                <h3>📚 Question Repository (Latest 50)</h3>
                <div class="q-list">
                    <?php if ($questions_list && $questions_list->num_rows > 0): ?>
                        <?php while ($q = $questions_list->fetch_assoc()): ?>
                            <div class="q-item">
                                <div class="meta">
                                    <span><?php echo htmlspecialchars($q['exam_category']); ?> &raquo; <?php echo htmlspecialchars($q['subject']); ?> (<?php echo htmlspecialchars($q['language'] ?? 'English'); ?>)</span>
                                    <span>[<?php echo htmlspecialchars($q['difficulty']); ?>]</span>
                                </div>
                                <div style="font-weight: 600; margin-bottom: 8px; color: white;">
                                    <?php echo htmlspecialchars($q['question']); ?>
                                </div>
                                <div style="color: #94a3b8; font-size: 13px; margin-bottom: 10px;">
                                    A: <?php echo htmlspecialchars($q['option_a']); ?> | 
                                    B: <?php echo htmlspecialchars($q['option_b']); ?> | 
                                    C: <?php echo htmlspecialchars($q['option_c']); ?> | 
                                    D: <?php echo htmlspecialchars($q['option_d']); ?>
                                    <br>
                                    <strong>Correct: <?php echo htmlspecialchars($q['correct_answer']); ?></strong>
                                </div>
                                <div class="actions">
                                    <button onclick="editQuestion(<?php echo htmlspecialchars(json_encode($q)); ?>)" class="btn-small" style="background:#4f46e5;">✏️ Edit</button>
                                    <a href="admin_ai.php?delete=<?php echo $q['id']; ?>" onclick="return confirm('Are you sure?')" class="btn btn-secondary btn-small" style="background:rgba(239, 68, 68, 0.15); border-color:#ef4444; color:#f87171;">🗑️ Delete</a>
                                </div>
                            </div>
                        <?php endwhile; ?>
                    <?php else: ?>
                        <p style="color: #94a3b8; text-align: center; font-size: 14px;">No questions found in Question Bank. Generate some or upload a dataset.</p>
                    <?php endif; ?>
                </div>
            </div>
        </div>
    </div>

    <script>
        function editQuestion(q) {
            document.getElementById('form-title').innerText = "📝 Edit Question #" + q.id;
            document.getElementById('q-id').value = q.id;
            document.getElementById('q-category').value = q.exam_category || q.category;
            document.getElementById('q-difficulty').value = q.difficulty;
            document.getElementById('q-subject').value = q.subject;
            document.getElementById('q-topic').value = q.topic;
            document.getElementById('q-text').value = q.question;
            document.getElementById('q-opta').value = q.option_a;
            document.getElementById('q-optb').value = q.option_b;
            document.getElementById('q-optc').value = q.option_c;
            document.getElementById('q-optd').value = q.option_d;
            document.getElementById('q-correct').value = q.correct_answer;
            if (document.getElementById('q-language') && q.language) {
                document.getElementById('q-language').value = q.language;
            }
            document.getElementById('q-explanation').value = q.explanation;
            
            let btn = document.getElementById('btn-save');
            btn.name = "edit_question";
            btn.innerText = "Update Question";
        }

        function resetForm() {
            document.getElementById('form-title').innerText = "📝 Add to Question Bank";
            document.getElementById('question-form').reset();
            document.getElementById('q-id').value = "";
            let btn = document.getElementById('btn-save');
            btn.name = "add_question";
            btn.innerText = "Save Question";
        }
    </script>
</body>
</html>
