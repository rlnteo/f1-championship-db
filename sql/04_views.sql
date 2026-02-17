--Driver standings per season
CREATE OR REPLACE VIEW v_driver_standings AS
SELECT s.year,
       d.driver_id,
       d.first_name,
       d.last_name,
       SUM(r.points) AS total_points,
       RANK() over (PARTITION BY s.year ORDER BY SUM(r.points)DESC) AS champ_pos
FROM result r
JOIN race ra ON ra.race_id = r.race_id
JOIN season s ON s.season_id = ra.season_id
JOIN driver d ON d.driver_id = r.driver_id
GROUP BY s.year, d.driver_id, d.first_name, d.last_name;

--constructors
CREATE OR REPLACE VIEW v_team_standings AS
SELECT s.year,
       t.team_id,
       t.name AS team_name,
       SUM(r.points) AS total_points,
       RANK() OVER (PARTITION BY s.year ORDER BY SUM(r.points) DESC) AS champ_pos
FROM result r
JOIN race ra  ON ra.race_id = r.race_id
JOIN season s ON s.season_id = ra.season_id
JOIN team t   ON t.team_id = r.team_id
GROUP BY s.year, t.team_id, t.name;

--quali standings per season
CREATE OR REPLACE VIEW v_qualifying_best AS
SELECT ra.name AS race_name,
       s.year,
       d.first_name,
       d.last_name,
       q.grid_pos,
       COALESCE(q.q3_ms, q.q2_ms, q.q1_ms) AS best_session_ms
FROM qualifying q
JOIN race ra ON ra.race_id = q.race_id
JOIN season s ON s.season_id = ra.season_id
JOIN driver d ON d.driver_id = q.driver_id;

--pit stops
CREATE OR REPLACE VIEW v_pit_stop_stats AS
SELECT ra.name AS race_name,
       s.year,
       d.first_name,
       d.last_name,
       COUNT(*) AS stops,
       AVG(p.duration_ms) AS avg_stop_ms,
       MIN(p.duration_ms) AS best_stop_ms
FROM pit_stop p
JOIN race ra ON ra.race_id = p.race_id
JOIN season s ON s.season_id = ra.season_id
JOIN driver d ON d.driver_id = p.driver_id
GROUP BY ra.name, s.year, d.first_name, d.last_name;

CREATE OR REPLACE VIEW v_sprint_driver_standings AS
SELECT s.year,
       d.driver_id,
       d.first_name,
       d.last_name,
       SUM(sr.points) AS total_sprint_points,
       RANK() OVER (PARTITION BY s.year ORDER BY SUM(sr.points) DESC) AS champ_pos
FROM sprint_result sr
JOIN race ra  ON ra.race_id = sr.race_id
JOIN season s ON s.season_id = ra.season_id
JOIN driver d ON d.driver_id = sr.driver_id
GROUP BY s.year, d.driver_id, d.first_name, d.last_name;

CREATE OR REPLACE VIEW v_penalties AS
SELECT s.year,
       ra.name AS race_name,
       d.first_name,
       d.last_name,
       t.name AS team_name,
       p.type,
       p.seconds,
       p.grid_places,
       p.points,
       p.reason,
       p.issued_at
FROM penalty p
JOIN race ra  ON ra.race_id = p.race_id
JOIN season s ON s.season_id = ra.season_id
JOIN driver d ON d.driver_id = p.driver_id
JOIN team t   ON t.team_id = p.team_id;
