# BookMyShow: theatre show listing

## Scope and assumptions

- Covers choosing a theatre and date and listing its shows. Seats, users, bookings and payments are out of scope.
- A screen has one experience label (for example 4K ATMOS).
- A movie has one certificate. Language and format can vary, so they form a movie version.
- Theatre name, city, screens and some timings are sample values modelled on the screenshot.

## Relationships

City → Theatre → Screen → Show ← Movie version ← Movie, Language, Format

Each arrow is one-to-many.

## Tables, attributes and example rows

### `cities` (City)

`city_id` PK, `name`, `state`; unique (`name`, `state`)

| city_id | name | state |
|---|---|---|
| 1 | Bengaluru | Karnataka |
| 2 | Mumbai | Maharashtra |

### `theatres` (Theatre)

`theatre_id` PK, `city_id` FK, `name`; unique (`city_id`, `name`)

| theatre_id | city_id | name |
|---|---|---|
| 1 | 1 | PVR: Nexus (Forum Mall) |
| 2 | 2 | PVR: Icon, Andheri |

### `screens` (Screen)

`screen_id` PK, `theatre_id` FK, `name`, `experience_label`; unique (`theatre_id`, `name`)

| screen_id | theatre_id | name | experience_label |
|---|---|---|---|
| 1 | 1 | Screen 1 | 4K Dolby 7.1 |
| 2 | 1 | Screen 2 | 4K ATMOS |
| 3 | 1 | Screen 3 | Playhouse 4K |
| 4 | 1 | Screen 4 | Dolby 7.1 |

### `movies` (Movie)

`movie_id` PK, `title`, `certificate`; unique (`title`, `certificate`)

| movie_id | title | certificate |
|---|---|---|
| 4 | Avatar: The Way of Water | UA |
| 1 | Dasara | UA |
| 2 | Kisi Ka Bhai Kisi Ki Jaan | UA |
| 3 | Tu Jhoothi Main Makkaar | UA |

### `languages` (Language)

`language_id` PK, `name` unique

| language_id | name |
|---|---|
| 3 | English |
| 2 | Hindi |
| 1 | Telugu |

### `formats` (Format)

`format_id` PK, `name` unique

| format_id | name |
|---|---|
| 1 | 2D |
| 2 | 3D |

### `movie_versions` (Movie version)

`movie_version_id` PK, `movie_id` FK, `language_id` FK, `format_id` FK; unique (all three FKs)

| movie_version_id | movie_id | language_id | format_id |
|---|---|---|---|
| 1 | 1 | 1 | 1 |
| 2 | 2 | 2 | 1 |
| 3 | 3 | 2 | 1 |
| 4 | 4 | 3 | 2 |

### `shows` (Show)

`show_id` PK, `screen_id` FK, `movie_version_id` FK, `show_date`, `start_time`; unique (`screen_id`, `show_date`, `start_time`)

| show_id | screen_id | movie_version_id | show_date | start_time |
|---|---|---|---|---|
| 1 | 1 | 1 | 2023-04-25 | 12:15:00 |
| 2 | 2 | 2 | 2023-04-25 | 13:00:00 |
| 3 | 2 | 2 | 2023-04-25 | 16:10:00 |
| 4 | 1 | 2 | 2023-04-25 | 18:20:00 |

## Normalization

- **1NF:** every column holds one value, and each show time is its own row.
- **2NF:** no non-key column depends on only part of a composite candidate key.
- **3NF:** no non-key column depends on another non-key column. `shows` has no `theatre_id`, because the screen already determines it.
- **BCNF:** in every table, each determinant is a candidate key (the primary key or a unique key).

## How to run (MySQL 8.0.16+)

```bash
mysql -u root -p < 01_schema_and_data.sql
mysql -u root -p --table < 02_queries.sql
```

Run the first script once on a fresh database.

## P1: schema and sample data

