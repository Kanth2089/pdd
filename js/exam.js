let questions = [];
let index = 0;

/* QUESTION DATABASE */
const db = {

    Competitive: {
        Reasoning: [
            {
                q: "2, 4, 8, 16, ?",
                options: ["18", "24", "32", "64"],
                ans: "32",
                exp: "Each number is multiplied by 2."
            },
            {
                q: "Find odd one: Dog, Cat, Car, Lion",
                options: ["Dog", "Cat", "Car", "Lion"],
                ans: "Car",
                exp: "Car is not an animal."
            }
        ],

        Quant: [
            {
                q: "20% of 150?",
                options: ["20", "25", "30", "35"],
                ans: "30",
                exp: "(20/100)*150 = 30"
            }
        ]
    },

    School: {
        Math: [
            {
                q: "5 + 7 = ?",
                options: ["10", "11", "12", "13"],
                ans: "12",
                exp: "5 + 7 = 12"
            }
        ],

        Science: [
            {
                q: "Water formula?",
                options: ["CO2", "H2O", "O2", "NaCl"],
                ans: "H2O",
                exp: "Water = H2O"
            }
        ]
    },

    College: {
        Programming: [
            {
                q: "Which is a programming language?",
                options: ["HTML", "CSS", "Java", "HTTP"],
                ans: "Java",
                exp: "Java is a programming language."
            }
        ]
    }
};

/* LOAD SUBJECTS */
function loadSubjects() {
    let goal = document.getElementById("goal").value;
    let subDiv = document.getElementById("subjects");
    subDiv.innerHTML = "";
    document.getElementById("quiz").innerHTML = "";

    if (!goal) return;

    let subjects = Object.keys(db[goal]);

    subjects.forEach(sub => {
        subDiv.innerHTML += `<button onclick="startQuiz('${goal}','${sub}')">${sub}</button>`;
    });
}

/* START QUIZ */
function startQuiz(goal, subject) {
    questions = db[goal][subject];
    index = 0;
    showQuestion();
}

/* SHOW QUESTION */
function showQuestion() {
    let q = questions[index];

    let html = `<h3>${q.q}</h3>`;

    q.options.forEach(opt => {
        html += `<button onclick="check('${opt}')">${opt}</button>`;
    });

    html += `<div id="result"></div>`;
    html += `<button onclick="showExp()">Explain</button>`;
    html += `<div id="exp"></div>`;
    html += `<br><button onclick="nextQ()">Next</button>`;

    document.getElementById("quiz").innerHTML = html;
}

/* CHECK ANSWER */
function check(opt) {
    let correct = questions[index].ans;

    if (opt === correct) {
        document.getElementById("result").innerHTML = "Correct ✅";
    } else {
        document.getElementById("result").innerHTML = "Wrong ❌";
    }
}

/* EXPLANATION */
function showExp() {
    document.getElementById("exp").innerHTML =
        questions[index].exp;
}

/* NEXT */
function nextQ() {
    index++;

    if (index < questions.length) {
        showQuestion();
    } else {
        document.getElementById("quiz").innerHTML = "<h3>Quiz Completed!</h3>";
    }
}