SELECT DISTINCT city AS қала
FROM venues
ORDER BY city;

SELECT event_name, start_at, status, budget
FROM events
WHERE status IN ('Open', 'Planned', 'Sold Out')
  AND start_at > '2026-11-27'
ORDER BY start_at;

SELECT event_name, start_at, budget
FROM events
WHERE start_at BETWEEN '2026-06-01' AND '2026-08-31 23:59:59'
ORDER BY start_at;

SELECT company_name, industry, email
FROM sponsors
WHERE company_name LIKE '%Bank%' OR company_name LIKE '%Invest%' OR industry IN ('Банк', 'FinTech', 'Инвестиция')
ORDER BY company_name;

SELECT full_name, position, salary, hired_at
FROM employees
WHERE is_active = TRUE
  AND position NOT IN ('Security', 'Host')
  AND salary > 400000
ORDER BY salary DESC;

SELECT hall_name, hall_type, capacity, hourly_rate
FROM halls
WHERE (hall_type = 'Concert' OR hall_type = 'Expo')
  AND capacity BETWEEN 500 AND 2500
  AND NOT hourly_rate > 60000
ORDER BY capacity DESC;

SELECT ticket_type_id, event_id, type_name, price
FROM ticket_types
WHERE price = 0 OR type_name LIKE 'Студент%'
ORDER BY price;

SELECT participant_id, full_name, city, birth_date
FROM participants
WHERE city NOT IN ('Алматы', 'Астана')
  AND birth_date >= '2000-01-01'
ORDER BY birth_date DESC;

SELECT payment_id, ticket_id, amount, payment_method, paid_at
FROM payments
ORDER BY amount DESC
LIMIT 10;


SELECT COUNT(*) AS барлық_іс_шара,
       COUNT(*) FILTER (WHERE status = 'Completed') AS өткізілген,
       COUNT(*) FILTER (WHERE status = 'Cancelled') AS бас_тартылған
FROM events;

SELECT SUM(amount) AS билет_түсімі,
       ROUND(AVG(amount)) AS орташа_төлем,
       MIN(amount) AS ең_аз,
       MAX(amount) AS ең_көп
FROM payments
WHERE status = 'Paid';

SELECT SUM(amount) AS демеушілік_барлығы,
       COUNT(DISTINCT sponsor_id) AS демеушілер_саны,
       ROUND(AVG(amount)) AS орташа_келісім
FROM event_sponsors;

SELECT SUM(amount) AS шығыстар_барлығы,
       MAX(amount) AS ең_ірі_шығыс
FROM event_expenses;

SELECT ROUND(AVG(rating), 2) AS орташа_баға,
       COUNT(*) AS пікір_саны,
       MIN(rating) AS ең_төмен,
       MAX(rating) AS ең_жоғары
FROM feedback;

SELECT COUNT(*) AS сатылған_билет,
       COUNT(*) FILTER (WHERE status = 'Refunded') AS қайтарылған,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'Refunded') / COUNT(*), 1) AS қайтару_пайызы
FROM tickets;


SELECT c.category_name, COUNT(e.event_id) AS іс_шара_саны, SUM(e.budget) AS бюджет
FROM events e
JOIN event_categories c ON c.category_id = e.category_id
WHERE e.status <> 'Cancelled'
GROUP BY c.category_name
HAVING COUNT(e.event_id) >= 3
ORDER BY іс_шара_саны DESC;

SELECT payment_method, COUNT(*) AS төлем_саны, SUM(amount) AS сомасы
FROM payments
WHERE status = 'Paid'
GROUP BY payment_method
HAVING SUM(amount) > 1000000
ORDER BY сомасы DESC;

SELECT expense_type, COUNT(*) AS саны, SUM(amount) AS сомасы, ROUND(AVG(amount)) AS орташа
FROM event_expenses
WHERE expense_date >= '2026-01-01'
GROUP BY expense_type
HAVING AVG(amount) > 150000
ORDER BY сомасы DESC;

SELECT p.city, COUNT(*) AS тіркелу_саны
FROM registrations r
JOIN participants p ON p.participant_id = r.participant_id
WHERE r.status <> 'Cancelled'
GROUP BY p.city
HAVING COUNT(*) >= 50
ORDER BY тіркелу_саны DESC;

