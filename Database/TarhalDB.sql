/* ============================================================
   Tarhal – database schema for SQL Server (TarhalDB)
   Matches Models/TarhalDbContext.cs (EF Core, database-first).
   Run in SSMS / Visual Studio against (localdb)\MSSQLLocalDB.
   ============================================================ */
IF DB_ID('TarhalDB') IS NULL CREATE DATABASE TarhalDB;
GO
USE TarhalDB;
GO

/* ---------- Users ---------- */
CREATE TABLE dbo.[User](
    user_id   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    username  VARCHAR(50)  NOT NULL,
    [password] VARCHAR(50) NOT NULL,
    user_type VARCHAR(255) NOT NULL,
    CONSTRAINT user_username_unique UNIQUE (username)
);
CREATE TABLE dbo.UserInfo(
    Id INT NOT NULL PRIMARY KEY,
    un VARCHAR(50) NULL
);
CREATE TABLE dbo.Admin(
    admin_id INT NOT NULL PRIMARY KEY,
    CONSTRAINT Admin_user_id_foreign FOREIGN KEY (admin_id) REFERENCES dbo.[User](user_id)
);
CREATE TABLE dbo.Tourist(
    tourist_id  INT NOT NULL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(100) NOT NULL,
    travel_time INT NULL,
    CONSTRAINT tourist_email_unique UNIQUE (email),
    CONSTRAINT Tourist_user_id_foreign FOREIGN KEY (tourist_id) REFERENCES dbo.[User](user_id)
);
CREATE TABLE dbo.ServiceProvider(
    provider_id  INT NOT NULL PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15)  NOT NULL,
    email        VARCHAR(100) NOT NULL,
    CONSTRAINT serviceprovider_email_unique UNIQUE (email),
    CONSTRAINT ServiceProvider_user_id_foreign FOREIGN KEY (provider_id) REFERENCES dbo.[User](user_id)
);

/* ---------- Services ---------- */
CREATE TABLE dbo.Service(
    service_id  INT NOT NULL PRIMARY KEY,
    [Type]      VARCHAR(50)  NULL,
    Destination VARCHAR(100) NULL,
    provider_id INT NOT NULL,
    CONSTRAINT service_provider_id_foreign FOREIGN KEY (provider_id) REFERENCES dbo.ServiceProvider(provider_id)
);

/* NOTE: columns rate / rates_count / time_taken are kept LAST so the Excel
   bulk-import tool (column order = Excel order) still works. */
