USE library_management;

INSERT INTO Users (user_name, email, phone, joined_on, user_status) VALUES
('Aarav Sharma', 'aarav.sharma@example.com', '9876501001', '2025-01-10', 'ACTIVE'),
('Diya Verma', 'diya.verma@example.com', '9876501002', '2025-02-14', 'ACTIVE'),
('Kabir Singh', 'kabir.singh@example.com', '9876501003', '2025-03-02', 'ACTIVE'),
('Ananya Gupta', 'ananya.gupta@example.com', '9876501004', '2025-03-18', 'ACTIVE'),
('Rohan Mehta', 'rohan.mehta@example.com', '9876501005', '2025-04-01', 'ACTIVE'),
('Isha Kapoor', 'isha.kapoor@example.com', '9876501006', '2025-04-19', 'ACTIVE'),
('Vivaan Patel', 'vivaan.patel@example.com', '9876501007', '2025-05-05', 'ACTIVE'),
('Meera Nair', 'meera.nair@example.com', '9876501008', '2025-05-21', 'ACTIVE'),
('Arjun Das', 'arjun.das@example.com', '9876501009', '2025-06-11', 'SUSPENDED'),
('Sara Khan', 'sara.khan@example.com', '9876501010', '2025-06-28', 'ACTIVE'),
('Neil Thomas', 'neil.thomas@example.com', '9876501011', '2025-07-07', 'ACTIVE'),
('Tara Joshi', 'tara.joshi@example.com', '9876501012', '2025-07-22', 'ACTIVE'),
('Dev Malhotra', 'dev.malhotra@example.com', '9876501013', '2025-08-09', 'ACTIVE'),
('Pihu Roy', 'pihu.roy@example.com', '9876501014', '2025-08-25', 'EXPIRED'),
('Aditya Bose', 'aditya.bose@example.com', '9876501015', '2025-09-12', 'ACTIVE');

INSERT INTO Authors (author_name, country) VALUES
('George Orwell', 'United Kingdom'),
('Jane Austen', 'United Kingdom'),
('Yuval Noah Harari', 'Israel'),
('Paulo Coelho', 'Brazil'),
('R. K. Narayan', 'India'),
('J. K. Rowling', 'United Kingdom'),
('A. P. J. Abdul Kalam', 'India'),
('Stephen Hawking', 'United Kingdom'),
('Chetan Bhagat', 'India'),
('Robert C. Martin', 'United States'),
('Brian W. Kernighan', 'Canada'),
('Dennis M. Ritchie', 'United States'),
('Stuart Russell', 'United Kingdom'),
('Peter Norvig', 'United States'),
('Arun Tiwari', 'India');

INSERT INTO Publishers (publisher_name, city) VALUES
('Penguin Random House', 'New York'),
('HarperCollins', 'New York'),
('Bloomsbury', 'London'),
('Rupa Publications', 'New Delhi'),
('Pearson', 'London');

INSERT INTO Categories (category_name) VALUES
('Fiction'),
('Science'),
('History'),
('Biography'),
('Technology');

INSERT INTO Books (isbn, title, publisher_id, category_id, publication_year) VALUES
('9780451524935', '1984', 1, 1, 1949),
('9780141439518', 'Pride and Prejudice', 1, 1, 1813),
('9780062316097', 'Sapiens', 2, 3, 2011),
('9780061122415', 'The Alchemist', 2, 1, 1988),
('9788185986173', 'Malgudi Days', 4, 1, 1943),
('9780747532743', 'Harry Potter and the Philosophers Stone', 3, 1, 1997),
('9788173711466', 'Wings of Fire', 4, 4, 1999),
('9780553380163', 'A Brief History of Time', 1, 2, 1988),
('9788129135728', 'Five Point Someone', 4, 1, 2004),
('9780132350884', 'Clean Code', 5, 5, 2008),
('9780131103627', 'The C Programming Language', 5, 5, 1988),
('9780134610993', 'Artificial Intelligence: A Modern Approach', 5, 5, 2020);

