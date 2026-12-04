FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build

WORKDIR /src

COPY global.json ./

COPY Domain/Domain.csproj Domain/
COPY Application/Application.csproj Application/
COPY Services/Services.csproj Services/
COPY ProyecParadigBack/ProyecParadigBack.csproj ProyecParadigBack/

RUN dotnet restore ProyecParadigBack/ProyecParadigBack.csproj

COPY . .

RUN dotnet publish ProyecParadigBack/ProyecParadigBack.csproj \
    -c Release \
    -o /app/publish \
    --no-restore \
    /p:UseAppHost=false


FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime

WORKDIR /app

ENV ASPNETCORE_HTTP_PORTS=8080

EXPOSE 8080

COPY --from=build /app/publish .

RUN mkdir -p /app/logs && chown app:app /app/logs

USER app

ENTRYPOINT ["dotnet", "ProyecParadigBack.dll"]