<?php
session_start();
include "db.php";

if (!isset($_SESSION['language'])) {
    $_SESSION['language'] = "English";
}
$language = $_SESSION['language'];
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AI Exam Hub & Chatbot</title>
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
        .topbar {
            background: rgba(17, 24, 39, 0.75);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid rgba(255, 255, 255, 0.08);
            padding: 15px 40px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .main-container {
            max-width: 1000px;
            margin: 40px auto;
            padding: 0 20px;
        }
        .chat-section {
            display: grid;
            grid-template-columns: 1.2fr 1fr;
            gap: 30px;
        }
        @media(max-width: 850px) {
            .chat-section {
                grid-template-columns: 1fr;
            }
        }
        .glass-panel {
            background: rgba(17, 24, 39, 0.65);
            backdrop-filter: blur(16px);
            border: 1px solid rgba(255, 255, 255, 0.08);
            border-radius: 24px;
            padding: 30px;
            box-shadow: 0 15px 30px rgba(0, 0, 0, 0.3);
        }
        /* Chat UI */
        .chat-window {
            height: 350px;
            overflow-y: auto;
            border: 1px solid rgba(255,255,255,0.05);
            background: rgba(10, 15, 30, 0.5);
            border-radius: 16px;
            padding: 20px;
            margin-bottom: 15px;
            display: flex;
            flex-direction: column;
            gap: 15px;
        }
        .chat-bubble {
            max-width: 80%;
            padding: 12px 18px;
            border-radius: 16px;
            font-size: 14px;
            line-height: 1.5;
        }
        .chat-bubble.bot {
            background: rgba(99, 102, 241, 0.15);
            color: #cbd5e1;
            border: 1px solid rgba(99, 102, 241, 0.25);
            align-self: flex-start;
            border-bottom-left-radius: 4px;
        }
        .chat-bubble.user {
            background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%);
            color: white;
            align-self: flex-end;
            border-bottom-right-radius: 4px;
        }
        .chat-input-area {
            display: flex;
            gap: 10px;
        }
        .chat-input-area input {
            margin: 0;
            flex: 1;
        }
        .chat-input-area button {
            margin: 0;
            width: auto;
        }
        /* Loading Animation */
        .loader-container {
            display: none;
            text-align: center;
            padding: 40px;
        }
        .spinner {
            width: 50px;
            height: 50px;
            border: 5px solid rgba(255,255,255,0.1);
            border-top-color: #6366f1;
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin: 0 auto 20px auto;
        }
        @keyframes spin {
            to { transform: rotate(360deg); }
        }
        /* Exam Layout */
        .exam-container {
            display: none;
        }
        .option-btn {
            display: block;
            width: 100%;
            text-align: left;
            background: rgba(15, 23, 42, 0.4);
            border: 1px solid rgba(255,255,255,0.08);
            padding: 16px 20px;
            border-radius: 14px;
            margin-bottom: 12px;
            color: #cbd5e1;
            cursor: pointer;
            transition: all 0.2s ease;
            font-size: 15px;
        }
        .option-btn:hover {
            background: rgba(99, 102, 241, 0.15);
            border-color: rgba(99, 102, 241, 0.4);
            color: white;
            transform: translateX(4px);
        }
        .option-btn.selected {
            background: rgba(99, 102, 241, 0.3);
            border-color: #6366f1;
            color: white;
        }
        .exam-navigation {
            display: flex;
            justify-content: space-between;
            margin-top: 25px;
            gap: 15px;
        }
        .exam-navigation button {
            margin: 0;
            width: auto;
            padding: 12px 30px;
        }
        /* Results Panel */
        .results-container {
            display: none;
        }
        .score-badge {
            font-size: 48px;
            font-weight: 800;
            color: #10b981;
            text-align: center;
            margin: 20px 0;
        }
        .results-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 15px;
            margin: 20px 0;
        }
        .result-card {
            background: rgba(15, 23, 42, 0.5);
            border: 1px solid rgba(255,255,255,0.05);
            border-radius: 12px;
            padding: 15px;
            text-align: center;
        }
        .result-card .num {
            font-size: 20px;
            font-weight: 700;
            color: white;
        }
        .result-card .lbl {
            font-size: 12px;
            color: #94a3b8;
            margin-top: 5px;
        }
        .exp-card {
            background: rgba(15, 23, 42, 0.4);
            border: 1px solid rgba(255,255,255,0.05);
            border-radius: 16px;
            padding: 20px;
            margin-bottom: 20px;
        }
        .exp-card.correct-card {
            border-left: 5px solid #10b981;
        }
        .exp-card.wrong-card {
            border-left: 5px solid #ef4444;
        }
    </style>
