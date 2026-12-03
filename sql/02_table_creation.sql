USE library_management;

CREATE TABLE Users (
    user_id     INT AUTO_INCREMENT PRIMARY KEY,
    user_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE,
    phone       VARCHAR(15),
    joined_on   DATE NOT NULL,
    user_status ENUM('ACTIVE', 'SUSPENDED', 'EXPIRED') NOT NULL DEFAULT 'ACTIVE'
);

CREATE TABLE Authors (
    author_id   INT AUTO_INCREMENT PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL,
    country     VARCHAR(50)
);

CREATE TABLE Publishers (
    publisher_id   INT AUTO_INCREMENT PRIMARY KEY,
    publisher_name VARCHAR(100) NOT NULL UNIQUE,
    city           VARCHAR(50)
);

CREATE TABLE Categories (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Books (
    book_id          INT AUTO_INCREMENT PRIMARY KEY,
    isbn             VARCHAR(20) NOT NULL UNIQUE,
    title            VARCHAR(150) NOT NULL,
    publisher_id     INT,
    category_id      INT,
    publication_year SMALLINT,
    FOREIGN KEY (publisher_id) REFERENCES Publishers(publisher_id),
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

-- Links books and authors (many-to-many)
CREATE TABLE Book_Authors (
    book_id   INT NOT NULL,
    author_id INT NOT NULL,
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES Authors(author_id)
);

-- Physical copies of a book
CREATE TABLE Book_Copies (
    copy_id        INT AUTO_INCREMENT PRIMARY KEY,
    book_id        INT NOT NULL,
    accession_no   VARCHAR(20) NOT NULL UNIQUE,
    shelf_location VARCHAR(10),
    copy_status    ENUM('AVAILABLE', 'ISSUED', 'LOST', 'DAMAGED') NOT NULL DEFAULT 'AVAILABLE',
    FOREIGN KEY (book_id) REFERENCES Books(book_id)
);

-- Every issue and return; returned_on is NULL while the book is still issued
CREATE TABLE Transactions (
    transaction_id     INT AUTO_INCREMENT PRIMARY KEY,
    user_id   INT NOT NULL,
    copy_id     INT NOT NULL,
    issued_on   DATE NOT NULL,
    due_on      DATE NOT NULL,
    returned_on DATE,
    fine_amount DECIMAL(8,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (copy_id) REFERENCES Book_Copies(copy_id),
    CHECK (due_on >= issued_on)
);