SELECT participant_id, COUNT(*) AS қатысқан_іс_шара
FROM registrations
WHERE status = 'Attended'
GROUP BY participant_id
HAVING COUNT(*) >= 5
ORDER BY қатысқан_іс_шара DESC;

SELECT sponsorship_level, COUNT(*) AS келісім_саны, SUM(amount) AS сомасы
FROM event_sponsors
WHERE contract_date >= '2025-12-01'
GROUP BY sponsorship_level
HAVING COUNT(*) > 5
ORDER BY сомасы DESC;


SELECT e.event_name, c.category_name, h.hall_name, v.venue_name, v.city
FROM events e
INNER JOIN event_categories c ON c.category_id = e.category_id
INNER JOIN halls h ON h.hall_id = e.hall_id
INNER JOIN venues v ON v.venue_id = h.venue_id
WHERE e.status = 'Completed'
ORDER BY e.start_at;

SELECT t.ticket_code, p.full_name, e.event_name, tt.type_name, pay.amount, pay.payment_method
FROM tickets t
INNER JOIN registrations r ON r.registration_id = t.registration_id
INNER JOIN participants p ON p.participant_id = r.participant_id
INNER JOIN ticket_types tt ON tt.ticket_type_id = t.ticket_type_id
INNER JOIN events e ON e.event_id = tt.event_id
INNER JOIN payments pay ON pay.ticket_id = t.ticket_id
WHERE pay.status = 'Paid'
ORDER BY pay.amount DESC
LIMIT 20;

SELECT e.event_name, p.full_name AS спикер, p.city
FROM registrations r
JOIN events e ON e.event_id = r.event_id
JOIN participants p ON p.participant_id = r.participant_id
WHERE r.role = 'Speaker'
ORDER BY e.event_name, p.full_name;

SELECT s.company_name, COUNT(es.event_id) AS іс_шара_саны, COALESCE(SUM(es.amount), 0) AS сомасы
FROM sponsors s
LEFT JOIN event_sponsors es ON es.sponsor_id = s.sponsor_id
GROUP BY s.company_name
ORDER BY сомасы DESC;

SELECT e.event_name, e.status
FROM events e
LEFT JOIN event_sponsors es ON es.event_id = e.event_id
WHERE es.sponsor_id IS NULL;

SELECT v.venue_name, COUNT(h.hall_id) AS зал_саны
FROM halls h
RIGHT JOIN venues v ON v.venue_id = h.venue_id
GROUP BY v.venue_name
ORDER BY зал_саны DESC;

SELECT h.hall_name, h.hall_type, e.event_name
FROM halls h
FULL OUTER JOIN events e ON e.hall_id = h.hall_id
ORDER BY h.hall_name, e.event_name;

SELECT e.event_name, m.full_name AS менеджер, emp.full_name AS қызметкер, st.staff_role, st.shift_hours
FROM event_staff st
JOIN events e ON e.event_id = st.event_id
JOIN employees emp ON emp.employee_id = st.employee_id
JOIN employees m ON m.employee_id = e.manager_id
WHERE e.event_id = 5
ORDER BY st.staff_role;

SELECT 'Билет' AS түсім_көзі, tt.event_id, SUM(p.amount) AS сомасы
FROM payments p
JOIN tickets t ON t.ticket_id = p.ticket_id
JOIN ticket_types tt ON tt.ticket_type_id = t.ticket_type_id
WHERE p.status = 'Paid'
GROUP BY tt.event_id
UNION ALL
SELECT 'Демеушілік', event_id, SUM(amount)
FROM event_sponsors
GROUP BY event_id
ORDER BY event_id, түсім_көзі;


SELECT event_name, start_at,
       CASE
           WHEN status = 'Cancelled' THEN 'Бас тартылды'
           WHEN start_at < '2026-11-27' THEN 'Өткізілді'
           WHEN start_at < '2026-12-31' THEN 'Жақында'
           ELSE 'Жоспарда'
       END AS кезең
FROM events
ORDER BY start_at;

