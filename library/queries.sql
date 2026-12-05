-- 1. Books currently on loan (not yet returned) with member and due date.
SELECT b.title, m.full_name AS member, l.due_on
FROM loans l
JOIN books b   ON b.book_id = l.book_id
JOIN members m ON m.member_id = l.member_id
WHERE l.returned_on IS NULL
ORDER BY l.due_on;

-- 2. Most borrowed authors.
SELECT a.full_name, COUNT(*) AS times_borrowed
FROM loans l
JOIN books b   ON b.book_id = l.book_id
JOIN authors a ON a.author_id = b.author_id
GROUP BY a.full_name
ORDER BY times_borrowed DESC;

-- 3. Available copies per genre (copies minus open loans).
SELECT b.genre,
       SUM(b.copies) AS total_copies,
       SUM(b.copies) - COALESCE(SUM(CASE WHEN l.returned_on IS NULL THEN 1 ELSE 0 END), 0) AS available
FROM books b
LEFT JOIN loans l ON l.book_id = b.book_id
GROUP BY b.genre
ORDER BY available DESC;

-- 4. Overdue loans: due date passed and no return.
SELECT m.full_name, b.title, l.due_on,
       CAST(julianday('now') - julianday(l.due_on) AS INTEGER) AS days_late  -- MySQL: DATEDIFF(CURDATE(), l.due_on)
FROM loans l
JOIN books b   ON b.book_id = l.book_id
JOIN members m ON m.member_id = l.member_id
WHERE l.returned_on IS NULL AND l.due_on < date('now')                        -- MySQL: CURDATE()
ORDER BY days_late DESC;

-- 5. Members who have never returned a book late.
SELECT DISTINCT m.full_name
FROM members m
WHERE NOT EXISTS (
    SELECT 1 FROM loans l
    WHERE l.member_id = m.member_id
      AND l.returned_on IS NOT NULL
      AND l.returned_on > l.due_on
);
