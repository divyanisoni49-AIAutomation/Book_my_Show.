-- P2: all shows at a given theatre on a given date
USE bookmyshow;

SET @theatre_id = 1;
SET @show_date  = '2023-04-25';

SELECT m.title, m.certificate, l.name AS language, f.name AS format,
       TIME_FORMAT(s.start_time, '%h:%i %p') AS show_time,
       sc.name AS screen, sc.experience_label
FROM shows s
JOIN screens sc        ON sc.screen_id = s.screen_id
JOIN movie_versions mv ON mv.movie_version_id = s.movie_version_id
JOIN movies m          ON m.movie_id = mv.movie_id
JOIN languages l       ON l.language_id = mv.language_id
JOIN formats f         ON f.format_id = mv.format_id
WHERE sc.theatre_id = @theatre_id
  AND s.show_date = @show_date
ORDER BY m.title, l.name, f.name, s.start_time;

-- Same data, one row per movie version (as on the app screen)
SELECT m.title, m.certificate, l.name AS language, f.name AS format,
       GROUP_CONCAT(TIME_FORMAT(s.start_time, '%h:%i %p')
                    ORDER BY s.start_time SEPARATOR ', ') AS show_timings
FROM shows s
JOIN screens sc        ON sc.screen_id = s.screen_id
JOIN movie_versions mv ON mv.movie_version_id = s.movie_version_id
JOIN movies m          ON m.movie_id = mv.movie_id
JOIN languages l       ON l.language_id = mv.language_id
JOIN formats f         ON f.format_id = mv.format_id
WHERE sc.theatre_id = @theatre_id
  AND s.show_date = @show_date
GROUP BY mv.movie_version_id, m.title, m.certificate, l.name, f.name
ORDER BY m.title;