```sql
-- P1: schema and sample data (MySQL 8.0.16+)
CREATE DATABASE IF NOT EXISTS bookmyshow;
USE bookmyshow;

CREATE TABLE cities (
  city_id INT AUTO_INCREMENT PRIMARY KEY,
  name    VARCHAR(100) NOT NULL,
  state   VARCHAR(100) NOT NULL,
  UNIQUE (name, state)
);

CREATE TABLE theatres (
  theatre_id INT AUTO_INCREMENT PRIMARY KEY,
  city_id    INT NOT NULL,
  name       VARCHAR(150) NOT NULL,
  UNIQUE (city_id, name),
  FOREIGN KEY (city_id) REFERENCES cities(city_id)
);

CREATE TABLE screens (
  screen_id        INT AUTO_INCREMENT PRIMARY KEY,
  theatre_id       INT NOT NULL,
  name             VARCHAR(50) NOT NULL,
  experience_label VARCHAR(50) NOT NULL,
  UNIQUE (theatre_id, name),
  FOREIGN KEY (theatre_id) REFERENCES theatres(theatre_id)
);

CREATE TABLE movies (
  movie_id    INT AUTO_INCREMENT PRIMARY KEY,
  title       VARCHAR(200) NOT NULL,
  certificate ENUM('U','UA','A','S') NOT NULL,
  UNIQUE (title, certificate)
);

CREATE TABLE languages (
  language_id INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE formats (
  format_id INT AUTO_INCREMENT PRIMARY KEY,
  name      VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE movie_versions (
  movie_version_id INT AUTO_INCREMENT PRIMARY KEY,
  movie_id         INT NOT NULL,
  language_id      INT NOT NULL,
  format_id        INT NOT NULL,
  UNIQUE (movie_id, language_id, format_id),
  FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
  FOREIGN KEY (language_id) REFERENCES languages(language_id),
  FOREIGN KEY (format_id) REFERENCES formats(format_id)
);

CREATE TABLE shows (
  show_id          INT AUTO_INCREMENT PRIMARY KEY,
  screen_id        INT NOT NULL,
  movie_version_id INT NOT NULL,
  show_date        DATE NOT NULL,
  start_time       TIME NOT NULL,
  UNIQUE (screen_id, show_date, start_time),
  FOREIGN KEY (screen_id) REFERENCES screens(screen_id),
  FOREIGN KEY (movie_version_id) REFERENCES movie_versions(movie_version_id)
);

INSERT INTO cities (city_id, name, state) VALUES
  (1,'Bengaluru','Karnataka'), (2,'Mumbai','Maharashtra');

INSERT INTO theatres (theatre_id, city_id, name) VALUES
  (1,1,'PVR: Nexus (Forum Mall)'), (2,2,'PVR: Icon, Andheri');

INSERT INTO screens (screen_id, theatre_id, name, experience_label) VALUES
  (1,1,'Screen 1','4K Dolby 7.1'), (2,1,'Screen 2','4K ATMOS'),
  (3,1,'Screen 3','Playhouse 4K'), (4,1,'Screen 4','Dolby 7.1'),
  (5,2,'Screen 1','4K ATMOS');

INSERT INTO movies (movie_id, title, certificate) VALUES
  (1,'Dasara','UA'), (2,'Kisi Ka Bhai Kisi Ki Jaan','UA'),
  (3,'Tu Jhoothi Main Makkaar','UA'), (4,'Avatar: The Way of Water','UA');

INSERT INTO languages (language_id, name) VALUES (1,'Telugu'), (2,'Hindi'), (3,'English');

INSERT INTO formats (format_id, name) VALUES (1,'2D'), (2,'3D');

INSERT INTO movie_versions (movie_version_id, movie_id, language_id, format_id) VALUES
  (1,1,1,1), (2,2,2,1), (3,3,2,1), (4,4,3,2);

INSERT INTO shows (screen_id, movie_version_id, show_date, start_time) VALUES
  (1,1,'2023-04-25','12:15'),
  (2,2,'2023-04-25','13:00'), (2,2,'2023-04-25','16:10'),
  (1,2,'2023-04-25','18:20'), (2,2,'2023-04-25','19:20'),
  (2,2,'2023-04-25','22:30'),
  (4,3,'2023-04-25','13:15'),
  (3,4,'2023-04-25','13:20'),
  (1,1,'2023-04-26','12:15'),
  (5,2,'2023-04-25','18:00');
```

## P2: queries

```sql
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
```

## P2 result (theatre 1, 25 April 2023)

| title | certificate | language | format | show_timings |
|---|---|---|---|---|
| Avatar: The Way of Water | UA | English | 3D | 01:20 PM |
| Dasara | UA | Telugu | 2D | 12:15 PM |
| Kisi Ka Bhai Kisi Ki Jaan | UA | Hindi | 2D | 01:00 PM, 04:10 PM, 06:20 PM, 07:20 PM, 10:30 PM |
| Tu Jhoothi Main Makkaar | UA | Hindi | 2D | 01:15 PM |
