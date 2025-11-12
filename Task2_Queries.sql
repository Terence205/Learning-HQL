-- SQL Queries for Bus Transportation Data Warehouse

-- (i) Find the total number of kilometers travelled by each bus per year, per month, per day.
SELECT
    b.bus_registration,
    t.year,
    t.month,
    t.day,
    SUM(f.distance_travelled) AS total_kilometers
FROM
    BusTravelFact f
JOIN
    DimBus b ON f.bus_key = b.bus_key
JOIN
    DimTime t ON f.time_key = t.time_key
GROUP BY
    b.bus_registration,
    t.year,
    t.month,
    t.day
ORDER BY
    b.bus_registration,
    t.year,
    t.month,
    t.day;

-- (ii) Find the total number of trips performed per bus, per driver, per year, per month, per day.
-- Note: This query assumes a "trip" is counted for each segment traversal.
SELECT
    b.bus_registration,
    d.full_name AS driver_name,
    t.year,
    t.month,
    t.day,
    SUM(f.trip_count) AS total_trips
FROM
    BusTravelFact f
JOIN
    DimBus b ON f.bus_key = b.bus_key
JOIN
    DimDriver d ON f.driver_key = d.driver_key
JOIN
    DimTime t ON f.time_key = t.time_key
GROUP BY
    b.bus_registration,
    d.full_name,
    t.year,
    t.month,
    t.day
ORDER BY
    b.bus_registration,
    d.full_name,
    t.year,
    t.month,
    t.day;

-- (iii) Find the total number of drivers per trip.
SELECT
    tr.trip_name,
    COUNT(DISTINCT f.driver_key) AS total_drivers
FROM
    BusTravelFact f
JOIN
    DimTrip tr ON f.trip_key = tr.trip_key
GROUP BY
    tr.trip_name
ORDER BY
    tr.trip_name;

-- (iv) Find the total number of buses travel per trip segment, per trip, per year, per month, per day.
SELECT
    tr.trip_name,
    tr.segment_id,
    t.year,
    t.month,
    t.day,
    COUNT(DISTINCT f.bus_key) AS total_buses
FROM
    BusTravelFact f
JOIN
    DimTrip tr ON f.trip_key = tr.trip_key
JOIN
    DimTime t ON f.time_key = t.time_key
GROUP BY
    tr.trip_name,
    tr.segment_id,
    t.year,
    t.month,
    t.day
ORDER BY
    tr.trip_name,
    tr.segment_id,
    t.year,
    t.month,
    t.day;

-- (v) Find an average duration of bus travel per trip segment, per trip, per year, per month, per day.
SELECT
    tr.trip_name,
    tr.segment_id,
    t.year,
    t.month,
    t.day,
    AVG(f.travel_duration_minutes) AS average_duration_mins
FROM
    BusTravelFact f
JOIN
    DimTrip tr ON f.trip_key = tr.trip_key
JOIN
    DimTime t ON f.time_key = t.time_key
GROUP BY
    tr.trip_name,
    tr.segment_id,
    t.year,
    t.month,
    t.day
ORDER BY
    tr.trip_name,
    tr.segment_id,
    t.year,
    t.month,
    t.day;

-- (vi) Find the total fuel consumption per trip segment, per trip, per bus model, per manufacturer, per year, per month, per day.
SELECT
    b.manufacturer_name,
    b.model_name,
    tr.trip_name,
    tr.segment_id,
    t.year,
    t.month,
    t.day,
    SUM(f.fuel_consumed) AS total_fuel_consumption
FROM
    BusTravelFact f
JOIN
    DimBus b ON f.bus_key = b.bus_key
JOIN
    DimTrip tr ON f.trip_key = tr.trip_key
JOIN
    DimTime t ON f.time_key = t.time_key
GROUP BY
    b.manufacturer_name,
    b.model_name,
    tr.trip_name,
    tr.segment_id,
    t.year,
    t.month,
    t.day
ORDER BY
    b.manufacturer_name,
    b.model_name,
    tr.trip_name,
    tr.segment_id,
    t.year,
    t.month,
    t.day;

-- (vii) Find the total number of trips per bus, per depot, per city.
SELECT
    d.city,
    d.lot_number AS depot_lot_number,
    b.bus_registration,
    SUM(f.trip_count) AS total_trips
FROM
    BusTravelFact f
JOIN
    DimDepot d ON f.depot_key = d.depot_key
JOIN
    DimBus b ON f.bus_key = b.bus_key
GROUP BY
    d.city,
    d.lot_number,
    b.bus_registration
ORDER BY
    d.city,
    d.lot_number,
    b.bus_registration;
