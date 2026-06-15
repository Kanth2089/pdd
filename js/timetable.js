function generateTimetable() {
    let goal = document.getElementById("goal").value;
    let div = document.getElementById("timetable");

    if (goal === "") {
        alert("Please select a goal");
        return;
    }

    let html = `
    <table border="1">
    <tr>
        <th>Time</th>
        <th>Activity</th>
        <th>Subject</th>
        <th>Topic / Lesson</th>
    </tr>
    `;

    // 🔥 COMPETITIVE EXAMS (6AM – 10PM)
    if (goal === "Competitive Exams") {
        html += `
        <tr><td>6:00 - 7:00</td><td>Study</td><td>Reasoning</td><td>Coding-Decoding</td></tr>
        <tr><td>7:00 - 8:00</td><td>Study</td><td>Quant</td><td>Percentages</td></tr>
        <tr><td>8:00 - 8:30</td><td>Break</td><td>-</td><td>Breakfast</td></tr>
        <tr><td>8:30 - 9:30</td><td>Study</td><td>English</td><td>Grammar</td></tr>
        <tr><td>9:30 - 10:30</td><td>Study</td><td>GK</td><td>Current Affairs</td></tr>
        <tr><td>10:30 - 11:30</td><td>Practice</td><td>Reasoning</td><td>Seating Arrangement</td></tr>
        <tr><td>11:30 - 12:30</td><td>Practice</td><td>Quant</td><td>Time & Work</td></tr>
        <tr><td>12:30 - 1:30</td><td>Break</td><td>-</td><td>Lunch</td></tr>
        <tr><td>1:30 - 2:30</td><td>Study</td><td>English</td><td>Comprehension</td></tr>
        <tr><td>2:30 - 3:30</td><td>Study</td><td>GK</td><td>Static GK</td></tr>
        <tr><td>3:30 - 5:30</td><td>Mock Test</td><td>All</td><td>Full Length Test</td></tr>
        <tr><td>5:30 - 6:00</td><td>Break</td><td>-</td><td>Refresh</td></tr>
        <tr><td>6:00 - 7:00</td><td>Analysis</td><td>Weak Areas</td><td>Mistakes Review</td></tr>
        <tr><td>7:00 - 8:00</td><td>Revision</td><td>Reasoning</td><td>Important Questions</td></tr>
        <tr><td>8:00 - 9:00</td><td>Revision</td><td>Quant</td><td>Formulas</td></tr>
        <tr><td>9:00 - 10:00</td><td>Light Study</td><td>GK</td><td>Daily Updates</td></tr>
        `;
    }

    // 🔥 SCHOOL (8AM – 5PM)
    else if (goal === "School") {
        html += `
        <tr><td>8:00 - 9:00</td><td>Class</td><td>Math</td><td>Algebra</td></tr>
        <tr><td>9:00 - 10:00</td><td>Class</td><td>Science</td><td>Physics - Motion</td></tr>
        <tr><td>10:00 - 10:30</td><td>Break</td><td>-</td><td>Snack</td></tr>
        <tr><td>10:30 - 11:30</td><td>Class</td><td>English</td><td>Grammar</td></tr>
        <tr><td>11:30 - 12:30</td><td>Class</td><td>Social</td><td>History</td></tr>
        <tr><td>12:30 - 1:30</td><td>Break</td><td>-</td><td>Lunch</td></tr>
        <tr><td>1:30 - 2:30</td><td>Study</td><td>Math</td><td>Practice Problems</td></tr>
        <tr><td>2:30 - 3:30</td><td>Study</td><td>Science</td><td>Diagrams</td></tr>
        <tr><td>3:30 - 4:30</td><td>Homework</td><td>All</td><td>Assignments</td></tr>
        <tr><td>4:30 - 5:00</td><td>Revision</td><td>All</td><td>Daily Revision</td></tr>
        `;
    }

    // 🔥 COLLEGE (9AM – 4PM)
    else if (goal === "College") {
        html += `
        <tr><td>9:00 - 10:00</td><td>Class</td><td>Core Subject</td><td>Lecture</td></tr>
        <tr><td>10:00 - 11:00</td><td>Class</td><td>Programming</td><td>Java / C++ Basics</td></tr>
        <tr><td>11:00 - 11:30</td><td>Break</td><td>-</td><td>Snack</td></tr>
        <tr><td>11:30 - 12:30</td><td>Lab</td><td>Programming</td><td>Practical Coding</td></tr>
        <tr><td>12:30 - 1:30</td><td>Break</td><td>-</td><td>Lunch</td></tr>
        <tr><td>1:30 - 2:30</td><td>Class</td><td>Elective</td><td>Concept Learning</td></tr>
        <tr><td>2:30 - 3:30</td><td>Project</td><td>Mini Project</td><td>Development</td></tr>
        <tr><td>3:30 - 4:00</td><td>Revision</td><td>All</td><td>Notes Review</td></tr>
        `;
    }

    html += "</table>";

    div.innerHTML = html;
}