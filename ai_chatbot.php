<?php
session_start();
include "db.php";

if (!isset($_SESSION['username'])) {
    header("Location: login.html");
    exit();
}
if (!isset($_SESSION['user_id'])) $_SESSION['user_id'] = 0;

$username = $_SESSION['username'];
$displayName = $username;
if (strpos($displayName, '@') !== false) {
    $parts = explode('@', $displayName);
    $displayName = $parts[0];
}

$total_exams = 0;
$user_id = intval($_SESSION['user_id']);
if ($user_id > 0) {
    $q_stats = $conn->query("SELECT COUNT(*) as count FROM generation_logs WHERE user_id = $user_id");
    if ($q_stats) {
        $row = $q_stats->fetch_assoc();
        $total_exams = intval($row['count']);
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AI Study Assistant — StudyApp</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
            --bg:          #07091a;
            --panel:       rgba(15, 20, 45, 0.55);
            --border:      rgba(255,255,255,0.07);
            --accent:      #6366f1;
            --accent2:     #8b5cf6;
            --green:       #10b981;
            --red:         #ef4444;
            --amber:       #f59e0b;
            --text:        #e2e8f0;
            --muted:       #94a3b8;
            --bubble-bot:  rgba(99,102,241,0.09);
            --bubble-user: linear-gradient(135deg,#4f46e5,#7c3aed);
        }

        body {
            font-family: 'Inter', sans-serif;
            background: radial-gradient(circle at 20% 10%, rgba(99,102,241,0.15) 0%, transparent 50%),
                        radial-gradient(circle at 80% 80%, rgba(139,92,246,0.12) 0%, transparent 50%),
                        var(--bg);
            color: var(--text);
            height: 100vh;
            overflow: hidden;
            display: flex;
            flex-direction: column;
        }

        /* ── TOPBAR ─────────────────────────────────────────── */
        .topbar {
            height: 64px;
            background: rgba(7,9,26,0.85);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid var(--border);
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0 28px;
            flex-shrink: 0;
            z-index: 50;
        }
        .topbar-left { display: flex; align-items: center; gap: 12px; }
        .topbar-logo {
            display: flex;
            align-items: center;
            gap: 10px;
            text-decoration: none;
        }
        .logo-icon {
            width: 38px; height: 38px;
            background: linear-gradient(135deg, var(--accent), var(--accent2));
            border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-size: 18px;
        }
        .logo-text { font-size: 16px; font-weight: 700; color: white; }
        .logo-badge {
            font-size: 10px; font-weight: 700;
            background: linear-gradient(135deg,var(--accent),var(--accent2));
            padding: 2px 8px; border-radius: 20px; color: white;
            letter-spacing: 0.05em; text-transform: uppercase;
        }
        .topbar-right { display: flex; gap: 10px; align-items: center; }
        .btn-topbar {
            padding: 8px 16px; border-radius: 10px; font-size: 13px;
            font-weight: 600; cursor: pointer; border: none; text-decoration: none;
            transition: all 0.2s;
        }
        .btn-topbar.secondary {
            background: rgba(255,255,255,0.05);
            border: 1px solid var(--border); color: var(--muted);
        }
        .btn-topbar.secondary:hover { background: rgba(255,255,255,0.1); color: white; }

        /* ── MAIN GRID ──────────────────────────────────────── */
        .main-grid {
            display: grid;
            grid-template-columns: 400px 1fr;
            height: calc(100vh - 64px);
            overflow: hidden;
        }
        @media (max-width: 900px) {
            .main-grid { grid-template-columns: 1fr; }
            .workspace-panel { display: none; }
        }

        /* ── CHAT PANEL ─────────────────────────────────────── */
        .chat-panel {
            background: rgba(10,14,35,0.5);
            border-right: 1px solid var(--border);
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }

        .chat-feed {
            flex: 1;
            overflow-y: auto;
            padding: 20px 18px;
            display: flex;
            flex-direction: column;
            gap: 14px;
            scroll-behavior: smooth;
        }
        .chat-feed::-webkit-scrollbar { width: 4px; }
        .chat-feed::-webkit-scrollbar-track { background: transparent; }
        .chat-feed::-webkit-scrollbar-thumb { background: rgba(255,255,255,0.1); border-radius: 10px; }

        /* Message Row */
        .msg-row { display: flex; gap: 10px; align-items: flex-end; animation: msgIn 0.3s ease-out; }
        .msg-row.user { flex-direction: row-reverse; }
        @keyframes msgIn {
            from { opacity: 0; transform: translateY(12px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        .avatar {
            width: 32px; height: 32px; border-radius: 50%; flex-shrink: 0;
            display: flex; align-items: center; justify-content: center; font-size: 14px;
        }
        .avatar.bot { background: linear-gradient(135deg,var(--accent),var(--accent2)); }
        .avatar.user { background: linear-gradient(135deg,#7c3aed,#db2777); }

        .bubble {
            max-width: 82%;
            padding: 12px 16px;
            border-radius: 18px;
            font-size: 13.5px;
            line-height: 1.65;
        }
        .bubble.bot {
            background: var(--bubble-bot);
            border: 1px solid rgba(99,102,241,0.2);
            color: var(--text);
            border-bottom-left-radius: 5px;
        }
        .bubble.user {
            background: var(--bubble-user);
            color: white;
            border-bottom-right-radius: 5px;
        }
        .bubble-meta {
            font-size: 10px;
            color: var(--muted);
            margin-top: 4px;
            text-align: right;
        }
        .msg-row.bot .bubble-meta { text-align: left; }

        /* Markdown in bubbles */
        .bubble h3, .bubble h4 {
            color: #c4b5fd;
            font-size: 13px;
            font-weight: 700;
            margin: 10px 0 5px 0;
        }
        .bubble strong { color: white; font-weight: 700; }
        .bubble em { color: #cbd5e1; font-style: italic; }
        .bubble blockquote {
            border-left: 3px solid var(--accent);
            padding: 6px 10px;
            margin: 6px 0;
            background: rgba(99,102,241,0.06);
            border-radius: 0 8px 8px 0;
            color: #94a3b8;
            font-size: 12.5px;
        }
        .bubble ul, .bubble ol {
            padding-left: 18px;
            display: flex;
            flex-direction: column;
            gap: 4px;
        }
        .bubble li { color: #cbd5e1; }
        .bubble code {
            font-family: 'Courier New', monospace;
            background: rgba(0,0,0,0.3);
            padding: 2px 6px;
            border-radius: 4px;
            font-size: 12px;
            color: #7dd3fc;
        }
        .bubble pre {
            background: rgba(0,0,0,0.4);
            border: 1px solid rgba(255,255,255,0.06);
            border-radius: 8px;
            padding: 12px;
            overflow-x: auto;
            margin: 8px 0;
        }
        .bubble pre code {
            background: none;
            padding: 0;
            color: #86efac;
            font-size: 12px;
            white-space: pre;
        }

        /* CBT Start Button */
        .cbt-launch-btn {
            display: inline-flex; align-items: center; gap: 8px;
            margin-top: 10px;
            background: linear-gradient(135deg, #059669, #10b981);
            color: white; border: none; border-radius: 12px;
            padding: 11px 20px; font-size: 13px; font-weight: 700;
            cursor: pointer; transition: all 0.2s;
            box-shadow: 0 4px 15px rgba(16,185,129,0.3);
        }
        .cbt-launch-btn:hover { transform: translateY(-2px); box-shadow: 0 6px 20px rgba(16,185,129,0.4); }

        /* ── TYPING INDICATOR ───────────────────────────────── */
        .typing-indicator { display: flex; align-items: center; gap: 10px; padding: 4px 0; }
        .typing-dots { display: flex; gap: 4px; }
        .typing-dot {
            width: 7px; height: 7px; border-radius: 50%;
            background: var(--accent);
            animation: typingPulse 1.2s ease-in-out infinite;
        }
        .typing-dot:nth-child(2) { animation-delay: 0.2s; }
        .typing-dot:nth-child(3) { animation-delay: 0.4s; }
        @keyframes typingPulse {
            0%,80%,100% { transform: scale(0.6); opacity: 0.4; }
            40%          { transform: scale(1.0); opacity: 1; }
        }
        .typing-text { font-size: 12px; color: var(--muted); }

        /* ── CHIPS (suggestions) ────────────────────────────── */
        .chips-bar {
            padding: 8px 16px;
            border-top: 1px solid var(--border);
            display: flex; gap: 7px; overflow-x: auto;
            background: rgba(7,9,26,0.3);
        }
        .chips-bar::-webkit-scrollbar { height: 3px; }
        .chips-bar::-webkit-scrollbar-thumb { background: var(--border); }

        .chip {
            background: rgba(255,255,255,0.04);
            border: 1px solid var(--border);
            border-radius: 20px;
            padding: 5px 13px;
            font-size: 11.5px;
            color: var(--muted);
            cursor: pointer;
            white-space: nowrap;
            transition: all 0.2s;
            flex-shrink: 0;
        }
        .chip:hover, .chip.active {
            background: rgba(99,102,241,0.15);
            border-color: rgba(99,102,241,0.45);
            color: #c4b5fd;
        }

        /* ── INPUT BOX ──────────────────────────────────────── */
        .input-area {
            padding: 14px 16px;
            border-top: 1px solid var(--border);
            background: rgba(7,9,26,0.6);
        }
        .input-row {
            display: flex; gap: 8px; align-items: flex-end;
        }
        .input-box {
            flex: 1;
            background: rgba(255,255,255,0.15);
            border: 1px solid rgba(255,255,255,0.4);
            border-radius: 14px;
            padding: 10px 14px;
            color: white;
            font-size: 13.5px;
            font-family: 'Inter', sans-serif;
            outline: none;
            resize: none;
            max-height: 100px;
            overflow-y: auto;
            line-height: 1.5;
            transition: border-color 0.2s;
        }
        .input-box:focus { border-color: var(--accent); background: rgba(255,255,255,0.2); }
        .input-box::placeholder { color: rgba(255,255,255,0.7); }

        .btn-icon {
            width: 42px; height: 42px; border-radius: 12px;
            border: none; cursor: pointer;
            display: flex; align-items: center; justify-content: center;
            font-size: 18px; transition: all 0.2s; flex-shrink: 0;
        }
        .btn-send {
            background: linear-gradient(135deg,var(--accent),var(--accent2));
            color: white;
            box-shadow: 0 4px 12px rgba(99,102,241,0.35);
        }
        .btn-send:hover { transform: scale(1.08); }
        .btn-send:disabled { opacity: 0.5; transform: none; }
        .btn-voice {
            background: rgba(255,255,255,0.05);
            border: 1px solid var(--border);
            color: var(--muted);
        }
        .btn-voice:hover { background: rgba(239,68,68,0.1); color: #ef4444; border-color: #ef4444; }
        .btn-voice.listening { background: rgba(239,68,68,0.15); color: #ef4444; border-color: #ef4444; animation: pulse 1s infinite; }
        @keyframes pulse { 0%,100%{ box-shadow:0 0 0 0 rgba(239,68,68,0.4); } 50%{ box-shadow:0 0 0 6px rgba(239,68,68,0); } }

        .btn-clear {
            background: rgba(255,255,255,0.04);
            border: 1px solid var(--border);
            color: var(--muted);
        }
        .btn-clear:hover { background: rgba(239,68,68,0.1); color: #f87171; border-color: rgba(239,68,68,0.3); }

        /* ── WORKSPACE PANEL ────────────────────────────────── */
        .workspace-panel {
            padding: 24px;
            overflow-y: auto;
            background: transparent;
        }
        .workspace-panel::-webkit-scrollbar { width: 4px; }
        .workspace-panel::-webkit-scrollbar-thumb { background: var(--border); }

        .glass-card {
            background: rgba(15,20,50,0.55);
            backdrop-filter: blur(20px);
            border: 1px solid var(--border);
            border-radius: 22px;
            padding: 28px;
            min-height: calc(100vh - 64px - 48px);
            box-shadow: 0 8px 32px rgba(0,0,0,0.3);
        }

        .wmodule { display: none; animation: fadeUp 0.4s ease-out; }
        .wmodule.active { display: block; }
        @keyframes fadeUp {
            from { opacity: 0; transform: translateY(16px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        /* Stats grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit,minmax(140px,1fr));
            gap: 14px; margin: 20px 0;
        }
        .stat-card {
            background: rgba(255,255,255,0.02);
            border: 1px solid var(--border);
            border-radius: 14px; padding: 18px; text-align: center;
        }
        .stat-value {
            font-size: 28px; font-weight: 800;
            background: linear-gradient(135deg,var(--accent),var(--accent2));
            -webkit-background-clip: text; -webkit-text-fill-color: transparent;
        }
        .stat-label { font-size: 12px; color: var(--muted); margin-top: 4px; }

        /* How-to card */
        .how-to {
            background: rgba(255,255,255,0.02);
            border: 1px solid var(--border);
            border-radius: 14px; padding: 18px;
            font-size: 13px; color: var(--muted); line-height: 1.7;
        }
        .how-to h4 { color: white; font-size: 13px; margin-bottom: 8px; }
        .how-to ul { padding-left: 18px; }
        .how-to li { margin-bottom: 6px; }
        .how-to strong { color: var(--text); }

        /* Explanation */
        .explanation-body {
            background: rgba(99,102,241,0.05);
            border-left: 4px solid var(--accent);
            border-radius: 0 12px 12px 0;
            padding: 18px; margin-top: 14px;
            font-size: 13.5px; line-height: 1.8;
            color: var(--text);
        }

        /* CBT */
        .cbt-header {
            display: flex; justify-content: space-between; align-items: center;
            border-bottom: 1px solid var(--border); padding-bottom: 14px; margin-bottom: 22px;
        }
        .cbt-timer {
            font-size: 15px; font-weight: 700; color: var(--amber);
            background: rgba(245,158,11,0.1); padding: 6px 14px;
            border-radius: 20px; border: 1px solid rgba(245,158,11,0.25);
        }
        .cbt-progress { font-size: 13px; font-weight: 600; color: #818cf8; margin-bottom: 10px; }
        .cbt-question { font-size: 17px; font-weight: 700; color: white; margin-bottom: 24px; line-height: 1.5; }
        .option-btn {
            display: block; width: 100%;
            background: rgba(255,255,255,0.02);
            border: 1px solid rgba(255,255,255,0.06);
            border-radius: 12px; padding: 14px 18px;
            text-align: left; color: var(--muted);
            font-size: 14px; cursor: pointer; margin-bottom: 10px;
            transition: all 0.2s; font-family: 'Inter', sans-serif;
        }
        .option-btn:hover { background: rgba(99,102,241,0.08); border-color: rgba(99,102,241,0.3); color: white; transform: translateX(3px); }
        .option-btn.selected { background: rgba(99,102,241,0.2); border-color: var(--accent); color: white; font-weight: 600; }
        .option-btn.correct  { background: rgba(16,185,129,0.15); border-color: var(--green); color: white; }
        .option-btn.wrong    { background: rgba(239,68,68,0.12); border-color: var(--red); color: white; }
        .cbt-nav { display: flex; justify-content: space-between; margin-top: 26px; gap: 12px; }
        .cbt-btn {
            padding: 11px 24px; border-radius: 12px; font-size: 13px; font-weight: 600;
            cursor: pointer; border: none; transition: all 0.2s; font-family: 'Inter', sans-serif;
        }
        .cbt-btn.secondary {
            background: rgba(255,255,255,0.05);
            border: 1px solid var(--border); color: var(--muted);
        }
        .cbt-btn.secondary:hover { background: rgba(255,255,255,0.1); color: white; }
        .cbt-btn.primary {
            background: linear-gradient(135deg,var(--accent),var(--accent2)); color: white;
            box-shadow: 0 4px 12px rgba(99,102,241,0.3);
        }
        .cbt-btn.primary:hover { transform: translateY(-1px); box-shadow: 0 6px 18px rgba(99,102,241,0.4); }
        .cbt-btn.success {
            background: linear-gradient(135deg,#059669,#10b981); color: white;
        }
        .cbt-btn.success:hover { transform: translateY(-1px); }
        .cbt-btn:disabled { opacity: 0.5; cursor: not-allowed; transform: none !important; }

        /* Results */
        .score-display {
            text-align: center; padding: 24px 0;
            font-size: 72px; font-weight: 800;
            background: linear-gradient(135deg,#10b981,#34d399);
            -webkit-background-clip: text; -webkit-text-fill-color: transparent;
        }
        .review-scroller { max-height: 350px; overflow-y: auto; margin-top: 16px; padding-right: 6px; }
        .review-scroller::-webkit-scrollbar { width: 4px; }
        .review-item {
            background: rgba(255,255,255,0.02); border: 1px solid var(--border);
            border-radius: 12px; padding: 16px; margin-bottom: 12px;
        }
        .review-item.correct { border-left: 4px solid var(--green); }
        .review-item.wrong   { border-left: 4px solid var(--red); }

        /* Section title */
        .section-title {
            font-size: 18px; font-weight: 700; color: white;
            display: flex; align-items: center; gap: 10px; margin-bottom: 6px;
        }
        .section-sub { font-size: 13px; color: var(--muted); margin-bottom: 20px; }

        .action-row { display: flex; gap: 10px; flex-wrap: wrap; margin-top: 22px; }
        .action-btn {
            padding: 10px 20px; border-radius: 12px; font-size: 13px; font-weight: 600;
            cursor: pointer; border: none; transition: all 0.2s; font-family: 'Inter', sans-serif;
        }
        .action-btn.ghost { background: rgba(255,255,255,0.04); border: 1px solid var(--border); color: var(--muted); }
        .action-btn.ghost:hover { background: rgba(255,255,255,0.1); color: white; }
        .action-btn.indigo { background: linear-gradient(135deg,var(--accent),var(--accent2)); color: white; }
        .action-btn.indigo:hover { transform: translateY(-1px); }

        /* Intent badge */
        .intent-badge {
            display: inline-block;
            font-size: 10px; font-weight: 700; letter-spacing: 0.06em;
            padding: 2px 8px; border-radius: 8px; text-transform: uppercase;
            margin-bottom: 5px;
        }
        .intent-badge.doubt { background: rgba(99,102,241,0.15); color: #818cf8; }
        .intent-badge.exam  { background: rgba(16,185,129,0.12); color: #6ee7b7; }
        .intent-badge.math  { background: rgba(245,158,11,0.12); color: #fcd34d; }
        .intent-badge.code  { background: rgba(96,165,250,0.12); color: #93c5fd; }
    </style>
</head>
<body>

<!-- TOPBAR -->
<div class="topbar">
    <div class="topbar-left">
        <a href="dashboard.php" class="topbar-logo">
            <div class="logo-icon">🤖</div>
            <span class="logo-text">StudyApp AI</span>
        </a>
        <span class="logo-badge">NLP Powered</span>
    </div>
    <div class="topbar-right">
        <span style="font-size:13px;color:var(--muted);">Welcome, <strong style="color:white"><?php echo htmlspecialchars($displayName); ?></strong></span>
        <a href="dashboard.php" class="btn-topbar secondary">🏠 Dashboard</a>
    </div>
</div>

<!-- MAIN -->
<div class="main-grid">

    <!-- LEFT: CHAT PANEL -->
    <div class="chat-panel">
        <div class="chat-feed" id="chat-feed">
            <?php
            $history_query = $conn->query("SELECT role, content, created_at FROM chat_history WHERE user_id = $user_id AND session_id = '$session_id' ORDER BY id ASC");
            if ($history_query && $history_query->num_rows > 0) {
                while ($row = $history_query->fetch_assoc()) {
                    $is_bot = $row['role'] === 'bot';
                    $role_class = $is_bot ? 'bot' : 'user';
                    $avatar = $is_bot ? '🤖' : '👤';
                    $time = date("h:i A", strtotime($row['created_at']));
                    // For bot, we need to allow markdown rendering if implemented on frontend, but for now we do simple formatting
                    $content = htmlspecialchars($row['content']);
                    if ($is_bot) {
                        // Simple markdown-ish conversion for bold and lists
                        $content = preg_replace('/\*\*(.*?)\*\*/', '<strong>$1</strong>', $content);
                        $content = preg_replace('/### (.*)/', '<h3>$1</h3>', $content);
                        $content = nl2br($content);
                    } else {
                        $content = nl2br($content);
                    }
                    
                    echo '<div class="msg-row ' . $role_class . '">';
                    echo '  <div class="avatar ' . $role_class . '">' . $avatar . '</div>';
                    echo '  <div>';
                    echo '    <div class="bubble ' . $role_class . '">' . $content . '</div>';
                    echo '    <div class="bubble-meta">' . $time . '</div>';
                    echo '  </div>';
                    echo '</div>';
                }
            } else {
            ?>
            <!-- Welcome bubble -->
            <div class="msg-row bot">
                <div class="avatar bot">🤖</div>
                <div>
                    <div class="bubble bot" id="welcome-bubble">
                        <div class="intent-badge doubt">AI Assistant</div>
                        <div id="welcome-text">
                            Hello, <strong><?php echo htmlspecialchars($displayName); ?></strong>! 👋<br><br>
                            I'm your <strong>AI Coach</strong>.<br><br>
                            I am dedicated to helping you manage your studies. I can:<br>
                            • 📅 <strong>Create Study Timetables</strong> (e.g., "Make a timetable for maths tomorrow")<br>
                            • 📝 <strong>Generate Practice MCQs</strong> (e.g., "Give me 10 questions on probability")<br>
                            • 📊 <strong>Track Your Progress</strong><br>
                            • 🧠 <strong>Answer Study Questions</strong><br><br>
                            <em>Type anything below to start managing your studies! ✨</em>
                        </div>
                    </div>
                    <div class="bubble-meta" id="welcome-time"></div>
                </div>
            </div>
            <?php } ?>
        </div>

        <!-- Suggestion chips removed as per request -->

        <!-- Input -->
        <div class="input-area">
            <div class="input-row">
                <button class="btn-icon btn-clear" onclick="clearChat()" title="Clear chat">🗑️</button>
                <textarea
                    id="chat-input"
                    class="input-box"
                    rows="1"
                    placeholder="Ask anything — concepts, quizzes, math, code..."
                    onkeydown="handleKey(event)"
                    oninput="autoResize(this)"
                ></textarea>
                <button class="btn-icon btn-voice" id="btn-voice" onclick="toggleVoice()" title="Voice input">🎤</button>
                <button class="btn-icon btn-send" id="btn-send" onclick="sendChat()" title="Send">➤</button>
            </div>
        </div>
    </div>

    <!-- RIGHT: WORKSPACE -->
    <div class="workspace-panel">
        <div class="glass-card">

            <!-- MODULE 1: Welcome Dashboard -->
            <div class="wmodule active" id="mod-welcome">
                <div class="section-title">🎓 Study Dashboard</div>
                <div class="section-sub">Your interactive AI-powered study hub</div>

                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-value">🔥 1</div>
                        <div class="stat-label">Study Streak</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value" id="stat-exams"><?php echo $total_exams; ?></div>
                        <div class="stat-label">Exams Generated</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value" style="color: #34d399;">Live</div>
                        <div class="stat-label">AI Status</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value">LLaMA</div>
                        <div class="stat-label">3.3 — 70B Model</div>
                    </div>
                </div>

                <div class="how-to">
                    <h4>💡 How to Use the AI Study Assistant</h4>
                    <ul>
                        <li><strong>Ask Doubts:</strong> "What is the OSI model?", "Explain quantum computing", "What caused World War II?"</li>
                        <li><strong>Take Exams:</strong> "Give me 10 questions on Indian Polity" → CBT mode launches on the right!</li>
                        <li><strong>Solve Math:</strong> "Solve 2x² - 5x + 3 = 0", "Integrate sin(x)"</li>
                        <li><strong>Code Help:</strong> "Write Python quicksort", "Debug this Java code", "Explain recursion"</li>
                        <li><strong>Set Difficulty:</strong> Add "easy", "medium", or "hard" to any question request</li>
                        <li><strong>Language:</strong> Add "in Telugu" or "in Hindi" to get responses in your language</li>
                    </ul>
                </div>
            </div>

            <!-- MODULE 2: Explanation -->
            <div class="wmodule" id="mod-explain">
                <div class="section-title" id="explain-title">💡 Concept Explanation</div>
                <div class="section-sub" id="explain-sub">AI-powered detailed explanation</div>
                <div class="explanation-body" id="explain-body"></div>
                <div class="action-row">
                    <button class="action-btn ghost" onclick="showModule('mod-welcome')">← Back</button>
                    <button class="action-btn indigo" onclick="askFollowUp()">Ask Follow-up</button>
                </div>
            </div>

            <!-- MODULE 3: CBT Exam -->
            <div class="wmodule" id="mod-cbt">
                <div class="cbt-header">
                    <div>
                        <div class="section-title" id="cbt-title" style="margin-bottom:2px;">📝 Practice Exam</div>
                        <div class="section-sub" id="cbt-sub" style="margin:0;">Custom CBT Session</div>
                    </div>
                    <div class="cbt-timer" id="cbt-timer">⏱ 10:00</div>
                </div>

                <div class="cbt-progress" id="cbt-progress">Question 1 of 10</div>
                <div class="cbt-question" id="cbt-question">Loading...</div>
                <div id="cbt-options"></div>

                <div class="cbt-nav">
                    <button class="cbt-btn secondary" id="btn-prev" onclick="cbtPrev()">← Previous</button>
                    <button class="cbt-btn primary"   id="btn-next" onclick="cbtNext()">Next →</button>
                    <button class="cbt-btn success"   id="btn-submit" onclick="cbtSubmit()" style="display:none;">✅ Submit</button>
                </div>
            </div>

            <!-- MODULE 4: Results -->
            <div class="wmodule" id="mod-results">
                <div class="section-title">📊 Exam Results</div>
                <div class="section-sub">Detailed performance breakdown</div>

                <div class="score-display" id="score-display">0%</div>

                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-value" id="res-total">0</div>
                        <div class="stat-label">Total Questions</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value" id="res-correct" style="color:#34d399;">0</div>
                        <div class="stat-label">Correct</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value" id="res-wrong" style="color:#f87171;">0</div>
                        <div class="stat-label">Incorrect</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value" id="res-skipped" style="color:#fbbf24;">0</div>
                        <div class="stat-label">Skipped</div>
                    </div>
                </div>

                <h4 style="color:white;margin:18px 0 10px 0;">📋 Answer Review</h4>
                <div class="review-scroller" id="res-review"></div>

                <div class="action-row">
                    <button class="action-btn ghost" onclick="showModule('mod-welcome')">← Dashboard</button>
                    <button class="action-btn ghost" onclick="askWeakSpots()">🧠 Ask about weak spots</button>
                    <button class="action-btn indigo" onclick="generateMore()">➕ More Questions</button>
                </div>
            </div>

        </div>
    </div>

</div><!-- /main-grid -->

<script>
/* ─── STATE ──────────────────────────────────────────────── */
let questions   = [];
let answers     = [];
let cbtIdx      = 0;
let cbtTimer    = null;
let cbtSecs     = 600;
let accQs       = [];
let isLoading   = false;
let recognition = null;
let isListening = false;

/* ─── INIT ───────────────────────────────────────────────── */
document.getElementById('welcome-time').textContent = 'Just now';

/* ─── TEXTAREA AUTO RESIZE ────────────────────────────────── */
function autoResize(el) {
    el.style.height = 'auto';
    el.style.height = Math.min(el.scrollHeight, 100) + 'px';
}

/* ─── KEY HANDLER ─────────────────────────────────────────── */
function handleKey(e) {
    if (e.key === 'Enter' && !e.shiftKey) {
        e.preventDefault();
        sendChat();
    }
}

/* ─── CHIP SELECTION ─────────────────────────────────────── */
function useChip(text) {
    document.getElementById('chat-input').value = text;
    sendChat();
}

/* ─── MODULE SWITCHER ────────────────────────────────────── */
function showModule(id) {
    document.querySelectorAll('.wmodule').forEach(m => m.classList.remove('active'));
    document.getElementById(id).classList.add('active');
}

/* ─── MARKDOWN RENDERER ──────────────────────────────────── */
function renderMarkdown(text) {
    if (!text) return '';
    let html = text
        // Escape < >
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        // Code blocks ```
        .replace(/```(\w*)\n?([\s\S]*?)```/g, (_, lang, code) =>
            `<pre><code>${code.trim()}</code></pre>`)
        // Inline code `text`
        .replace(/`([^`]+)`/g, '<code>$1</code>')
        // ### Heading
        .replace(/^### (.+)$/gm, '<h3>$1</h3>')
        // ## Heading
        .replace(/^## (.+)$/gm, '<h4>$1</h4>')
        // > blockquote
        .replace(/^&gt; (.+)$/gm, '<blockquote>$1</blockquote>')
        // **bold**
        .replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>')
        // *italic*
        .replace(/\*(.+?)\*/g, '<em>$1</em>')
        // Numbered list  1.
        .replace(/^\d+\.\s+(.+)$/gm, '<li>$1</li>')
        // Bullet list  -
        .replace(/^[-•]\s+(.+)$/gm, '<li>$1</li>')
        // Wrap consecutive <li> in <ul>
        .replace(/(<li>.*<\/li>\n?)+/g, m => `<ul>${m}</ul>`)
        // Line breaks
        .replace(/\n{2,}/g, '<br><br>')
        .replace(/\n/g, '<br>');
    return html;
}

/* ─── APPEND MESSAGE ─────────────────────────────────────── */
function getTime() {
    return new Date().toLocaleTimeString('en-IN', { hour:'2-digit', minute:'2-digit' });
}

function appendMsg(text, sender, intent = '', extraBtn = null) {
    const feed = document.getElementById('chat-feed');
    const row  = document.createElement('div');
    row.className = `msg-row ${sender}`;

    const avatar = document.createElement('div');
    avatar.className = `avatar ${sender}`;
    avatar.textContent = sender === 'bot' ? '🤖' : '👤';

    const wrap = document.createElement('div');

    const bubble = document.createElement('div');
    bubble.className = `bubble ${sender}`;

    // Intent badge for bot
    if (sender === 'bot' && intent) {
        const badge = document.createElement('div');
        badge.className = `intent-badge ${intent.toLowerCase()}`;
        const labels = { DOUBT:'Explanation', EXAM:'Exam Mode', MATH:'Math Solver', CODING:'Code', GREETING:'Greeting' };
        badge.textContent = labels[intent] || intent;
        bubble.appendChild(badge);
    }

    const content = document.createElement('div');
    content.innerHTML = sender === 'bot' ? renderMarkdown(text) : escapeHtml(text);
    bubble.appendChild(content);

    if (extraBtn) bubble.appendChild(extraBtn);

    const meta = document.createElement('div');
    meta.className = 'bubble-meta';
    meta.textContent = getTime();

    wrap.appendChild(bubble);
    wrap.appendChild(meta);
    row.appendChild(avatar);
    row.appendChild(wrap);
    feed.appendChild(row);
    feed.scrollTop = feed.scrollHeight;

    return bubble;
}

function escapeHtml(text) {
    return text.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
}

/* ─── TYPING INDICATOR ───────────────────────────────────── */
let typingEl = null;
function showTyping(label = 'AI is thinking') {
    removeTyping();
    const feed = document.getElementById('chat-feed');
    typingEl = document.createElement('div');
    typingEl.className = 'msg-row bot';
    typingEl.id = 'typing-row';
    typingEl.innerHTML = `
        <div class="avatar bot">🤖</div>
        <div>
            <div class="bubble bot">
                <div class="typing-indicator">
                    <div class="typing-dots">
                        <div class="typing-dot"></div>
                        <div class="typing-dot"></div>
                        <div class="typing-dot"></div>
                    </div>
                    <span class="typing-text">${label}...</span>
                </div>
            </div>
        </div>`;
    feed.appendChild(typingEl);
    feed.scrollTop = feed.scrollHeight;
}
function removeTyping() {
    const el = document.getElementById('typing-row');
    if (el) el.remove();
    typingEl = null;
}

/* ─── SEND CHAT ──────────────────────────────────────────── */
function sendChat() {
    const input = document.getElementById('chat-input');
    const text  = input.value.trim();
    if (!text || isLoading) return;

    appendMsg(text, 'user');
    input.value = '';
    input.style.height = 'auto';

    accQs = [];
    executeRequest(text, 0, 0);
}

function executeRequest(text, offset, totalReq) {
    isLoading = true;
    document.getElementById('btn-send').disabled = true;

    // Detect intent hint for spinner label
    const ml = text.toLowerCase();
    let spinLabel = 'AI is thinking';
    if (/quiz|exam|question|mcq|test/.test(ml)) spinLabel = 'Generating questions';
    else if (/solve|calculate|equation/.test(ml)) spinLabel = 'Solving math';
    else if (/code|program|write/.test(ml)) spinLabel = 'Writing code';

    showTyping(totalReq > 0 ? `Generating questions (${offset}/${totalReq})` : spinLabel);

    fetch('api/ai_chat.php', {
        method: 'POST',
        credentials: 'same-origin',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ message: text, offset, total_requested: totalReq, batch_size: 25 })
    })
    .then(r => r.json())
    .then(data => {
        removeTyping();
        if (!data.success) {
            appendMsg(data.reply || '⚠️ Something went wrong. Please try again.', 'bot', '');
            done();
            return;
        }

        if (data.intent === 'EXAM') {
            if (data.questions?.length) accQs = accQs.concat(data.questions);

            const nextOffset = data.next_offset;
            const totalR     = data.total_requested;

            if (nextOffset < totalR && data.questions?.length) {
                // Append partial message
                if (offset === 0) appendMsg(data.reply, 'bot', 'EXAM');
                executeRequest(text, nextOffset, totalR);
            } else {
                appendMsg(data.reply, 'bot', 'EXAM');
                if (accQs.length > 0) {
                    const btn = makeLaunchBtn(accQs, data.topic || 'AI Practice');
                    document.querySelector('.chat-feed .msg-row.bot:last-child .bubble').appendChild(btn);
                    bootCBT(accQs);
                } else {
                    appendMsg('⚠️ No questions were generated. Try specifying a different subject or topic.', 'bot');
                }
                done();
            }
        } else {
            appendMsg(data.reply, 'bot', data.intent || 'DOUBT');

            // Show explanation in workspace panel too
            if (data.intent === 'DOUBT' || data.intent === 'MATH' || data.intent === 'CODING') {
                document.getElementById('explain-title').textContent =
                    data.intent === 'MATH' ? '🔢 Math Solution'
                  : data.intent === 'CODING' ? '💻 Code'
                  : `💡 ${data.topic || 'Explanation'}`;
                document.getElementById('explain-sub').textContent =
                    `Topic: ${data.topic || 'General'} | Powered by LLaMA 3.3 70B`;
                document.getElementById('explain-body').innerHTML = renderMarkdown(data.reply);
                showModule('mod-explain');
            }
            done();
        }
    })
    .catch(err => {
        removeTyping();
        appendMsg('❌ Cannot connect to server. Make sure XAMPP (Apache + MySQL) is running.', 'bot');
        console.error(err);
        done();
    });
}

function done() {
    isLoading = false;
    document.getElementById('btn-send').disabled = false;
    document.getElementById('chat-input').focus();
}

function makeLaunchBtn(qs, title) {
    const btn = document.createElement('button');
    btn.className = 'cbt-launch-btn';
    btn.innerHTML = '🚀 Start CBT Exam Now';
    btn.onclick = () => bootCBT(qs);
    return btn;
}

/* ─── CLEAR CHAT ─────────────────────────────────────────── */
function clearChat() {
    fetch('api/ai_chat.php', {
        method: 'POST',
        credentials: 'same-origin',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ action: 'clear', message: 'clear' })
    }).then(() => {
        const feed = document.getElementById('chat-feed');
        feed.innerHTML = '';
        appendMsg('🧠 Memory cleared! Starting fresh. Ask me anything!', 'bot', 'GREETING');
        showModule('mod-welcome');
    });
}

/* ─── VOICE INPUT ────────────────────────────────────────── */
function toggleVoice() {
    if (!('webkitSpeechRecognition' in window) && !('SpeechRecognition' in window)) {
        alert('Voice input is not supported in your browser. Try Chrome.');
        return;
    }
    if (isListening) {
        recognition?.stop();
        return;
    }
    const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
    recognition = new SpeechRecognition();
    recognition.lang = 'en-IN';
    recognition.interimResults = false;
    recognition.onstart = () => {
        isListening = true;
        document.getElementById('btn-voice').classList.add('listening');
        document.getElementById('btn-voice').textContent = '🔴';
    };
    recognition.onresult = (e) => {
        const transcript = e.results[0][0].transcript;
        document.getElementById('chat-input').value = transcript;
        sendChat();
    };
    recognition.onend = () => {
        isListening = false;
        document.getElementById('btn-voice').classList.remove('listening');
        document.getElementById('btn-voice').textContent = '🎤';
    };
    recognition.onerror = () => {
        isListening = false;
        document.getElementById('btn-voice').classList.remove('listening');
        document.getElementById('btn-voice').textContent = '🎤';
    };
    recognition.start();
}

/* ─── CBT EXAM ───────────────────────────────────────────── */
function bootCBT(qs) {
    questions = qs;
    answers   = new Array(qs.length).fill(null);
    cbtIdx    = 0;
    cbtSecs   = qs.length * 90; // 90 sec per question

    // Update stats
    const el = document.getElementById('stat-exams');
    el.textContent = (parseInt(el.textContent) || 0) + 1;

    // Set title
    const first = qs[0];
    document.getElementById('cbt-title').textContent = `📝 ${first.subject || 'Practice'} Exam`;
    document.getElementById('cbt-sub').textContent   = `${first.topic || 'Custom'} · ${qs.length} Questions`;

    clearInterval(cbtTimer);
    updateTimer();
    cbtTimer = setInterval(() => {
        cbtSecs--;
        updateTimer();
        if (cbtSecs <= 0) {
            clearInterval(cbtTimer);
            appendMsg("⏰ Time's up! Auto-submitting your exam...", 'bot');
            cbtSubmit();
        }
    }, 1000);

    showCBTQ(0);
    showModule('mod-cbt');
}

function updateTimer() {
    const m = Math.floor(cbtSecs / 60).toString().padStart(2,'0');
    const s = (cbtSecs % 60).toString().padStart(2,'0');
    const el = document.getElementById('cbt-timer');
    el.textContent = `⏱ ${m}:${s}`;
    el.style.color = cbtSecs < 60 ? 'var(--red)' : 'var(--amber)';
}

function showCBTQ(idx) {
    cbtIdx = idx;
    const q   = questions[idx];
    const tot = questions.length;

    document.getElementById('cbt-progress').textContent = `Question ${idx + 1} of ${tot}`;
    document.getElementById('cbt-question').textContent = q.question;

    const opts = [
        { key:'A', text: q.option_a },
        { key:'B', text: q.option_b },
        { key:'C', text: q.option_c },
        { key:'D', text: q.option_d },
    ];
    const cont = document.getElementById('cbt-options');
    cont.innerHTML = '';
    opts.forEach(o => {
        const btn = document.createElement('button');
        btn.className = 'option-btn' + (answers[idx] === o.key ? ' selected' : '');
        btn.innerHTML = `<strong>${o.key}.</strong> ${o.text}`;
        btn.onclick   = () => selectOpt(o.key);
        cont.appendChild(btn);
    });

    document.getElementById('btn-prev').style.visibility = idx === 0 ? 'hidden' : 'visible';
    document.getElementById('btn-next').style.display    = idx === tot - 1 ? 'none' : 'inline-block';
    document.getElementById('btn-submit').style.display  = idx === tot - 1 ? 'inline-block' : 'none';
}

function selectOpt(key) {
    answers[cbtIdx] = key;
    document.querySelectorAll('#cbt-options .option-btn').forEach((btn, i) => {
        const k = ['A','B','C','D'][i];
        btn.className = 'option-btn' + (k === key ? ' selected' : '');
    });
}

function cbtPrev() { if (cbtIdx > 0) showCBTQ(cbtIdx - 1); }
function cbtNext() { if (cbtIdx < questions.length - 1) showCBTQ(cbtIdx + 1); }

function cbtSubmit() {
    clearInterval(cbtTimer);

    let correct = 0, wrong = 0, skipped = 0;
    let reviewHTML = '';

    questions.forEach((q, i) => {
        const ua = answers[i];
        const isCorrect = ua === q.correct_answer;
        const isSkipped = !ua;

        if (isSkipped) skipped++;
        else if (isCorrect) correct++;
        else wrong++;

        reviewHTML += `
            <div class="review-item ${isSkipped ? '' : isCorrect ? 'correct' : 'wrong'}">
                <div style="font-weight:700;color:white;margin-bottom:7px;">Q${i+1}: ${q.question}</div>
                <div style="font-size:12.5px;color:var(--muted);margin-bottom:8px;">
                    Your Answer: <strong style="color:${isSkipped?'var(--amber)':isCorrect?'var(--green)':'var(--red)'}">
                        ${ua || 'Skipped'}
                    </strong>
                    &nbsp;|&nbsp;
                    Correct: <strong style="color:var(--green)">${q.correct_answer}</strong>
                </div>
                <div style="font-size:12.5px;color:var(--muted);background:rgba(0,0,0,0.2);
                     padding:10px;border-radius:8px;">
                    <strong>Explanation:</strong> ${q.explanation || 'No explanation available.'}
                </div>
            </div>`;
    });

    const pct = Math.round((correct / questions.length) * 100);

    document.getElementById('score-display').textContent  = `${pct}%`;
    document.getElementById('res-total').textContent      = questions.length;
    document.getElementById('res-correct').textContent    = correct;
    document.getElementById('res-wrong').textContent      = wrong;
    document.getElementById('res-skipped').textContent    = skipped;
    document.getElementById('res-review').innerHTML       = reviewHTML;
    showModule('mod-results');

    const emoji = pct >= 80 ? '🎉' : pct >= 60 ? '👍' : '💪';
    appendMsg(
        `${emoji} Exam complete! You scored **${pct}%** (${correct}/${questions.length} correct).\n\nReview your answers on the right panel. Keep practicing!`,
        'bot', 'EXAM'
    );
}

/* ─── RESULT ACTIONS ─────────────────────────────────────── */
function generateMore() {
    accQs = [];
    const lastQ = questions[0];
    const topic = lastQ?.subject || 'General';
    executeRequest(`Give me 25 more questions on ${topic}`, 0, 25);
}

function askWeakSpots() {
    const wrongTopics = [];
    questions.forEach((q, i) => {
        if (answers[i] !== q.correct_answer) wrongTopics.push(q.topic || q.subject);
    });
    const unique = [...new Set(wrongTopics)];
    if (unique.length > 0) {
        document.getElementById('chat-input').value = `Explain in detail: ${unique[0]}`;
        sendChat();
    } else {
        document.getElementById('chat-input').value = 'Give me harder questions on the same topic!';
        sendChat();
    }
}

function askFollowUp() {
    document.getElementById('chat-input').focus();
}

/* ─── GENERATE MORE ──────────────────────────────────────── */
document.getElementById('chips-bar').addEventListener('click', () => {});
</script>
</body>
</html>
