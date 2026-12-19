# --- STAGE 1: Build the .war file ---
FROM maven:3.9-eclipse-temurin-21 AS builder
WORKDIR /build
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests

# --- STAGE 2: Hardened Production Runtime ---
FROM tomcat:11.0-jdk21-temurin-noble

# Remove default Tomcat sample apps to reduce attack surface
RUN rm -rf /usr/local/tomcat/webapps/*

# Create a non-root user and give it ownership of Tomcat's directories
RUN useradd -r -u 1001 -m appuser \
    && chown -R appuser:appuser /usr/local/tomcat

# Copy ONLY the compiled .war file from Stage 1 as ROOT.war
COPY --from=builder --chown=appuser:appuser /build/target/order-app-1.0.war /usr/local/tomcat/webapps/ROOT.war

# Switch away from root
USER appuser

EXPOSE 8080

# Tell Docker how to verify the app is actually responding
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD curl -f http://localhost:8080/ || exit 1

# Exec form so Tomcat handles shutdown signals cleanly
CMD ["catalina.sh", "run"]
