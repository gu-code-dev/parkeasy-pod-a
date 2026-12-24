# Stage 1: Build and publish using the .NET 10 SDK
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy project files first so Docker caches the NuGet restore layer
COPY global.json Directory.Build.props ./
COPY src/ParkEasy.Api/ParkEasy.Api.csproj src/ParkEasy.Api/
COPY src/ParkEasy.Application/ParkEasy.Application.csproj src/ParkEasy.Application/
COPY src/ParkEasy.Domain/ParkEasy.Domain.csproj src/ParkEasy.Domain/
COPY src/ParkEasy.Infrastructure/ParkEasy.Infrastructure.csproj src/ParkEasy.Infrastructure/
COPY src/ParkEasy.ML/ParkEasy.ML.csproj src/ParkEasy.ML/
RUN dotnet restore src/ParkEasy.Api/ParkEasy.Api.csproj

# Copy remaining source and publish Release output
COPY src/ src/
RUN dotnet publish src/ParkEasy.Api/ParkEasy.Api.csproj -c Release -o /app --no-restore

# Stage 2: Runtime image (smaller, no SDK)
FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app .

# Run as the built-in non-root 'app' user
USER $APP_UID
ENTRYPOINT ["dotnet", "ParkEasy.Api.dll"]
