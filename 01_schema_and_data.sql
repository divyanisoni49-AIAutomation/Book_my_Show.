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