CREATE TABLE dbo.Accommodation(
    accommodation_id        INT NOT NULL PRIMARY KEY,
    provider_id             INT NOT NULL,
    name                    VARCHAR(100) NOT NULL,
    [type]                  VARCHAR(255) NOT NULL,
    phone_number            INT NOT NULL,
    price_per_night         VARCHAR(255) NULL,
    description             TEXT NULL,
    amenities               TEXT NOT NULL,
    address                 VARCHAR(255) NOT NULL,
    longitude               DECIMAL(18,15) NOT NULL,
    latitude                DECIMAL(18,15) NOT NULL,
    accommodation_available INT NOT NULL DEFAULT 1,
    bookingAvailability     INT NOT NULL DEFAULT 0,
    url                     VARCHAR(455) NULL,
    rate                    FLOAT NOT NULL DEFAULT 0,
    rates_count             INT NULL,
    CONSTRAINT fk_accommodation_service FOREIGN KEY (accommodation_id) REFERENCES dbo.Service(service_id)
);
CREATE TABLE dbo.Restaurant(
    restaurant_id       INT NOT NULL PRIMARY KEY,
    provider_id         INT NOT NULL,
    name                VARCHAR(100) NOT NULL,
    description         TEXT NULL,
    url                 VARCHAR(455) NOT NULL,
    address             VARCHAR(255) NOT NULL,
    longitude           DECIMAL(18,15) NOT NULL,
    latitude            DECIMAL(18,15) NOT NULL,
    bookingAvailability INT NOT NULL DEFAULT 0,
    cuisine_type        VARCHAR(50) NULL,
    price_range         VARCHAR(50) NULL,
    rate                FLOAT NOT NULL DEFAULT 0,
    rates_count         INT NULL,
    CONSTRAINT fk_restaurant_service FOREIGN KEY (restaurant_id) REFERENCES dbo.Service(service_id)
);
CREATE TABLE dbo.Attraction(
    attraction_id       INT NOT NULL PRIMARY KEY,
    provider_id         INT NOT NULL,
    name                VARCHAR(100) NULL,
    description         TEXT NULL,
    [type]              VARCHAR(255) NULL,
    popular_times       TEXT NULL,
    admission_fee       VARCHAR(200) NULL,
    opening_hours       VARCHAR(200) NULL,
    bookingAvailability INT NOT NULL DEFAULT 0,
    address             VARCHAR(255) NULL,
    longitude           DECIMAL(18,15) NULL,
    latitude            DECIMAL(18,15) NULL,
    rate                FLOAT NOT NULL DEFAULT 0,
    rates_count         INT NULL,
    time_taken          FLOAT NULL,
    CONSTRAINT fk_attraction_service FOREIGN KEY (attraction_id) REFERENCES dbo.Service(service_id)
);
CREATE TABLE dbo.Activity(
    activity_id         INT NOT NULL PRIMARY KEY,
    provider_id         INT NOT NULL,
    name                VARCHAR(100) NULL,
    description         TEXT NULL,
    address             VARCHAR(255) NOT NULL,
    [type]              VARCHAR(255) NULL,
    price               DECIMAL(10,2) NULL,
    category            VARCHAR(3) NOT NULL,
    schedule            VARCHAR(350) NULL,
    policies            TEXT NULL,
    bookingAvailability INT NOT NULL DEFAULT 0,
    longitude           DECIMAL(18,15) NOT NULL,
    latitude            DECIMAL(18,15) NOT NULL,
    rate                FLOAT NULL DEFAULT 0,
    rates_count         INT NULL,
    time_taken          FLOAT NOT NULL DEFAULT 0,
    CONSTRAINT fk_activity_service FOREIGN KEY (activity_id) REFERENCES dbo.Service(service_id)
);
CREATE TABLE dbo.[Image](
    ImageID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ServiceID INT NULL,
    ImageData VARBINARY(MAX) NULL,
    CONSTRAINT Image_service_id_foreign FOREIGN KEY (ServiceID) REFERENCES dbo.Service(service_id)
);
CREATE TABLE dbo.Bookings(
    tourist_id INT NOT NULL,
    service_id INT NOT NULL,
    PRIMARY KEY (tourist_id, service_id),
    CONSTRAINT bookings_service_id_foreign FOREIGN KEY (service_id) REFERENCES dbo.Service(service_id)
);

/* ---------- Plans ---------- */
CREATE TABLE dbo.[Plan](
    plan_id     INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    tourist_id  INT NOT NULL,
    name        VARCHAR(100) NULL,
    date_begin  DATE NOT NULL,
    date_end    DATE NOT NULL,
    budget      VARCHAR(5) NULL,
    preferences VARCHAR(100) NULL,
    trip_type   NCHAR(10) NULL,
    destination VARCHAR(50) NULL,
    travel_time FLOAT NULL,
    CONSTRAINT plan_tourist_id_foreign FOREIGN KEY (tourist_id) REFERENCES dbo.Tourist(tourist_id)
);
CREATE TABLE dbo.Plan_Accommodation(
    plan_id INT NOT NULL, accommodation_id INT NOT NULL, day_num INT NOT NULL,
    PRIMARY KEY (plan_id, day_num),
    CONSTRAINT Plan_Accommodation_foreign FOREIGN KEY (plan_id) REFERENCES dbo.[Plan](plan_id),
    CONSTRAINT fk_accomodation_plan_Accomodation FOREIGN KEY (accommodation_id) REFERENCES dbo.Service(service_id)
);
CREATE TABLE dbo.Plan_Activity(
    plan_id INT NOT NULL, activity_id INT NOT NULL, day_num INT NOT NULL,
    PRIMARY KEY (plan_id, day_num),
    CONSTRAINT Plan_Activity_foreign FOREIGN KEY (plan_id) REFERENCES dbo.[Plan](plan_id),
    CONSTRAINT fk_activity_plan_Activity FOREIGN KEY (activity_id) REFERENCES dbo.Service(service_id)
);
CREATE TABLE dbo.Plan_Attraction(
    plan_id INT NOT NULL, attraction_id INT NOT NULL, day_num INT NOT NULL,
    PRIMARY KEY (plan_id, attraction_id, day_num),
    CONSTRAINT Plan_Attraction_foreign FOREIGN KEY (plan_id) REFERENCES dbo.[Plan](plan_id),
    CONSTRAINT fk_attraction_plan_Attraction FOREIGN KEY (attraction_id) REFERENCES dbo.Service(service_id)
);
CREATE TABLE dbo.Plan_Restaurant(
    plan_id INT NOT NULL, restaurant_id INT NOT NULL, day_num INT NOT NULL, arrange INT NOT NULL,
    PRIMARY KEY (plan_id, day_num, arrange),
    CONSTRAINT Plan_Restaurant_foreign FOREIGN KEY (plan_id) REFERENCES dbo.[Plan](plan_id),
    CONSTRAINT fk_restaurant_plan_Restaurant FOREIGN KEY (restaurant_id) REFERENCES dbo.Service(service_id)
);
GO

