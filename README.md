# F1 Championship Management System (PostgreSQL)

Relational database project for managing a Formula 1 season (2026 demo): drivers, teams, contracts, races, results, qualifying, pit stops, and lap-based analysis.

## Tech
- PostgreSQL
- DataGrip 

## How to run
Execute SQL files in this order:

1. `sql/01_schema.sql`
2. `sql/02_triggers.sql`
3. `sql/03_seed.sql`
4. `sql/04_views.sql`
5. `sql/05_demo_queries.sql` (optional)

## Features
- Normalized schema with foreign keys and constraints
- Driver contracts per season (`driver_contract`)
- Automatic points calculation via trigger
- Constraint trigger: max 2 drivers per team per season
- Validation trigger: result.team_id must match contract team_id for that season
- Qualifying table (Q1/Q2/Q3) + grid position
- Pit stop table + stats view
- Views for driver standings and constructors standings

## Example outputs
- `v_driver_standings` for championship ranking
- `v_team_standings` for constructors ranking
- `v_pit_stop_stats` for pit stop analysis
