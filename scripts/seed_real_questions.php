<?php
include __DIR__ . "/../db.php";

$categories = [
    'Police' => [
        'Police SI Practice',
        'Police Constable Practice',
        'Police Mock Test'
    ],
    'Banking' => [
        'IBPS PO Mock',
        'SBI Clerk Practice',
        'Banking Awareness'
    ],
    'Railway' => [
        'RRB NTPC Practice',
        'Group D Mock Test'
    ],
    'SSC' => [
        'SSC CGL Tier 1',
        'SSC CHSL Practice'
    ],
    'Groups' => [
        'Group 1 Mains',
        'Group 2 Prelims'
    ],
    'TSPSC' => [
        'TSPSC Group 4',
        'Telangana History'
    ],
    'APPSC' => [
        'APPSC Group 2',
        'AP Economy'
    ],
    'UPSC' => [
        'Civil Services Prelims',
        'UPSC Mains Mock'
    ]
];

// Drop old tables to ensure schema matches our logic
$conn->query("SET FOREIGN_KEY_CHECKS = 0");
$conn->query("DROP TABLE IF EXISTS exam_questions");
$conn->query("DROP TABLE IF EXISTS exams");
$conn->query("DROP TABLE IF EXISTS exam_categories");
$conn->query("SET FOREIGN_KEY_CHECKS = 1");

// Create tables
$conn->query("CREATE TABLE exam_categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
)");

$conn->query("CREATE TABLE exams (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    category_name VARCHAR(100) NOT NULL,
    exam_name VARCHAR(255) NOT NULL,
    description TEXT,
    FOREIGN KEY (category_id) REFERENCES exam_categories(id) ON DELETE CASCADE
)");

$conn->query("CREATE TABLE exam_questions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    exam_id INT NOT NULL,
    question TEXT NOT NULL,
    option_a TEXT NOT NULL,
    option_b TEXT NOT NULL,
    option_c TEXT NOT NULL,
    option_d TEXT NOT NULL,
    correct_answer TEXT NOT NULL,
    explanation TEXT,
    FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE
)");

