FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY TestAPI.sln ./
COPY TestAPI/TestAPI.csproj TestAPI/
COPY TestAPI.Model/TestAPI.Model.csproj TestAPI.Model/
COPY TestAPI.Repository/TestAPI.Repository.csproj TestAPI.Repository/
COPY TestAPI.Service/TestAPI.Service.csproj TestAPI.Service/

RUN dotnet restore TestAPI.sln

COPY . .
RUN dotnet publish TestAPI/TestAPI.csproj \
    --configuration Release \
    --no-restore \
    --output /app/publish \
    /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app

ENV ASPNETCORE_HTTP_PORTS=8080
EXPOSE 8080

COPY --from=build --chown=$APP_UID:$APP_UID /app/publish .
USER $APP_UID

ENTRYPOINT ["dotnet", "TestAPI.dll"]