/* ---------- Views used by the recommendation system (training data) ----------
   One row per plan; <Service>_<id> = 1 if that service is in the plan, else 0. */
CREATE VIEW dbo.planAccommodation_view AS
SELECT
    p.plan_id,
    p.budget,
    p.trip_type,
    CAST(p.travel_time AS INT) AS travel_time,
    DATEDIFF(DAY, p.date_begin, p.date_end) + 1 AS duration,
    MAX(CASE WHEN x.accommodation_id = 31 THEN 1 ELSE 0 END) AS Accommodation_31,
    MAX(CASE WHEN x.accommodation_id = 32 THEN 1 ELSE 0 END) AS Accommodation_32,
    MAX(CASE WHEN x.accommodation_id = 33 THEN 1 ELSE 0 END) AS Accommodation_33,
    MAX(CASE WHEN x.accommodation_id = 34 THEN 1 ELSE 0 END) AS Accommodation_34,
    MAX(CASE WHEN x.accommodation_id = 35 THEN 1 ELSE 0 END) AS Accommodation_35,
    MAX(CASE WHEN x.accommodation_id = 36 THEN 1 ELSE 0 END) AS Accommodation_36,
    MAX(CASE WHEN x.accommodation_id = 37 THEN 1 ELSE 0 END) AS Accommodation_37,
    MAX(CASE WHEN x.accommodation_id = 38 THEN 1 ELSE 0 END) AS Accommodation_38,
    MAX(CASE WHEN x.accommodation_id = 39 THEN 1 ELSE 0 END) AS Accommodation_39,
    MAX(CASE WHEN x.accommodation_id = 40 THEN 1 ELSE 0 END) AS Accommodation_40,
    MAX(CASE WHEN x.accommodation_id = 41 THEN 1 ELSE 0 END) AS Accommodation_41,
    MAX(CASE WHEN x.accommodation_id = 42 THEN 1 ELSE 0 END) AS Accommodation_42,
    MAX(CASE WHEN x.accommodation_id = 43 THEN 1 ELSE 0 END) AS Accommodation_43,
    MAX(CASE WHEN x.accommodation_id = 44 THEN 1 ELSE 0 END) AS Accommodation_44,
    MAX(CASE WHEN x.accommodation_id = 45 THEN 1 ELSE 0 END) AS Accommodation_45