// Base questions for each category
$base_questions = [
    'Police' => [
        ['Which article deals with the Right to Equality?', 'Article 14', 'Article 19', 'Article 21', 'Article 32', 'Article 14', 'Article 14 of the Indian Constitution deals with the Right to Equality.'],
        ['What is the minimum age to become the President of India?', '25 years', '30 years', '35 years', '40 years', '35 years', 'Article 58 prescribes 35 years as the minimum age for President.'],
        ['Who appoints the Chief Justice of India?', 'Prime Minister', 'President', 'Parliament', 'Law Minister', 'President', 'The President of India appoints the CJI under Article 124.'],
        ['Which schedule contains the anti-defection law?', '8th Schedule', '9th Schedule', '10th Schedule', '11th Schedule', '10th Schedule', 'The 10th Schedule was added by the 52nd Amendment in 1985.'],
    ],
    'Banking' => [
        ['What does Repo Rate mean?', 'Rate at which RBI lends to banks', 'Rate at which banks lend to public', 'Rate at which RBI borrows from banks', 'None of these', 'Rate at which RBI lends to banks', 'Repo Rate is the rate at which the central bank lends short-term money to commercial banks.'],
        ['Who regulates Mutual Funds in India?', 'RBI', 'SEBI', 'IRDAI', 'PFRDA', 'SEBI', 'The Securities and Exchange Board of India (SEBI) regulates mutual funds.'],
        ['What is the full form of CRR?', 'Cash Reserve Ratio', 'Credit Reserve Ratio', 'Currency Reserve Ratio', 'Current Reserve Ratio', 'Cash Reserve Ratio', 'CRR is the percentage of total deposits a bank must keep with RBI.'],
        ['Which was the first bank established in India?', 'Bank of Hindustan', 'State Bank of India', 'Punjab National Bank', 'Allahabad Bank', 'Bank of Hindustan', 'Established in 1770, it was the first bank in India.'],
    ],
    'Railway' => [
        ['When did the first passenger train run in India?', '1853', '1857', '1869', '1885', '1853', 'The first train ran between Bombay (Bori Bunder) and Thane on 16 April 1853.'],
        ['Which is the longest railway platform in the world?', 'Gorakhpur', 'Kharagpur', 'Hubballi', 'Kollam', 'Hubballi', 'Shree Siddharoodha Swamiji Hubballi station has the longest platform.'],
        ['What is the mascot of Indian Railways?', 'Bholu the Elephant', 'Shera the Tiger', 'Appu the Elephant', 'None', 'Bholu the Elephant', 'Bholu the guard elephant is the mascot of Indian Railways.'],
        ['Where is the Integral Coach Factory located?', 'Perambur', 'Kapurthala', 'Raebareli', 'Chittaranjan', 'Perambur', 'ICF is located in Perambur, Chennai.'],
    ],
    'SSC' => [
        ['Who is the author of "Arthashastra"?', 'Megasthenes', 'Chanakya', 'Kalidasa', 'Banabhatta', 'Chanakya', 'Chanakya, also known as Kautilya, wrote the Arthashastra.'],
        ['The Battle of Plassey was fought in?', '1757', '1764', '1857', '1761', '1757', 'Fought on 23 June 1757 between the British East India Company and the Nawab of Bengal.'],
        ['Which vitamin is also known as Ascorbic Acid?', 'Vitamin A', 'Vitamin B', 'Vitamin C', 'Vitamin D', 'Vitamin C', 'Vitamin C is scientifically known as ascorbic acid.'],
        ['What is the chemical formula of baking soda?', 'NaHCO3', 'Na2CO3', 'NaCl', 'NaOH', 'NaHCO3', 'Sodium bicarbonate (NaHCO3) is commonly known as baking soda.'],
    ],
    'Groups' => [
        ['When was the Indian National Congress founded?', '1885', '1905', '1915', '1947', '1885', 'Founded by A.O. Hume in December 1885.'],
        ['Who was the first Governor-General of independent India?', 'Lord Mountbatten', 'C. Rajagopalachari', 'Jawaharlal Nehru', 'Dr. Rajendra Prasad', 'Lord Mountbatten', 'Lord Mountbatten was the first Governor-General post-independence.'],
        ['Which is the longest river in Peninsular India?', 'Godavari', 'Krishna', 'Cauvery', 'Narmada', 'Godavari', 'Godavari is the longest river in South India.'],
        ['Where is the headquarters of SAARC?', 'New Delhi', 'Kathmandu', 'Dhaka', 'Colombo', 'Kathmandu', 'The South Asian Association for Regional Cooperation is headquartered in Kathmandu, Nepal.'],
    ],
    'TSPSC' => [
        ['When was Telangana state formed?', '2nd June 2014', '2nd June 2013', '1st June 2014', '1st July 2014', '2nd June 2014', 'Telangana officially became the 29th state of India on 2nd June 2014.'],
        ['Who was the first Chief Minister of Telangana?', 'K. Chandrashekar Rao', 'N. Chandrababu Naidu', 'Y. S. Rajasekhara Reddy', 'Revanth Reddy', 'K. Chandrashekar Rao', 'KCR served as the first CM of Telangana.'],
        ['Which festival is known as the floral festival of Telangana?', 'Bonalu', 'Bathukamma', 'Dasara', 'Sammakka Sarakka Jatara', 'Bathukamma', 'Bathukamma is the state floral festival celebrated during Navratri.'],
        ['What is the state bird of Telangana?', 'Indian Roller (Palapitta)', 'Peacock', 'Great Indian Bustard', 'Sparrow', 'Indian Roller (Palapitta)', 'The Indian Roller or Palapitta is the state bird of Telangana.'],
    ],
    'APPSC' => [
        ['Which is the official language of Andhra Pradesh?', 'Telugu', 'Tamil', 'Kannada', 'Hindi', 'Telugu', 'Telugu is the official language of AP.'],
        ['Who was the first Chief Minister of Andhra State?', 'Tanguturi Prakasam', 'Neelam Sanjiva Reddy', 'N. T. Rama Rao', 'Y. S. Rajasekhara Reddy', 'Tanguturi Prakasam', 'Tanguturi Prakasam Pantulu was the first CM of Andhra State in 1953.'],
        ['Which dance form originated in Andhra Pradesh?', 'Bharatanatyam', 'Kathakali', 'Kuchipudi', 'Odissi', 'Kuchipudi', 'Kuchipudi originated in the Krishna district of Andhra Pradesh.'],
        ['What is the state tree of Andhra Pradesh?', 'Banyan', 'Neem', 'Peepal', 'Mango', 'Neem', 'The Neem tree is the state tree of Andhra Pradesh.'],
    ],
    'UPSC' => [
        ['Who presides over the joint sitting of Parliament?', 'President', 'Vice-President', 'Speaker of Lok Sabha', 'Prime Minister', 'Speaker of Lok Sabha', 'Under Article 118(4), the Speaker of Lok Sabha presides over a joint sitting.'],
        ['Which article empowers the President to declare a National Emergency?', 'Article 352', 'Article 356', 'Article 360', 'Article 370', 'Article 352', 'Article 352 deals with National Emergency due to war, external aggression, or armed rebellion.'],
        ['Who is the ex-officio chairman of NITI Aayog?', 'President', 'Prime Minister', 'Finance Minister', 'Home Minister', 'Prime Minister', 'The Prime Minister serves as the ex-officio chairman of NITI Aayog.'],
        ['Which of the following is not a constitutional body?', 'Election Commission', 'Finance Commission', 'UPSC', 'NITI Aayog', 'NITI Aayog', 'NITI Aayog was created by an executive resolution, making it an extra-constitutional body.'],
    ]
];

