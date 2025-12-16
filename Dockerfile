# Utiliser Eclipse Temurin JDK 17 comme image de base
FROM eclipse-temurin:17-jdk

# Définir le répertoire de travail
WORKDIR /app

# Copier le jar de l'application dans le container
COPY target/projetSC2-1.0.0.jar /app/projetSC2.jar

# Exposer le port 8082 pour Spring Boot
EXPOSE 8082

# Commande pour lancer l'application
ENTRYPOINT ["java", "-jar", "projetSC2.jar"]