FROM dbo.[Plan] p
LEFT JOIN dbo.Plan_Accommodation x ON x.plan_id = p.plan_id
GROUP BY p.plan_id, p.budget, p.trip_type, p.travel_time, p.date_begin, p.date_end;
GO
CREATE VIEW dbo.planActivity_view AS
SELECT
    p.plan_id,
    p.budget,
    p.trip_type,
    CAST(p.travel_time AS INT) AS travel_time,
    DATEDIFF(DAY, p.date_begin, p.date_end) + 1 AS duration,
    CAST(p.preferences AS VARCHAR(8000)) AS tourist_preferences,
    MAX(CASE WHEN x.activity_id = 16 THEN 1 ELSE 0 END) AS Activity_16,
    MAX(CASE WHEN x.activity_id = 17 THEN 1 ELSE 0 END) AS Activity_17,
    MAX(CASE WHEN x.activity_id = 18 THEN 1 ELSE 0 END) AS Activity_18,
    MAX(CASE WHEN x.activity_id = 19 THEN 1 ELSE 0 END) AS Activity_19,
    MAX(CASE WHEN x.activity_id = 20 THEN 1 ELSE 0 END) AS Activity_20,
    MAX(CASE WHEN x.activity_id = 21 THEN 1 ELSE 0 END) AS Activity_21,
    MAX(CASE WHEN x.activity_id = 22 THEN 1 ELSE 0 END) AS Activity_22,
    MAX(CASE WHEN x.activity_id = 23 THEN 1 ELSE 0 END) AS Activity_23,
    MAX(CASE WHEN x.activity_id = 24 THEN 1 ELSE 0 END) AS Activity_24,
    MAX(CASE WHEN x.activity_id = 25 THEN 1 ELSE 0 END) AS Activity_25,
    MAX(CASE WHEN x.activity_id = 26 THEN 1 ELSE 0 END) AS Activity_26,
    MAX(CASE WHEN x.activity_id = 27 THEN 1 ELSE 0 END) AS Activity_27,
    MAX(CASE WHEN x.activity_id = 28 THEN 1 ELSE 0 END) AS Activity_28,
    MAX(CASE WHEN x.activity_id = 29 THEN 1 ELSE 0 END) AS Activity_29,
    MAX(CASE WHEN x.activity_id = 30 THEN 1 ELSE 0 END) AS Activity_30
FROM dbo.[Plan] p
LEFT JOIN dbo.Plan_Activity x ON x.plan_id = p.plan_id
GROUP BY p.plan_id, p.budget, p.trip_type, p.travel_time, p.date_begin, p.date_end, p.preferences;
GO
CREATE VIEW dbo.planAttraction_view AS
SELECT
    p.plan_id,
    p.budget,
    p.trip_type,
    CAST(p.travel_time AS INT) AS travel_time,
    DATEDIFF(DAY, p.date_begin, p.date_end) + 1 AS duration,
    CAST(p.preferences AS VARCHAR(8000)) AS tourist_preferences,
    MAX(CASE WHEN x.attraction_id = 1 THEN 1 ELSE 0 END) AS Attraction_1,
    MAX(CASE WHEN x.attraction_id = 2 THEN 1 ELSE 0 END) AS Attraction_2,
    MAX(CASE WHEN x.attraction_id = 3 THEN 1 ELSE 0 END) AS Attraction_3,
    MAX(CASE WHEN x.attraction_id = 4 THEN 1 ELSE 0 END) AS Attraction_4,
    MAX(CASE WHEN x.attraction_id = 5 THEN 1 ELSE 0 END) AS Attraction_5,
    MAX(CASE WHEN x.attraction_id = 6 THEN 1 ELSE 0 END) AS Attraction_6,
    MAX(CASE WHEN x.attraction_id = 7 THEN 1 ELSE 0 END) AS Attraction_7,
    MAX(CASE WHEN x.attraction_id = 8 THEN 1 ELSE 0 END) AS Attraction_8,
    MAX(CASE WHEN x.attraction_id = 9 THEN 1 ELSE 0 END) AS Attraction_9,
    MAX(CASE WHEN x.attraction_id = 10 THEN 1 ELSE 0 END) AS Attraction_10,
    MAX(CASE WHEN x.attraction_id = 11 THEN 1 ELSE 0 END) AS Attraction_11,
    MAX(CASE WHEN x.attraction_id = 12 THEN 1 ELSE 0 END) AS Attraction_12,
    MAX(CASE WHEN x.attraction_id = 13 THEN 1 ELSE 0 END) AS Attraction_13,
    MAX(CASE WHEN x.attraction_id = 14 THEN 1 ELSE 0 END) AS Attraction_14,
    MAX(CASE WHEN x.attraction_id = 15 THEN 1 ELSE 0 END) AS Attraction_15
