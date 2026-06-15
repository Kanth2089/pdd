<?php

include "db.php";

$category = $_POST['category'];

$book_name = $_POST['book_name'];

$book_link = $_POST['book_link'];

$sql = "INSERT INTO books(category,book_name,book_link)

VALUES('$category','$book_name','$book_link')";

if($conn->query($sql)==TRUE){

echo "

<h2>
Book Added Successfully
</h2>

<a href='admin.html'>
Go Back
</a>

";

}

?>