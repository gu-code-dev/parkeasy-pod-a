
# Stage 1: Build the application
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build

WORKDIR /src

# Copy solution and project files
COPY ParkEasy.sln ./
COPY src/ParkEasy.Api/ParkEasy.Api.csproj src/ParkEasy.Api/
COPY src/ParkEasy.Application/ParkEasy.Application.csproj src/ParkEasy.Application/
COPY src/ParkEasy.Infrastructure/ParkEasy.Infrastructure.csproj src/ParkEasy.Infrastructure/
COPY src/ParkEasy.Domain/ParkEasy.Domain.csproj src/ParkEasy.Domain/
COPY src/ParkEasy.ML/ParkEasy.ML.csproj src/ParkEasy.ML/

# Restore dependencies
RUN dotnet restore src/ParkEasy.Api/ParkEasy.Api.csproj

# Copy the remaining source code
COPY src/ src/

# Publish the API
RUN dotnet publish src/ParkEasy.Api/ParkEasy.Api.csproj \
    -c Release \
    -o /app/publish \
    --no-restore

# Stage 2: Run the application
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final

WORKDIR /app

# Install curl for the Docker health check
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

# Run the application as a non-root user
USER app

# Configure the application port
ENV ASPNETCORE_HTTP_PORTS=8080

EXPOSE 8080

# Copy published application
COPY --from=build /app/publish .

# Start the API
ENTRYPOINT ["dotnet", "ParkEasy.Api.dll"]
