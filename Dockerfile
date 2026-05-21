# syntax=docker/dockerfile:1

# Build stage
FROM maven:3.9-eclipse-temurin-17-alpine AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN --mount=type=cache,target=/root/.m2 mvn package -DskipTests -q

# Runtime stage
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

RUN addgroup -S appgroup && adduser -S appuser -G appgroup

COPY --from=build --chown=appuser:appgroup /app/target/demo-0.0.1.jar app.jar

RUN mkdir -p /app/data && chown appuser:appgroup /app/data

ENV PORT=8000 \
    NAME_DB="jdbc:h2:file:./data/devsu" \
    USERNAME_DB=user \
    PASSWORD_DB=password

USER appuser

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:${PORT}/api || exit 1

ENTRYPOINT ["java", "-jar", "app.jar"]
