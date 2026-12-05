USE library_db;

INSERT INTO authors (full_name, country, born_year) VALUES
 ('Victor Hugo', 'France', 1802),
 ('Jane Austen', 'United Kingdom', 1775),
 ('Gabriel Garcia Marquez', 'Colombia', 1927),
 ('Tahar Ben Jelloun', 'Morocco', 1944);

INSERT INTO books (title, author_id, genre, published_year, copies) VALUES
 ('Les Miserables', 1, 'Classic', 1862, 3),
 ('Notre-Dame de Paris', 1, 'Classic', 1831, 2),
 ('Pride and Prejudice', 2, 'Classic', 1813, 4),
 ('One Hundred Years of Solitude', 3, 'Magical Realism', 1967, 2),
 ('The Sand Child', 4, 'Fiction', 1985, 1),
 ('The Happy Marriage', 4, 'Fiction', 2012, 2);

INSERT INTO members (full_name, email, joined_on) VALUES
 ('Amina El Fassi', 'amina@example.com', '2025-09-01'),
 ('Youssef Berrada', 'youssef@example.com', '2025-10-12'),
 ('Sara Haddad', 'sara@example.com', '2026-01-05');

INSERT INTO loans (book_id, member_id, loaned_on, due_on, returned_on) VALUES
 (1, 1, '2026-01-10', '2026-01-31', '2026-01-25'),
 (3, 2, '2026-02-02', '2026-02-23', NULL),
 (4, 2, '2026-02-10', '2026-03-03', NULL),
 (6, 3, '2026-03-01', '2026-03-22', '2026-03-20'),
 (2, 1, '2026-03-05', '2026-03-26', NULL);