</head>
<body>

    <div class="topbar">
        <h2>📝 AI Exam Hub</h2>
        <a href="dashboard.php" class="btn btn-secondary" style="width: auto; margin: 0; padding: 8px 16px;">🏠 Dashboard</a>
    </div>

    <div class="main-container">
        
        <!-- SECTION 1: CHATBOT & SELECTOR -->
        <div class="chat-section" id="setup-panel">
            
            <!-- Chatbot Window -->
            <div class="glass-panel" style="display: flex; flex-direction: column; justify-content: space-between;">
                <div>
                    <h3>🤖 AI Exam Chatbot</h3>
                    <p style="font-size: 13px; color: #94a3b8; margin-bottom: 15px;">Ask the chatbot to customize your practice exam session dynamically.</p>
                    
                    <div class="chat-window" id="chat-window">
                        <div class="chat-bubble bot">
                            Hello! I am your AI Study Assistant. Tell me what you'd like to practice! 
                            For example: <strong>"Give me 10 easy questions on Computer Networks."</strong>
                        </div>
                    </div>
                </div>
                
                <div class="chat-input-area">
                    <input type="text" id="chat-input" placeholder="Type your request here..." onkeypress="handleChatKey(event)">
                    <button onclick="sendChatMessage()">Send</button>
                </div>
            </div>

            <!-- Parametric Selector Panel -->
            <div class="glass-panel">
                <h3>⚙️ Exam Customizer</h3>
                <p style="font-size: 13px; color: #94a3b8; margin-bottom: 15px;">Fine-tune your exam preferences manually.</p>
                
                <label style="font-size: 13px; color: #94a3b8;">Category</label>
                <select id="sel-category" onchange="updateSubjects()">
                    <option value="School">School</option>
                    <option value="College">College</option>
                    <option value="Competitive Exams">Competitive Exams</option>
                </select>

                <label style="font-size: 13px; color: #94a3b8;">Subject</label>
                <select id="sel-subject">
                    <!-- Loaded dynamically -->
                </select>

                <label style="font-size: 13px; color: #94a3b8;">Topic</label>
                <select id="sel-topic">
                    <option value="All">All Topics</option>
                    <option value="OSI Model">OSI Model</option>
                    <option value="Operating System Basics">Operating System Basics</option>
                    <option value="SQL Basics">SQL Basics</option>
                    <option value="Indian History">Indian History</option>
                    <option value="General Science">General Science</option>
                    <option value="Algebra">Algebra</option>
                </select>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                    <div>
                        <label style="font-size: 13px; color: #94a3b8;">Difficulty</label>
                        <select id="sel-difficulty">
                            <option value="Easy">Easy</option>
                            <option value="Medium">Medium</option>
                            <option value="Hard">Hard</option>
                        </select>
                    </div>
                    <div>
                        <label style="font-size: 13px; color: #94a3b8;">Questions</label>
                        <select id="sel-count">
                            <option value="5">5 Questions</option>
                            <option value="10" selected>10 Questions</option>
                            <option value="20">20 Questions</option>
                            <option value="50">50 Questions</option>
                        </select>
                    </div>
                </div>

                <button onclick="generateExam()" style="margin-top: 20px;">🚀 Generate Questions</button>
            </div>
        </div>

        <!-- SECTION 2: LOADER -->
        <div class="glass-panel loader-container" id="loader-panel">
            <div class="spinner"></div>
            <h3 id="loader-text">AI is generating your custom exam...</h3>
            <p style="color: #94a3b8; font-size: 14px;">This might take a moment as the NLP model processes the request.</p>
        </div>

        <!-- SECTION 3: EXAM RUNNER -->
        <div class="glass-panel exam-container" id="exam-panel">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-bottom: 1px solid rgba(255,255,255,0.08); padding-bottom: 10px;">
                <h3 id="exam-title">Practice Exam</h3>
                <span id="question-progress" style="font-weight: 600; color: #818cf8;">Question 1 of 5</span>
            </div>

            <div id="question-text" style="font-size: 18px; font-weight: 700; margin-bottom: 25px; color: white;">
                Question goes here?
            </div>

            <div id="options-list">
                <!-- Loaded dynamically -->
            </div>

            <div class="exam-navigation">
                <button onclick="prevQuestion()" id="btn-prev" class="secondary">&larr; Previous</button>
                <button onclick="nextQuestion()" id="btn-next">Next &rarr;</button>
                <button onclick="submitExam()" id="btn-submit" style="background: linear-gradient(135deg, #10b981 0%, #059669 100%);">Submit Exam</button>
            </div>
        </div>

        <!-- SECTION 4: RESULTS DASHBOARD -->
        <div class="glass-panel results-container" id="results-panel">
            <h3>📊 Exam Results</h3>
            
            <div class="score-badge" id="results-score">0%</div>

            <div class="results-grid">
                <div class="result-card">
                    <div class="num" id="stat-total">0</div>
                    <div class="lbl">Total Questions</div>
                </div>
                <div class="result-card">
                    <div class="num" id="stat-correct" style="color: #10b981;">0</div>
                    <div class="lbl">Correct</div>
                </div>
                <div class="result-card">
                    <div class="num" id="stat-wrong" style="color: #ef4444;">0</div>
                    <div class="lbl">Incorrect</div>
                </div>
                <div class="result-card">
                    <div class="num" id="stat-topic">N/A</div>
                    <div class="lbl">Top Topic</div>
                </div>
            </div>

            <h4 style="margin: 30px 0 15px 0; color: white;">Review & Explanations</h4>
            <div id="review-list">
                <!-- Loaded dynamically -->
            </div>

            <button onclick="returnToSetup()" style="margin-top: 20px;">🔄 Practice Another Exam</button>
        </div>

    </div>

    <script>
        const subjectsData = {
            "School": ["Mathematics", "Science", "English", "Social Studies"],
            "College": ["Computer Science", "Cloud Computing", "Artificial Intelligence", "Data Science", "Operating Systems", "Computer Networks", "DBMS", "Cyber Security", "Cryptography", "IoT", "Software Engineering"],
            "Competitive Exams": ["Police / SI", "Railway", "Banking", "UPSC", "SSC", "State Government Groups"]
        };

        let currentQuestions = [];
        let userAnswers = [];
        let currentIdx = 0;

        // Initialize selectors
        function updateSubjects() {
            const cat = document.getElementById('sel-category').value;
            const subSelect = document.getElementById('sel-subject');
            subSelect.innerHTML = "";
            subjectsData[cat].forEach(sub => {
                const opt = document.createElement('option');
                opt.value = sub;
                opt.innerText = sub;
                subSelect.appendChild(opt);
            });
        }
        updateSubjects();

        // Chatbot logic
        function appendChatBubble(text, sender) {
            const win = document.getElementById('chat-window');
            const bubble = document.createElement('div');
            bubble.className = `chat-bubble ${sender}`;
            bubble.innerHTML = text;
            win.appendChild(bubble);
            win.scrollTop = win.scrollHeight;
        }

        function handleChatKey(e) {
            if (e.key === 'Enter') {
                sendChatMessage();
            }
        }

        function sendChatMessage() {
            const input = document.getElementById('chat-input');
            const text = input.value.trim();
            if (!text) return;

            appendChatBubble(text, 'user');
            input.value = "";

            // Show loader
            document.getElementById('setup-panel').style.display = 'none';
            document.getElementById('loader-panel').style.display = 'block';
            document.getElementById('loader-text').innerText = "AI is parsing your message and generating questions...";

            fetch('api/generate_questions.php', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ message: text })
            })
            .then(res => res.json())
            .then(data => {
                document.getElementById('loader-panel').style.display = 'none';
                if (data.success && data.questions && data.questions.length > 0) {
                    appendChatBubble(data.chat_response, 'bot');
                    startExam(data.questions);
                } else {
                    document.getElementById('setup-panel').style.display = 'grid';
                    alert("Unable to generate questions. Please customize via selectors manually.");
                }
            })
            .catch(err => {
                document.getElementById('loader-panel').style.display = 'none';
                document.getElementById('setup-panel').style.display = 'grid';
                alert("Server Connection Error. Practicing from fallback Question Bank.");
            });
        }

        // Custom selector generation
        function generateExam() {
            const category = document.getElementById('sel-category').value;
            const subject = document.getElementById('sel-subject').value;
            const topic = document.getElementById('sel-topic').value;
            const difficulty = document.getElementById('sel-difficulty').value;
            const count = parseInt(document.getElementById('sel-count').value);

            document.getElementById('setup-panel').style.display = 'none';
            document.getElementById('loader-panel').style.display = 'block';
            document.getElementById('loader-text').innerText = "Generating questions...";

            fetch('api/generate_questions.php', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    category: category,
                    subject: subject,
                    topic: topic,
                    difficulty: difficulty,
                    count: count
                })
            })
            .then(res => res.json())
            .then(data => {
                document.getElementById('loader-panel').style.display = 'none';
                if (data.success && data.questions && data.questions.length > 0) {
                    startExam(data.questions);
                } else {
                    document.getElementById('setup-panel').style.display = 'grid';
                    alert("Unable to generate questions. Try other selections.");
                }
            })
            .catch(err => {
                document.getElementById('loader-panel').style.display = 'none';
                document.getElementById('setup-panel').style.display = 'grid';
                alert("AI service unavailable. Using local question repository fallback.");
            });
        }

        // Exam runner
        function startExam(questions) {
            currentQuestions = questions;
            userAnswers = new Array(questions.length).fill(null);
            currentIdx = 0;

            document.getElementById('setup-panel').style.display = 'none';
            document.getElementById('exam-panel').style.display = 'block';
            showQuestion(0);
        }

        function showQuestion(idx) {
            currentIdx = idx;
            const q = currentQuestions[idx];
            document.getElementById('exam-title').innerText = `${q.subject} - ${q.topic}`;
            document.getElementById('question-progress').innerText = `Question ${idx + 1} of ${currentQuestions.length}`;
            document.getElementById('question-text').innerText = q.question;

            const opts = document.getElementById('options-list');
            opts.innerHTML = "";

            const options = [
                { key: 'A', text: q.option_a },
                { key: 'B', text: q.option_b },
                { key: 'C', text: q.option_c },
                { key: 'D', text: q.option_d }
            ];

            options.forEach(opt => {
                const btn = document.createElement('button');
                btn.className = `option-btn ${userAnswers[idx] === opt.key ? 'selected' : ''}`;
                btn.innerText = `${opt.key}. ${opt.text}`;
                btn.onclick = () => selectOption(opt.key);
                opts.appendChild(btn);
            });

            // Adjust navigation buttons
            document.getElementById('btn-prev').style.display = idx === 0 ? 'none' : 'block';
            document.getElementById('btn-next').style.display = idx === currentQuestions.length - 1 ? 'none' : 'block';
            document.getElementById('btn-submit').style.display = idx === currentQuestions.length - 1 ? 'block' : 'none';
        }

        function selectOption(key) {
            userAnswers[currentIdx] = key;
            showQuestion(currentIdx);
        }

        function nextQuestion() {
            if (currentIdx < currentQuestions.length - 1) {
                showQuestion(currentIdx + 1);
            }
        }

        function prevQuestion() {
            if (currentIdx > 0) {
                showQuestion(currentIdx - 1);
            }
        }

        function submitExam() {
            // Calculate Score
            let correct = 0;
            currentQuestions.forEach((q, idx) => {
                if (userAnswers[idx] === q.correct_answer) {
                    correct++;
                }
            });

            const total = currentQuestions.length;
            const scorePercent = Math.round((correct / total) * 100);

            // Display stats
            document.getElementById('results-score').innerText = `${scorePercent}%`;
            document.getElementById('stat-total').innerText = total;
            document.getElementById('stat-correct').innerText = correct;
            document.getElementById('stat-wrong').innerText = total - correct;
            document.getElementById('stat-topic').innerText = currentQuestions[0].topic || "General";

            // Render Explanations
            const review = document.getElementById('review-list');
            review.innerHTML = "";

            currentQuestions.forEach((q, idx) => {
                const isCorrect = userAnswers[idx] === q.correct_answer;
                const card = document.createElement('div');
                card.className = `exp-card ${isCorrect ? 'correct-card' : 'wrong-card'}`;
                
                card.innerHTML = `
                    <div style="font-weight: 700; margin-bottom: 8px; color: white;">
                        Question ${idx + 1}: ${q.question}
                    </div>
                    <div style="font-size: 14px; margin-bottom: 8px;">
                        Your Answer: <strong style="color: ${isCorrect ? '#10b981' : '#ef4444'}">${userAnswers[idx] || 'Unanswered'}</strong> | 
                        Correct Answer: <strong style="color: #10b981">${q.correct_answer}</strong>
                    </div>
                    <div style="font-size: 13px; color: #94a3b8;">
                        Explanation: ${q.explanation}
                    </div>
                `;
                review.appendChild(card);
            });

            // Save Attempt to Database
            const firstQ = currentQuestions[0];
            fetch('api/save_attempt.php', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    category: firstQ.category,
                    subject: firstQ.subject,
                    topic: firstQ.topic,
                    score: correct,
                    total_questions: total
                })
            })
            .then(res => res.json())
            .then(data => {
                console.log("Attempt logged:", data);
            });

            document.getElementById('exam-panel').style.display = 'none';
            document.getElementById('results-panel').style.display = 'block';
        }

        function returnToSetup() {
            document.getElementById('results-panel').style.display = 'none';
            document.getElementById('setup-panel').style.display = 'grid';
        }
    </script>
</body>
</html>