INSERT INTO Book_Authors (book_id, author_id) VALUES
(1, 1), (2, 2), (3, 3), (4, 4), (5, 5), (6, 6),
(7, 7), (7, 15),
(8, 8), (9, 9), (10, 10),
(11, 11), (11, 12),
(12, 13), (12, 14);

INSERT INTO Book_Copies (book_id, accession_no, shelf_location) VALUES
(1, 'ACC-0001', 'A-01'),
(1, 'ACC-0002', 'A-01'),
(2, 'ACC-0003', 'A-02'),
(3, 'ACC-0004', 'B-03'),
(3, 'ACC-0005', 'B-03'),
(4, 'ACC-0006', 'A-04'),
(5, 'ACC-0007', 'A-05'),
(6, 'ACC-0008', 'A-06'),
(7, 'ACC-0009', 'C-07'),
(8, 'ACC-0010', 'B-08'),
(9, 'ACC-0011', 'A-09'),
(10, 'ACC-0012', 'T-10'),
(10, 'ACC-0013', 'T-10'),
(11, 'ACC-0014', 'T-11'),
(12, 'ACC-0015', 'T-12');

-- Dates are relative to today so overdue books always exist.
-- Fines are typed in here because the trigger is created later (file 05).
INSERT INTO Transactions (user_id, copy_id, issued_on, due_on, returned_on, fine_amount) VALUES
(1, 1, CURDATE() - INTERVAL 45 DAY, CURDATE() - INTERVAL 31 DAY, CURDATE() - INTERVAL 29 DAY, 10),
(2, 3, CURDATE() - INTERVAL 35 DAY, CURDATE() - INTERVAL 21 DAY, CURDATE() - INTERVAL 23 DAY, 0),
(3, 4, CURDATE() - INTERVAL 28 DAY, CURDATE() - INTERVAL 14 DAY, NULL, 0),
(4, 6, CURDATE() - INTERVAL 25 DAY, CURDATE() - INTERVAL 11 DAY, NULL, 0),
(5, 7, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 4 DAY, 10),
(6, 8, CURDATE() - INTERVAL 18 DAY, CURDATE() - INTERVAL 4 DAY, NULL, 0),
(7, 9, CURDATE() - INTERVAL 15 DAY, CURDATE() - INTERVAL 1 DAY, NULL, 0),
(8, 10, CURDATE() - INTERVAL 12 DAY, CURDATE() + INTERVAL 2 DAY, NULL, 0),
(10, 11, CURDATE() - INTERVAL 10 DAY, CURDATE() + INTERVAL 4 DAY, NULL, 0),
(11, 12, CURDATE() - INTERVAL 8 DAY, CURDATE() + INTERVAL 6 DAY, NULL, 0),
(12, 14, CURDATE() - INTERVAL 60 DAY, CURDATE() - INTERVAL 46 DAY, CURDATE() - INTERVAL 46 DAY, 0),
(13, 13, CURDATE() - INTERVAL 50 DAY, CURDATE() - INTERVAL 36 DAY, CURDATE() - INTERVAL 32 DAY, 20),
(15, 2, CURDATE() - INTERVAL 40 DAY, CURDATE() - INTERVAL 26 DAY, CURDATE() - INTERVAL 25 DAY, 5),
(1, 2, CURDATE() - INTERVAL 7 DAY, CURDATE() + INTERVAL 7 DAY, NULL, 0),
(2, 5, CURDATE() - INTERVAL 5 DAY, CURDATE() + INTERVAL 9 DAY, NULL, 0);

-- Copies with an unreturned transaction are ISSUED; one copy is DAMAGED.
UPDATE Book_Copies
SET copy_status = 'ISSUED'
WHERE copy_id IN (SELECT copy_id FROM Transactions WHERE returned_on IS NULL);

UPDATE Book_Copies
SET copy_status = 'DAMAGED'
WHERE accession_no = 'ACC-0003';
