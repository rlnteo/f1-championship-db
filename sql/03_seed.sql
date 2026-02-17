--Teams
INSERT INTO team(name, country, founded_year, team_principal) VALUES
('Scuderia Ferrari','Italy', 1950, 'Frédéric Vasseur'),
('Red Bull Racing', 'Austria', 2005,'Laurent Mekies'),
('Mercedes-AMG Petronas', 'Germany', 2010, 'Toto Wolff'),
('McLaren', 'United Kingdom', 1963, 'Andrea Stella'),
('Aston Martin', 'United Kingdom', 2021, 'Adrian Newey'),
('Alpine', 'France', 1977, 'Oliver Oakes'),
('Williams', 'United Kingdom', 1977, 'James Vowels'),
('Racing Bulls', 'Italy', 2020,'Alan Permane'),
('Audi', 'Switzerland', 2026, 'Jonathan Wheatley'),
('Haas', 'United States', 2016, 'Ayao Komatsu'),
('Cadillac','United Kingdom', 2026,'Grarme Lowdon');

--22 drivers
INSERT INTO driver(first_name, last_name, birth_date, nationality) VALUES
('Charles', 'Leclerc', '1997-10-16','Monégasque'),
('Lewis', 'Hamilton', '1985-01-07', 'British'),
('Max', 'Verstappen', '1997-09-30', 'Dutch'),
('Isack', 'Hadjar', '2004-09-28', 'French'),
('George', 'Russell','1998-02-15', 'British'),
('Andrea Kimi','Antonelli','2006-08-25', 'Italian'),
('Lando', 'Norris', '1999-11-13', 'British'),
('Oscar', 'Piastri', '2001-04-06', 'Australian'),
('Fernando', 'Alonso', '1981-07-29', 'Spanish'),
('Lance', 'Stroll', '1998-10-29', 'Canadian'),
('Pierre', 'Gasly', '1996-02-07', 'French'),
('Franco', 'Colapinto', '2003-05-27', 'Argentinian'),
('Carlos', 'Sainz','1994-09-01', 'Spanish'),
('Alexander', 'Albon','1996-03-23', 'Britsh'),
('Liam', 'Lawson', '2002-02-11', 'New Zealander'),
('Arvid', 'Lindblad', '2007-08-08', 'British'),
('Nico', 'Hulkenberg', '1987-08-19','German'),
('Gabriel', 'Bortoleto', '2004-10-14', 'Brazilian'),
('Esteban', 'Ocon', '1996-09-17','French'),
('Oliver', 'Bearman', '2005-05-08', 'British'),
('Sergio', 'Perez', '1990-01-26', 'Mexican'),
('Valtteri', 'Bottas', '1989-08-28', 'Finnish');

--Circuits
INSERT INTO circuit(name, country, length_km) VALUES
('Albert Park Circuit', 'Australia', 5.278),
('Shanghai International Circuit', 'China', 5.451),
('Suzuka Circuit', 'Japan', 5.807),
('Bahrain International Circuit', 'Bahrain', 5.412),
('Jeddah Corniche Circuit', 'Saudi Arabia', 6.174),
('Miami International Autodrome', 'USA', 5.410),
('Circuit Gilles Villeneuve', 'Canada', 4.361),
('Circuit de Monaco', 'Monaco', 3.337),
('Circuit de Barcelona-Catalunya', 'Spain', 4.675),
('Red Bull Ring', 'Austria', 4.318),
('Silverstone Circuit', 'United Kingdom', 5.891),
('Circuit de Spa-Francorchamps', 'Belgium', 7.004),
('Hungaroring', 'Hungary', 4.381),
('Circuit Zandvoort', 'Netherlands', 4.259),
('Autodromo Nazionale Monza', 'Italy', 5.793),
('Madring Street Circuit', 'Spain', 5.470),
('Baku City Circuit', 'Azerbaijan', 6.003),
('Marina Bay Street Circuit', 'Singapore', 4.940),
('Circuit of the Americas', 'USA', 5.513),
('Autódromo Hermanos Rodríguez', 'Mexico', 4.304),
('Autódromo José Carlos Pace', 'Brazil', 4.309),
('Las Vegas Strip Circuit', 'USA', 6.201),
('Lusail International Circuit', 'Qatar', 5.380),
('Yas Marina Circuit', 'UAE', 5.281);

--DEMO 2 races in 2026
INSERT INTO race(season_id, circuit_id, name, race_date, round)
VALUES
((SELECT season_id FROM season WHERE year = 2026),
 (SELECT circuit_id FROM circuit WHERE name = 'Circuit de Monaco'),
 'Monaco Grand Prix', '2026-06-07', 8),
((SELECT season_id FROM season WHERE year = 2026),
 (SELECT circuit_id FROM circuit WHERE name = 'Autodromo Nazionale Monza'),
 'Italian Grand Prix', '2026-09-06', 15)
ON CONFLICT (season_id, round) DO NOTHING;

DELETE FROM driver_contract
WHERE season_id = (SELECT season_id FROM season WHERE year = 2026);

