# Task 1: Data Cube Design for Bus Transportation Data Warehouse

## Part (1): Data Cube Specification

### Business Context
The bus transportation company maintains an operational database tracking bus locations through trip segments. The company needs a data warehouse to analyze historical data about bus operations, driver performance, fuel consumption, and trip patterns over time.

### Data Cube Design

#### Fact Table: **BUS_TRIP_FACT**

The central fact table captures each instance of a bus traveling through a trip segment, which is the atomic level of granularity for analysis.

#### Measures (Quantitative Data)

1. **kilometers_traveled** - Distance traveled by the bus on a trip segment (numeric, additive)
2. **trip_count** - Number of trips performed (numeric, additive, typically 1 per fact record, aggregated for analysis)
3. **duration_minutes** - Time duration for traveling the trip segment (numeric, semi-additive - can average)
4. **fuel_consumption_liters** - Fuel consumed during the trip segment (numeric, additive)
5. **driver_count** - Count of distinct drivers (numeric, distinct count, non-additive)
6. **bus_count** - Count of distinct buses (numeric, distinct count, non-additive)

#### Dimensions and Hierarchies

##### 1. **TIME Dimension**
Hierarchy (bottom-up):
- **Day** → **Month** → **Year**

Attributes:
- date_id (primary key)
- day_number
- day_name (Monday, Tuesday, etc.)
- month_number
- month_name
- quarter
- year
- is_weekend
- is_holiday

##### 2. **BUS Dimension**
Hierarchy (bottom-up):
- **Bus** → **Bus Model** → **Manufacturer**

Attributes:
- bus_id (primary key)
- bus_registration_number
- bus_model_id
- bus_model_name
- seating_capacity
- fuel_type
- manufacturer_id
- manufacturer_name
- manufacturer_country
- year_of_manufacture
- current_status

##### 3. **DRIVER Dimension**
Hierarchy (bottom-up):
- **Driver** → **Driver Type** → **Region**

Attributes:
- driver_id (primary key)
- driver_name
- license_number
- hire_date
- experience_years
- driver_type (full-time, part-time, contractor)
- home_region
- certification_level

##### 4. **TRIP Dimension**
Hierarchy (bottom-up):
- **Trip Segment** → **Trip** → **Route**

Attributes:
- trip_id (primary key)
- trip_name
- trip_segment_id
- segment_sequence_number
- segment_name
- segment_start_location
- segment_end_location
- segment_distance_km
- route_id
- route_name
- route_type (city, intercity, express)
- total_trip_distance

##### 5. **DEPOT Dimension**
Hierarchy (bottom-up):
- **Depot** → **City** → **Region** → **Country**

Attributes:
- depot_id (primary key)
- depot_name
- depot_address
- city_id
- city_name
- city_population
- region_id
- region_name
- country_id
- country_name
- depot_capacity
- depot_manager

##### 6. **DIRECTION Dimension**
Simple dimension (no hierarchy):

Attributes:
- direction_id (primary key)
- direction_name (Forward, Backward)
- direction_code (FWD, BWD)

### Mapping Business Requirements to Data Cube

The designed data cube supports all seven business applications:

1. **Total kilometers per bus per time period**: 
   - Aggregate `kilometers_traveled` by BUS dimension and TIME dimension (Year/Month/Day levels)

2. **Total trips per bus, per driver, per time period**: 
   - Aggregate `trip_count` by BUS dimension, DRIVER dimension, and TIME dimension

3. **Total drivers per trip**: 
   - Distinct count of `driver_count` by TRIP dimension

4. **Total buses per trip segment/trip per time period**: 
   - Distinct count of `bus_count` by TRIP dimension (segment/trip levels) and TIME dimension

5. **Average duration per trip segment/trip per time period**: 
   - Average of `duration_minutes` by TRIP dimension and TIME dimension

6. **Total fuel consumption per trip segment/trip/bus model/manufacturer per time period**: 
   - Sum `fuel_consumption_liters` by TRIP dimension, BUS dimension (at model/manufacturer levels), and TIME dimension

7. **Total trips per bus, per depot, per city**: 
   - Sum `trip_count` by BUS dimension and DEPOT dimension (at depot/city levels)

---

## Part (2): Three-Dimensional Data Cube Visualization

### Selected Dimensions and Measure

**Dimensions:**
1. **TIME** (Day level) - 4 values: 2024-01-01, 2024-01-02, 2024-01-03, 2024-01-04
2. **BUS** (Bus Model level) - 4 values: Volvo-B8R, Mercedes-Citaro, Scania-K280, MAN-Lion
3. **TRIP** (Trip level) - 4 values: Route-101, Route-202, Route-303, Route-404

**Measure:** 
- **fuel_consumption_liters** (Total Fuel Consumption in Liters)

### Data Cube Representation

