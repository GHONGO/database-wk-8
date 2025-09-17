# Library Management Database System
A comprehensive MySQL database for managing library operations including books, authors, members, and borrowing transactions.

## Database Structure

### Tables
1. `categories` - Book categories (Fiction, Science Fiction, etc.)
2. `authors` - Information about book authors
3. `books` - Details of books in the library
4. `members` - Library members information
5. `borrowings` - Tracking of book borrowings and returns

### Relationships
- One to Many: Authors to Books
- One to Many: Categories to Books
- One to Many: Members to Borrowings
- One to Many: Books to Borrowings

## Installation

1. Make sure you have MySQL installed on your system
2. Run the SQL script to create the database:
   ```bash
   mysql -u your_username -p < library_management.sql