FROM dbo.[Plan] p
LEFT JOIN dbo.Plan_Attraction x ON x.plan_id = p.plan_id
GROUP BY p.plan_id, p.budget, p.trip_type, p.travel_time, p.date_begin, p.date_end, p.preferences;
GO
CREATE VIEW dbo.planRestaurant_view AS
SELECT
    p.plan_id,
    p.budget,
    p.trip_type,
    CAST(p.travel_time AS INT) AS travel_time,
    DATEDIFF(DAY, p.date_begin, p.date_end) + 1 AS duration,
    MAX(CASE WHEN x.restaurant_id = 46 THEN 1 ELSE 0 END) AS Restaurant_46,
    MAX(CASE WHEN x.restaurant_id = 47 THEN 1 ELSE 0 END) AS Restaurant_47,
    MAX(CASE WHEN x.restaurant_id = 48 THEN 1 ELSE 0 END) AS Restaurant_48,
    MAX(CASE WHEN x.restaurant_id = 49 THEN 1 ELSE 0 END) AS Restaurant_49,
    MAX(CASE WHEN x.restaurant_id = 50 THEN 1 ELSE 0 END) AS Restaurant_50,
    MAX(CASE WHEN x.restaurant_id = 51 THEN 1 ELSE 0 END) AS Restaurant_51,
    MAX(CASE WHEN x.restaurant_id = 52 THEN 1 ELSE 0 END) AS Restaurant_52,
    MAX(CASE WHEN x.restaurant_id = 53 THEN 1 ELSE 0 END) AS Restaurant_53,
    MAX(CASE WHEN x.restaurant_id = 54 THEN 1 ELSE 0 END) AS Restaurant_54,
    MAX(CASE WHEN x.restaurant_id = 55 THEN 1 ELSE 0 END) AS Restaurant_55,
    MAX(CASE WHEN x.restaurant_id = 56 THEN 1 ELSE 0 END) AS Restaurant_56,
    MAX(CASE WHEN x.restaurant_id = 57 THEN 1 ELSE 0 END) AS Restaurant_57,
    MAX(CASE WHEN x.restaurant_id = 58 THEN 1 ELSE 0 END) AS Restaurant_58,
    MAX(CASE WHEN x.restaurant_id = 59 THEN 1 ELSE 0 END) AS Restaurant_59
FROM dbo.[Plan] p
LEFT JOIN dbo.Plan_Restaurant x ON x.plan_id = p.plan_id
GROUP BY p.plan_id, p.budget, p.trip_type, p.travel_time, p.date_begin, p.date_end;
GO

/* ---------- OPTIONAL seed: provider + service rows --------------------------
   The Excel files reference provider_id = 2 and service ids:
     Attractions 1-15, Activities 16-30, Accommodations 31-45, Restaurants 46-59.
   Service.Type / Destination values below are ASSUMPTIONS – adjust to yours.
   Import the Excel data AFTER running this block. */
SET IDENTITY_INSERT dbo.[User] ON;
INSERT INTO dbo.[User](user_id, username, [password], user_type) VALUES
    (1, 'admin',     'CHANGE_ME', 'Admin'),
    (2, 'provider1', 'CHANGE_ME', 'ServiceProvider');
SET IDENTITY_INSERT dbo.[User] OFF;
INSERT INTO dbo.Admin(admin_id) VALUES (1);
INSERT INTO dbo.ServiceProvider(provider_id, name, phone_number, email)
VALUES (2, 'Tarhal Data Provider', '00000000', 'provider@example.com');

;WITH n AS (SELECT TOP (59) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS id FROM sys.all_objects)
INSERT INTO dbo.Service(service_id, [Type], Destination, provider_id)
SELECT id,
       CASE WHEN id BETWEEN 1  AND 15 THEN 'Attraction'
            WHEN id BETWEEN 16 AND 30 THEN 'Activity'
            WHEN id BETWEEN 31 AND 45 THEN 'Accommodation'
            ELSE 'Restaurant' END,
       'Dhofar', 2
FROM n;
GO