SELECT type_name, price,
       CASE
           WHEN price = 0 THEN 'Тегін'
           WHEN price < 10000 THEN 'Арзан'
           WHEN price < 30000 THEN 'Орташа'
           ELSE 'Премиум'
       END AS баға_санаты
FROM ticket_types
ORDER BY price DESC;

SELECT p.full_name, COUNT(r.registration_id) AS тіркелу,
       CASE
           WHEN COUNT(r.registration_id) >= 6 THEN 'Тұрақты қонақ'
           WHEN COUNT(r.registration_id) >= 3 THEN 'Белсенді'
           ELSE 'Жаңа'
       END AS сегмент
FROM participants p
LEFT JOIN registrations r ON r.participant_id = p.participant_id AND r.status <> 'Cancelled'
GROUP BY p.participant_id, p.full_name
ORDER BY тіркелу DESC;

SELECT CASE
           WHEN e.start_at - t.purchased_at > INTERVAL '30 days' THEN '1. 30 күннен ерте'
           WHEN e.start_at - t.purchased_at > INTERVAL '14 days' THEN '2. 15–30 күн бұрын'
           WHEN e.start_at - t.purchased_at > INTERVAL '7 days'  THEN '3. 8–14 күн бұрын'
           ELSE '4. Соңғы 7 күнде'
       END AS сатып_алу_уақыты,
       COUNT(*) AS билет_саны
FROM tickets t
JOIN ticket_types tt ON tt.ticket_type_id = t.ticket_type_id
JOIN events e ON e.event_id = tt.event_id
GROUP BY 1
ORDER BY 1;

SELECT f.rating, COUNT(*) AS саны,
       CASE
           WHEN f.rating >= 4 THEN 'Риза'
           WHEN f.rating = 3 THEN 'Бейтарап'
           ELSE 'Наразы'
       END AS көңіл_күйі
FROM feedback f
GROUP BY f.rating
ORDER BY f.rating DESC;


WITH rev AS (
    SELECT tt.event_id, SUM(p.amount) AS билет
    FROM payments p
    JOIN tickets t ON t.ticket_id = p.ticket_id
    JOIN ticket_types tt ON tt.ticket_type_id = t.ticket_type_id
    WHERE p.status = 'Paid'
    GROUP BY tt.event_id
), sp AS (
    SELECT event_id, SUM(amount) AS демеушілік FROM event_sponsors GROUP BY event_id
), ex AS (
    SELECT event_id, SUM(amount) AS шығыс FROM event_expenses GROUP BY event_id
)
SELECT e.event_name, c.category_name, e.status,
       COALESCE(rev.билет, 0) AS билет_түсімі,
       COALESCE(sp.демеушілік, 0) AS демеушілік,
       ex.шығыс,
       COALESCE(rev.билет, 0) + COALESCE(sp.демеушілік, 0) - ex.шығыс AS пайда,
       ROUND(100.0 * (COALESCE(rev.билет, 0) + COALESCE(sp.демеушілік, 0) - ex.шығыс) / ex.шығыс, 1) AS roi_пайыз
FROM events e
JOIN event_categories c ON c.category_id = e.category_id
JOIN ex ON ex.event_id = e.event_id
LEFT JOIN rev ON rev.event_id = e.event_id
LEFT JOIN sp ON sp.event_id = e.event_id
WHERE e.status = 'Completed'
ORDER BY roi_пайыз DESC;

WITH rev AS (
    SELECT tt.event_id, SUM(p.amount) AS билет
    FROM payments p
    JOIN tickets t ON t.ticket_id = p.ticket_id
    JOIN ticket_types tt ON tt.ticket_type_id = t.ticket_type_id
    WHERE p.status = 'Paid'
    GROUP BY tt.event_id
), sp AS (
    SELECT event_id, SUM(amount) AS демеушілік FROM event_sponsors GROUP BY event_id
), ex AS (
    SELECT event_id, SUM(amount) AS шығыс FROM event_expenses GROUP BY event_id
)
SELECT c.category_name,
       COUNT(*) AS іс_шара,
       SUM(COALESCE(rev.билет, 0)) AS билет_түсімі,
       SUM(COALESCE(sp.демеушілік, 0)) AS демеушілік,
       SUM(ex.шығыс) AS шығыс,
       ROUND(100.0 * (SUM(COALESCE(rev.билет, 0)) + SUM(COALESCE(sp.демеушілік, 0)) - SUM(ex.шығыс)) / SUM(ex.шығыс), 1) AS roi_пайыз
