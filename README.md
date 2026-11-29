# Tarhal – Smart Trip Planning for Oman

Tarhal is a web platform that helps tourists plan trips in Oman and lets tourism service providers list and manage their services. Tourists enter their preferences and get a personalised day-by-day itinerary.

Final Year Project, B.Sc. in Computer Science, Sultan Qaboos University (Fall 2024).

## Demo

Watch the demo: [Tarhal demo (Google Drive)](https://drive.google.com/file/d/1tyIvHkZG6VWkNQiPt4HXo9nHs_De6D0n/view?usp=sharing)

## Features

**Tourists**
- Sign up and log in
- Plan a trip (governorate, trip type, budget, dates, travel time, preferences)
- Personalised recommendations for accommodations, restaurants, attractions and activities
- Automatic day-by-day itinerary
- Discover nearby places using the current location (Google Maps)

**Service providers**
- Register, and add, update and manage services from a dashboard

## How it works

- **Recommendations:** ML.NET SDCA Logistic Regression models, trained on previous tourists' plans (Dhofar data).
- **Itinerary:** K-Means clustering with Haversine distance groups nearby places into the same day.

## Tech stack

C#, ASP.NET Core MVC (.NET 8), Entity Framework Core, SQL Server, ML.NET, Google Maps API

## Getting started

**Requirements:** .NET 8 SDK, Visual Studio 2022, SQL Server LocalDB, a Google Maps API key.

1. Clone the repository and open `Tarhal_FYP.sln` in Visual Studio.
2. Create the database: run `Database/TarhalDB.sql` in SQL Server (SSMS or Visual Studio). Then import the service data from the Excel files in `Data/` into the matching tables.
3. Add your own keys (do not commit real keys or passwords):
   - **Email:** set `EmailSettings` (sender email and app password) in `Tarhal_FYP/appsettings.json`, or with `dotnet user-secrets`.
   - **Google Maps:** put your API key in `Views/Shared/_Layout.cshtml`, `Views/Tourist/Nearby.cshtml` and `Controllers/TouristController.cs`.
4. Run the project:
   ```bash
   cd Tarhal_FYP
   dotnet run --launch-profile https
   ```
   Then open https://localhost:7267.

## Team

Rayyan Sami Al Ismaili, Ghaidaa Al Rawahi, Suhaila Al Rashdi
