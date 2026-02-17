--Check 22 drivers in 2026
SELECT COUNT(*) AS drivers_2026
FROM driver_contract dc
JOIN season s ON s.season_id = dc.season_id
WHERE s.year = 2026;

--driver standings
SELECT *
FROM v_driver_standings
WHERE year = 2026
ORDER BY total_points DESC, last_name;

--team standings
SELECT *
FROM v_team_standings
WHERE year = 2026
ORDER BY total_points DESC, team_name;

--monaco gp results
SELECT ra.name AS race_name, d.last_name, r.position, r.points, r.status
FROM result r
JOIN race ra ON ra.race_id = r.race_id
JOIN driver d ON d.driver_id = r.driver_id
WHERE ra.name = 'Monaco Grand Prix'
ORDER BY r.position;

--quali grid
SELECT *
FROM v_qualifying_best
WHERE year = 2026 AND race_name = 'Monaco Grand Prix'
ORDER BY grid_pos;

--pit stop stats
SELECT *
FROM v_pit_stop_stats
WHERE year = 2026 AND race_name = 'Monaco Grand Prix'
ORDER BY avg_stop_ms;