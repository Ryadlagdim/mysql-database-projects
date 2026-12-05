-- Library management schema (MySQL 8).
CREATE DATABASE IF NOT EXISTS library_db CHARACTER SET utf8mb4;
USE library_db;

CREATE TABLE authors (
    author_id   INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(120) NOT NULL,
    country     VARCHAR(60),
    born_year   SMALLINT
);

CREATE TABLE books (
    book_id     INT AUTO_INCREMENT PRIMARY KEY,
    title       VARCHAR(200) NOT NULL,
    author_id   INT NOT NULL,
    genre       VARCHAR(50),
    published_year SMALLINT,
    copies      INT NOT NULL DEFAULT 1 CHECK (copies >= 0),
    CONSTRAINT fk_books_author FOREIGN KEY (author_id)
        REFERENCES authors (author_id) ON DELETE RESTRICT
);

CREATE TABLE members (
    member_id   INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(120) NOT NULL,
    email       VARCHAR(160) NOT NULL UNIQUE,
    joined_on   DATE NOT NULL DEFAULT (CURRENT_DATE)
);

CREATE TABLE loans (
    loan_id     INT AUTO_INCREMENT PRIMARY KEY,
    book_id     INT NOT NULL,
    member_id   INT NOT NULL,
    loaned_on   DATE NOT NULL,
    due_on      DATE NOT NULL,
    returned_on DATE NULL,
    CONSTRAINT fk_loans_book FOREIGN KEY (book_id) REFERENCES books (book_id),
    CONSTRAINT fk_loans_member FOREIGN KEY (member_id) REFERENCES members (member_id),
    INDEX idx_loans_member (member_id),
    INDEX idx_loans_open (returned_on)
);

CREATE INDEX idx_books_genre ON books (genre);