--Contracts: 22 drivers mapped to 11 teams (2 per team)
INSERT INTO driver_contract(season_id, driver_id, team_id, car_number)
SELECT s.season_id, d.driver_id, t.team_id, x.car_number
FROM season s
JOIN (VALUES
  ('McLaren','Norris',1),
  ('McLaren','Piastri',81),

  ('Mercedes-AMG Petronas','Russell',63),
  ('Mercedes-AMG Petronas','Antonelli',12),

  ('Scuderia Ferrari','Leclerc',16),
  ('Scuderia Ferrari','Hamilton',44),

  ('Red Bull Racing','Verstappen',3),
  ('Red Bull Racing','Hadjar',6),

  ('Aston Martin','Alonso',14),
  ('Aston Martin','Stroll',18),

  ('Alpine','Gasly',10),
  ('Alpine','Colapinto',43),

  ('Williams','Albon',23),
  ('Williams','Sainz',55),

  ('Haas','Ocon',31),
  ('Haas','Bearman',87),

  ('RB','Lawson',30),
  ('RB','Lindblad',22),

  ('Audi','Hulkenberg',27),
  ('Audi','Bortoleto',5),

  ('Cadillac','Perez',11),
  ('Cadillac','Bottas',77)
) AS x(team_name, driver_last_name, car_number) ON true
JOIN team t ON t.name = x.team_name
JOIN driver d ON d.last_name = x.driver_last_name
WHERE s.year = 2026
ON CONFLICT (season_id, driver_id)
DO NOTHING;

--Qualifying demo (Monaco GP top 10)--
INSERT INTO qualifying(race_id, driver_id, team_id, q1_ms, q2_ms, q3_ms, grid_pos)
SELECT ra.race_id, d.driver_id, dc.team_id, q.q1, q.q2, q.q3, q.grid
FROM race ra
JOIN season s ON s.season_id = ra.season_id AND year = 2026
JOIN(VALUES
    ('Verstappen', 72000, 71500, 71200, 1),
    ('Hamilton',   72100, 71600, 71300, 2),
    ('Leclerc',    72200, 71700, 71450, 3),
    ('Norris',     72300, 71800, 71550, 4),
    ('Alonso',     72400, 71900, 71650, 5),
    ('Russell',    72500, 72000, 71750, 6),
    ('Sainz',      72600, 72100, 71850, 7),
    ('Piastri',    72700, 72200, 71950, 8),
    ('Albon',      72800, 72300, 72050, 9),
    ('Tsunoda',    72900, 72400, 72150, 10)
)AS q(last_name, q1, q2, q3, grid) ON true
JOIN driver d ON d.last_name = q.last_name
JOIN driver_contract dc ON dc.driver_id = d.driver_id AND dc.season_id = s.season_id
WHERE ra.name = 'Monaco Grand Prix'
ON CONFLICT (race_id, driver_id) DO NOTHING;

--Results demo
INSERT INTO result(race_id, driver_id, team_id, position, status, total_time_ms)
SELECT ra.race_id, d.driver_id, dc.team_id, r.pos, 'Finished', r.time_ms
FROM race ra
JOIN season s ON s.season_id = ra.season_id AND s.year=2026
JOIN (VALUES
  ('Verstappen',1,7200000),
  ('Hamilton',2,7215000),
  ('Leclerc',3,7230000),
  ('Norris',4,7245000),
  ('Alonso',5,7260000),
  ('Russell',6,7275000),
  ('Sainz',7,7290000),
  ('Piastri',8,7305000),
  ('Albon',9,7320000),
  ('Tsunoda',10,7335000)
) AS r(last_name, pos, time_ms) ON true
JOIN driver d ON d.last_name = r.last_name
JOIN driver_contract dc ON dc.driver_id = d.driver_id AND dc.season_id = s.season_id
WHERE ra.name = 'Monaco Grand Prix'
ON CONFLICT (race_id, driver_id) DO NOTHING;

INSERT INTO pit_stop(race_id, driver_id, stop_number, lap_number, duration_ms)
SELECT ra.race_id, d.driver_id, p.stop_no, p.lap_no, p.dur
FROM race ra
JOIN season s ON s.season_id = ra.season_id AND s.year=2026
JOIN (VALUES
  ('Hamilton',1,22,24500),
  ('Hamilton',2,48,25200),
  ('Verstappen',1,24,23800),
  ('Leclerc',1,23,24100),
  ('Norris',1,25,25000)
) AS p(last_name, stop_no, lap_no, dur) ON true
JOIN driver d ON d.last_name = p.last_name
WHERE ra.name = 'Monaco Grand Prix'
ON CONFLICT (race_id, driver_id, stop_number) DO NOTHING;

INSERT INTO penalty(race_id, driver_id, team_id, type, seconds, reason)
SELECT ra.race_id, d.driver_id, dc.team_id, 'TIME', 5, 'Track limits'
FROM race ra
JOIN season s ON s.season_id = ra.season_id AND s.year=2026
JOIN driver d ON d.last_name = 'Alonso'
JOIN driver_contract dc ON dc.driver_id = d.driver_id AND dc.season_id = s.season_id
WHERE ra.name = 'Monaco Grand Prix';