```
                                           TIME Dimension
                                    2024-01-01  2024-01-02  2024-01-03  2024-01-04
                                    
    TRIP                           ┌───────────────────────────────────────────────┐
    Dimension                      │                                               │
                                   │                2024-01-03                     │
                Route-404          │                   ╱                           │
                   ╱               │              450 ╱                            │
              Route-303            │             ╱   ╱                             │
                 ╱                 │        380 ╱   ╱ 420                          │
            Route-202              │       ╱   ╱   ╱                               │
               ╱                   │  290 ╱   ╱   ╱ 410                            │
          Route-101                │ ╱   ╱   ╱   ╱                                 │
             │                     │╱   ╱   ╱   ╱ 360                              │
             │                     │   ╱   ╱   ╱                                   │
             │            2024-01-02  ╱   ╱   ╱                                    │
             │                 ╱  │  ╱   ╱ 350                                     │
             │            320 ╱   │ ╱   ╱                                          │
             │           ╱   ╱    │╱   ╱ 340                                       │
             │      250 ╱   ╱     │   ╱                                            │
             │     ╱   ╱   ╱ 310  │  ╱ 390                                         │
             │270 ╱   ╱   ╱       │ ╱                                              │
             │   ╱   ╱   ╱ 300    │╱ 370                                           │
             │  ╱   ╱   ╱         │                                                │
    2024-01-01  ╱   ╱   ╱         │              2024-01-04                        │
         ╱   │ ╱   ╱ 330          │                                                │
    260 ╱    │╱   ╱               │                                                │
       ╱     │   ╱ 320            │                                                │
      ╱      │  ╱                 │                                                │
     ╱       │ ╱ 280              │                                                │
    ╱        │╱                   │                                                │
   └─────────┴────────────────────┴────────────────────────────────────────────────┘
   Volvo-B8R    Mercedes-Citaro    Scania-K280    MAN-Lion
                        
                        BUS Dimension (Bus Model level)
```

### Sample Data Values (Fuel Consumption in Liters)

| Bus Model / Trip | Route-101 | Route-202 | Route-303 | Route-404 |
|------------------|-----------|-----------|-----------|-----------|
| **2024-01-01**   |           |           |           |           |
| Volvo-B8R        | 260       | 270       | 250       | 290       |
| Mercedes-Citaro  | 280       | 300       | 310       | 330       |
| Scania-K280      | 320       | 340       | 350       | 370       |
| MAN-Lion         | 360       | 390       | 410       | 420       |
| **2024-01-02**   |           |           |           |           |
| Volvo-B8R        | 265       | 275       | 255       | 295       |
| Mercedes-Citaro  | 285       | 305       | 315       | 335       |
| Scania-K280      | 325       | 345       | 355       | 375       |
| MAN-Lion         | 365       | 395       | 415       | 425       |
| **2024-01-03**   |           |           |           |           |
| Volvo-B8R        | 270       | 280       | 260       | 300       |
| Mercedes-Citaro  | 290       | 310       | 320       | 340       |
| Scania-K280      | 330       | 350       | 360       | 380       |
| MAN-Lion         | 370       | 400       | 420       | 430       |
| **2024-01-04**   |           |           |           |           |
| Volvo-B8R        | 275       | 285       | 265       | 305       |
| Mercedes-Citaro  | 295       | 315       | 325       | 345       |
| Scania-K280      | 335       | 355       | 365       | 385       |
| MAN-Lion         | 375       | 405       | 425       | 435       |

### Example Queries Using This Data Cube

1. **Total fuel consumption for Volvo-B8R buses on Route-101 across all dates:**
   - Sum cells: 260 + 265 + 270 + 275 = 1,070 liters

2. **Total fuel consumption on 2024-01-01 across all buses and trips:**
   - Sum of the entire 2024-01-01 slice: 4,960 liters

3. **Average fuel consumption for Route-303 on Mercedes-Citaro:**
   - Average: (310 + 315 + 320 + 325) / 4 = 317.5 liters

4. **Compare fuel efficiency between bus models on Route-202:**
   - Volvo-B8R: 1,110 liters (most efficient)
   - Mercedes-Citaro: 1,230 liters
   - Scania-K280: 1,390 liters
   - MAN-Lion: 1,590 liters (least efficient)

### Drill-Down and Roll-Up Operations

**Drill-Down Examples:**
- From Year → Month → Day level in TIME dimension
- From Manufacturer → Bus Model → Individual Bus in BUS dimension
- From Route → Trip → Trip Segment in TRIP dimension

**Roll-Up Examples:**
- Aggregate daily fuel consumption to monthly or yearly totals
- Aggregate individual bus data to bus model or manufacturer level
- Aggregate trip segment data to complete trip or route level

**Slice Operation:**
- View fuel consumption for only 2024-01-02 (fixing TIME to a single value)
- View data for only Scania-K280 buses (fixing BUS to a single model)

**Dice Operation:**
- Extract a sub-cube showing fuel consumption for:
  - Dates: 2024-01-01 to 2024-01-02
  - Buses: Volvo-B8R and Mercedes-Citaro
  - Trips: Route-101 and Route-202

---

## Conclusion

This data cube design provides a comprehensive framework for the bus transportation company's data warehouse, supporting all seven business requirements through well-defined dimensions, hierarchies, and measures. The hierarchical structure enables flexible analysis at various levels of granularity, from detailed trip segment analysis to high-level aggregations by manufacturer, region, and time period.
