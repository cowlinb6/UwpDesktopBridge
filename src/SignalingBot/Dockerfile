# ---- build ----
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY SignalingBot.csproj ./
RUN dotnet restore SignalingBot.csproj
COPY . ./
RUN dotnet publish SignalingBot.csproj -c Release -o /app /p:UseAppHost=false

# ---- runtime (Linux) ----
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
COPY --from=build /app ./

# Single signaling port; HTTPS is terminated by the ngrok tunnel / reverse proxy.
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080

ENTRYPOINT ["dotnet", "SignalingBot.dll"]
