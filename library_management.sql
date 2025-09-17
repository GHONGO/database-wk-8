-- Create the database
CREATE DATABASE IF NOT EXISTS library_management;
USE library_management;

-- Table for book categories
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- Table for authors
CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    birth_date DATE,
    nationality VARCHAR(100),
    biography TEXT,
    CONSTRAINT unique_author UNIQUE (first_name, last_name)
);

-- Table for books
CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    publication_year INT,
    category_id INT,
    author_id INT NOT NULL,
    copies_available INT NOT NULL DEFAULT 1,
    total_copies INT NOT NULL DEFAULT 1,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE SET NULL,
    FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE CASCADE,
    CHECK (publication_year <= YEAR(CURDATE())),
    CHECK (copies_available >= 0 AND copies_available <= total_copies)
);

-- Table for library members
CREATE TABLE members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    membership_date DATE NOT NULL DEFAULT (CURDATE()),
    status ENUM('active', 'suspended', 'inactive') DEFAULT 'active',
    CHECK (email LIKE '%@%.%')
);

-- Table for tracking book borrowings
CREATE TABLE borrowings (
    borrowing_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    borrow_date DATE NOT NULL DEFAULT (CURDATE()),
    due_date DATE NOT NULL,
    return_date DATE,
    fine_amount DECIMAL(10, 2) DEFAULT 0.00,
    status ENUM('borrowed', 'returned', 'overdue') DEFAULT 'borrowed',
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    CHECK (due_date > borrow_date),
    CHECK (return_date IS NULL OR return_date >= borrow_date)
);

-- Insert sample data
INSERT INTO categories (category_name, description) VALUES
('Fiction', 'Imaginative literature including novels and short stories'),
('Science Fiction', 'Fiction based on imagined future scientific or technological advances'),
('Mystery', 'Stories focused on solving a puzzle or crime'),
('Biography', 'Accounts of people''s lives written by other authors');

INSERT INTO authors (first_name, last_name, birth_date, nationality) VALUES
('George', 'Orwell', '1903-06-25', 'British'),
('Isaac', 'Asimov', '1920-01-02', 'Russian-American'),
('Agatha', 'Christie', '1890-09-15', 'British'),
('Michelle', 'Obama', '1964-01-17', 'American');

INSERT INTO books (title, isbn, publication_year, category_id, author_id, copies_available, total_copies) VALUES
('1984', '978-0451524935', 1949, 1, 1, 3, 5),
('Foundation', '978-0553293357', 1951, 2, 2, 2, 3),
('Murder on the Orient Express', '978-0062693662', 1934, 3, 3, 1, 2),
('Becoming', '978-1524763138', 2018, 4, 4, 4, 4);

INSERT INTO members (first_name, last_name, email, phone, membership_date) VALUES
('John', 'Doe', 'john.doe@email.com', '555-1234', '2023-01-15'),
('Jane', 'Smith', 'jane.smith@email.com', '555-5678', '2023-02-20'),
('Robert', 'Johnson', 'robert.j@email.com', '555-9012', '2023-03-10');

INSERT INTO borrowings (book_id, member_id, borrow_date, due_date, return_date, status) VALUES
(1, 1, '2023-05-01', '2023-05-15', '2023-05-14', 'returned'),
(2, 2, '2023-05-10', '2023-05-24', NULL, 'borrowed'),
(3, 3, '2023-05-05', '2023-05-19', NULL, 'overdue');

-- Create indexes for better performance
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_author ON books(author_id);
CREATE INDEX idx_borrowings_member ON borrowings(member_id);
CREATE INDEX idx_borrowings_due_date ON borrowings(due_date);
CREATE INDEX idx_members_email ON members(email);

-- Create a view to see currently borrowed books
CREATE VIEW currently_borrowed_books AS
SELECT 
    b.title,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    br.borrow_date,
    br.due_date
FROM borrowings br
JOIN books b ON br.book_id = b.book_id
JOIN members m ON br.member_id = m.member_id
WHERE br.return_date IS NULL;

-- Create a stored procedure to borrow a book
DELIMITER //
CREATE PROCEDURE BorrowBook(
    IN p_book_id INT,
    IN p_member_id INT,
    IN p_borrow_date DATE,
    IN p_due_days INT
)
BEGIN
    DECLARE available_copies INT;
    
    -- Check available copies
    SELECT copies_available INTO available_copies 
    FROM books WHERE book_id = p_book_id;
    
    IF available_copies > 0 THEN
        -- Insert borrowing record
        INSERT INTO borrowings (book_id, member_id, borrow_date, due_date)
        VALUES (p_book_id, p_member_id, p_borrow_date, DATE_ADD(p_borrow_date, INTERVAL p_due_days DAY));
        
        -- Update available copies
        UPDATE books 
        SET copies_available = copies_available - 1 
        WHERE book_id = p_book_id;
        
        SELECT 'Book borrowed successfully' AS result;
    ELSE
        SELECT 'No copies available' AS result;
    END IF;
END //
DELIMITER ;

-- Create a trigger to update book availability when a book is returned
DELIMITER //
CREATE TRIGGER after_book_return
AFTER UPDATE ON borrowings
FOR EACH ROW
BEGIN
    IF NEW.return_date IS NOT NULL AND OLD.return_date IS NULL THEN
        UPDATE books 
        SET copies_available = copies_available + 1 
        WHERE book_id = NEW.book_id;
    END IF;
END //
DELIMITER ;