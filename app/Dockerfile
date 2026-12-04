
# ==========================================
# VoteApp - Spring Boot Docker Configuration
# Java 17 Runtime
# ==========================================

FROM eclipse-temurin:17-jre-jammy

# Set application working directory
WORKDIR /app

# Create non-root application user
RUN groupadd -r appgroup && \
    useradd -r -g appgroup appuser

# Copy Spring Boot executable JAR
COPY --chown=appuser:appgroup target/app-ver.jar /app/app.jar

# Application port
EXPOSE 8080

# Run application as non-root user
USER appuser

# Start Spring Boot application
ENTRYPOINT ["java", "-XX:+UseContainerSupport", "-XX:MaxRAMPercentage=75.0", "-jar", "/app/app.jar"]
