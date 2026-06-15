let currentIndex = 0;
let questions = [];

const data = {
    "Reasoning": [
        {
            q: "2, 4, 8, 16, ?",
            options: ["18", "24", "32", "64"],
            ans: "32",
            exp: "Multiply by 2 each time."
        }
    ],

    "Quant": [
        {
            q: "20% of 150?",
            options: ["20", "25", "30", "35"],
            ans: "30",
            exp: "(20/100)*150 = 30"
        }
    ]
};

function startQuiz(subject) {
    questions = data[subject];
    currentIndex = 0;

    document.getElementById("quiz").style.display = "block";
    document.getElementById("subjectTitle").innerText = subject;

    showQuestion();
}

function showQuestion() {
    let q = questions[currentIndex];

    let html = `<h4>${q.q}</h4>`;

    q.options.forEach(opt => {
        html += `<button onclick="checkAnswer('${opt}')">${opt}</button>`;
    });

    html += `<div id="result"></div>`;
    html += `<button onclick="showExp()">Explain</button>`;
    html += `<div id="exp"></div>`;

    document.getElementById("questionBox").innerHTML = html;
}

function checkAnswer(opt) {
    let correct = questions[currentIndex].ans;

    if (opt === correct) {
        document.getElementById("result").innerHTML = "Correct ✅";
    } else {
        document.getElementById("result").innerHTML = "Wrong ❌";
    }
}

function showExp() {
    document.getElementById("exp").innerHTML =
        questions[currentIndex].exp;
}

function nextQuestion() {
    currentIndex++;

    if (currentIndex < questions.length) {
        showQuestion();
    } else {
        alert("Completed!");
    }
}

function goBack() {
    document.getElementById("quiz").style.display = "none";
}