FROM events e
JOIN event_categories c ON c.category_id = e.category_id
JOIN ex ON ex.event_id = e.event_id
LEFT JOIN rev ON rev.event_id = e.event_id
LEFT JOIN sp ON sp.event_id = e.event_id
WHERE e.status = 'Completed'
GROUP BY c.category_name
ORDER BY roi_пайыз DESC;

SELECT TO_CHAR(DATE_TRUNC('month', p.paid_at), 'YYYY-MM') AS ай,
       COUNT(*) AS сатылған_билет,
       SUM(p.amount) AS түсім
FROM payments p
WHERE p.status = 'Paid'
GROUP BY 1
ORDER BY 1;

SELECT s.company_name,
       SUM(es.amount) AS сомасы,
       ROUND(100.0 * SUM(es.amount) / (SELECT SUM(amount) FROM event_sponsors), 1) AS үлесі_пайыз,
       RANK() OVER (ORDER BY SUM(es.amount) DESC) AS орны
FROM event_sponsors es
JOIN sponsors s ON s.sponsor_id = es.sponsor_id
GROUP BY s.company_name
ORDER BY сомасы DESC;

SELECT e.event_name,
       q.квота,
       COALESCE(s.сатылды, 0) AS сатылды,
       ROUND(100.0 * COALESCE(s.сатылды, 0) / q.квота, 1) AS толу_пайызы
FROM events e
JOIN (SELECT event_id, SUM(quota) AS квота
      FROM ticket_types
      GROUP BY event_id) q ON q.event_id = e.event_id
LEFT JOIN (SELECT tt.event_id, COUNT(*) AS сатылды
           FROM tickets t
           JOIN ticket_types tt ON tt.ticket_type_id = t.ticket_type_id
           WHERE t.status <> 'Refunded'
           GROUP BY tt.event_id) s ON s.event_id = e.event_id
WHERE e.status <> 'Cancelled'
ORDER BY толу_пайызы DESC;

SELECT c.category_name, ROUND(AVG(f.rating), 2) AS орташа_баға, COUNT(*) AS пікір_саны
FROM feedback f
JOIN registrations r ON r.registration_id = f.registration_id
JOIN events e ON e.event_id = r.event_id
JOIN event_categories c ON c.category_id = e.category_id
GROUP BY c.category_name
ORDER BY орташа_баға DESC;


ALTER TABLE events ADD COLUMN net_profit NUMERIC(14,2);

UPDATE events e
SET net_profit = COALESCE((SELECT SUM(p.amount) FROM payments p
                           JOIN tickets t ON t.ticket_id = p.ticket_id
                           JOIN ticket_types tt ON tt.ticket_type_id = t.ticket_type_id
                           WHERE tt.event_id = e.event_id AND p.status = 'Paid'), 0)
               + COALESCE((SELECT SUM(amount) FROM event_sponsors es WHERE es.event_id = e.event_id), 0)
               - COALESCE((SELECT SUM(amount) FROM event_expenses x WHERE x.event_id = e.event_id), 0)
WHERE e.status = 'Completed';

SELECT event_name, net_profit FROM events WHERE net_profit IS NOT NULL ORDER BY net_profit DESC;

ALTER TABLE ticket_types ADD COLUMN is_early_bird BOOLEAN NOT NULL DEFAULT FALSE;

UPDATE ticket_types
SET is_early_bird = TRUE
WHERE type_name = 'Early Bird';

SELECT is_early_bird, COUNT(*) FROM ticket_types GROUP BY is_early_bird;

BEGIN;

CREATE TABLE feedback_backup AS
SELECT * FROM feedback WHERE comment IS NULL;

DELETE FROM feedback
WHERE feedback_id IN (SELECT feedback_id FROM feedback_backup);

SELECT (SELECT COUNT(*) FROM feedback_backup) AS көшірмеде,
       (SELECT COUNT(*) FROM feedback WHERE comment IS NULL) AS қалғаны;

COMMIT;

DROP TABLE IF EXISTS feedback_backup;