// Fallback questions for generation
$math_templates = [
    ['What is {a} + {b}?', '{ans}', '{ans1}', '{ans2}', '{ans3}', '{ans}', 'The sum of {a} and {b} is {ans}.'],
    ['Calculate {a} * {b}.', '{ans}', '{ans1}', '{ans2}', '{ans3}', '{ans}', 'The product of {a} and {b} is {ans}.'],
    ['If x = {a} and y = {b}, what is x - y?', '{ans}', '{ans1}', '{ans2}', '{ans3}', '{ans}', '{a} minus {b} is {ans}.'],
    ['What is the square of {a}?', '{ans}', '{ans1}', '{ans2}', '{ans3}', '{ans}', 'The square of {a} is {ans}.'],
    ['Calculate {a}0% of {b}00.', '{ans}', '{ans1}', '{ans2}', '{ans3}', '{ans}', '{a}0% of {b}00 is {ans}.']
];

foreach ($categories as $cat => $exams) {
    // Insert category
    $conn->query("INSERT IGNORE INTO exam_categories (name) VALUES ('$cat')");
    $cat_id = $conn->insert_id;
    if ($cat_id == 0) {
        $res = $conn->query("SELECT id FROM exam_categories WHERE name = '$cat'");
        $cat_id = $res->fetch_assoc()['id'];
    }

    foreach ($exams as $exam) {
        $conn->query("INSERT IGNORE INTO exams (category_id, category_name, exam_name) VALUES ($cat_id, '$cat', '$exam')");
        $exam_id = $conn->insert_id;
        if ($exam_id == 0) {
            $res = $conn->query("SELECT id FROM exams WHERE exam_name = '$exam'");
            $exam_id = $res->fetch_assoc()['id'];
        }

        $base = isset($base_questions[$cat]) ? $base_questions[$cat] : $base_questions['UPSC'];
        $count = 0;
        
        // Insert base questions
        foreach ($base as $q) {
            $qt = $conn->real_escape_string($q[0]);
            $oa = $conn->real_escape_string($q[1]);
            $ob = $conn->real_escape_string($q[2]);
            $oc = $conn->real_escape_string($q[3]);
            $od = $conn->real_escape_string($q[4]);
            $ans = $conn->real_escape_string($q[5]);
            $exp = $conn->real_escape_string($q[6]);
            
            $conn->query("INSERT INTO exam_questions (exam_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation) 
                          VALUES ($exam_id, '$qt', '$oa', '$ob', '$oc', '$od', '$ans', '$exp')");
            $count++;
        }
        
        // Fill the rest with varied math/reasoning questions to reach 105 total per exam
        while ($count < 105) {
            $t = $math_templates[array_rand($math_templates)];
            $a = rand(2, 50);
            $b = rand(2, 50);
            $ans = 0;
            
            $qt = str_replace(['{a}', '{b}'], [$a, $b], $t[0]);
            if (strpos($qt, '+') !== false) $ans = $a + $b;
            elseif (strpos($qt, '*') !== false) $ans = $a * $b;
            elseif (strpos($qt, '-') !== false) $ans = $a - $b;
            elseif (strpos($qt, 'square') !== false) $ans = $a * $a;
            elseif (strpos($qt, '%') !== false) $ans = ($a * 10) / 100 * ($b * 100);
            
            $ans1 = $ans + rand(1, 10);
            $ans2 = $ans - rand(1, 10);
            $ans3 = $ans + rand(11, 20);
            
            $options = [$ans, $ans1, $ans2, $ans3];
            shuffle($options);
            
            $exp = str_replace(['{a}', '{b}', '{ans}'], [$a, $b, $ans], $t[6]);
            
            $conn->query("INSERT INTO exam_questions (exam_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation) 
                          VALUES ($exam_id, '$qt', '{$options[0]}', '{$options[1]}', '{$options[2]}', '{$options[3]}', '$ans', '$exp')");
            $count++;
        }
        echo "Seeded $count questions for Exam: $exam (Category: $cat)\n";
    }
}
echo "Database seeded successfully!\n";
?>
