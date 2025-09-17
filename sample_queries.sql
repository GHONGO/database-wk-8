-- Query 1: Find all available books
SELECT b.title, a.first_name, a.last_name, b.copies_available
FROM books b
JOIN authors a ON b.author_id = a.author_id
WHERE b.copies_available > 0
ORDER BY b.title;

-- Query 2: Find books currently borrowed by a specific member
SELECT b.title, br.borrow_date, br.due_date
FROM borrowings br
JOIN books b ON br.book_id = b.book_id
WHERE br.member_id = 1 AND br.return_date IS NULL;

-- Query 3: Calculate total fines for overdue books
SELECT SUM(fine_amount) AS total_fines
FROM borrowings
WHERE status = 'overdue';

-- Query 4: Find the most popular books (most borrowed)
SELECT b.title, COUNT(br.borrowing_id) AS times_borrowed
FROM books b
LEFT JOIN borrowings br ON b.book_id = br.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC;

-- Query 5: Find members with currently borrowed books
SELECT m.first_name, m.last_name, m.email, COUNT(br.borrowing_id) AS books_borrowed
FROM members m
JOIN borrowings br ON m.member_id = br.member_id
WHERE br.return_date IS NULL
GROUP BY m.member_id
ORDER BY books_borrowed DESC;

-- Query 6: Using the stored procedure to borrow a book
CALL BorrowBook(1, 2, CURDATE(), 14);