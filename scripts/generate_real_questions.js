const mysql = require('mysql2/promise');

const CATEGORIES = ['Police', 'Banking', 'Railway', 'SSC', 'Groups', 'TSPSC', 'APPSC', 'UPSC'];
const TOTAL_QUESTIONS_PER_CATEGORY = 120; // Generate 120 per category

async function fetchTrivia(limit, retries = 3) {
    for (let i = 0; i < retries; i++) {
        try {
            const res = await fetch(`https://the-trivia-api.com/v2/questions?limit=${limit}`);
            if (!res.ok) throw new Error("Failed to fetch");
            return await res.json();
        } catch (e) {
            console.log("Fetch failed, retrying...");
            await new Promise(r => setTimeout(r, 1000));
        }
    }
    return [];
}

function shuffleArray(array) {
    for (let i = array.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [array[i], array[j]] = [array[j], array[i]];
    }
    return array;
}

async function run() {
    const db = await mysql.createConnection({
        host: '127.0.0.1',
        user: 'root',
        password: '',
        database: 'pdd'
    });

    // Clear table for fresh start
    await db.query("TRUNCATE TABLE exam_questions");
    console.log("Table truncated.");

    for (const category of CATEGORIES) {
        console.log(`\n=== Generating questions for ${category} ===`);
        let inserted = 0;
        
        while (inserted < TOTAL_QUESTIONS_PER_CATEGORY) {
            const batch = await fetchTrivia(Math.min(50, TOTAL_QUESTIONS_PER_CATEGORY - inserted + 10));
            if (batch.length === 0) {
                console.log("API returned no questions, waiting...");
                await new Promise(r => setTimeout(r, 2000));
                continue;
            }

            for (const q of batch) {
                if (inserted >= TOTAL_QUESTIONS_PER_CATEGORY) break;

                const questionText = q.question.text;
                const correctAnswer = q.correctAnswer;
                let options = [...q.incorrectAnswers, correctAnswer];
                options = shuffleArray(options);

                // Ensure we have exactly 4 options
                if (options.length < 4) continue;
                
                let diff = q.difficulty || 'medium';
                let subject = q.category || 'General Knowledge';
                subject = subject.replace(/_/g, ' '); // society_and_culture -> society and culture

                const optA = options[0];
                const optB = options[1];
                const optC = options[2];
                const optD = options[3];
                const explanation = `The correct answer is ${correctAnswer}.`;

                try {
                    await db.execute(
                        'INSERT INTO exam_questions (category, subject, question, option_a, option_b, option_c, option_d, correct_answer, explanation, difficulty) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                        [category, subject, questionText, optA, optB, optC, optD, correctAnswer, explanation, diff]
                    );
                    inserted++;
                } catch (e) {
                    console.error("Insert error:", e.message);
                }
            }
            console.log(`Progress for ${category}: ${inserted}/${TOTAL_QUESTIONS_PER_CATEGORY}`);
        }
        console.log(`Finished ${category}. Total generated: ${inserted}`);
    }

    await db.end();
    console.log("\nALL DONE!");
}

run();
