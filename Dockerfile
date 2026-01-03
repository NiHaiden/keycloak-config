FROM quay.io/keycloak/keycloak:latest as builder

# Enable health and metrics support
ENV KC_HEALTH_ENABLED=true
ENV KC_METRICS_ENABLED=true

# Configure a database vendor
ENV KC_DB=postgres

WORKDIR /opt/keycloak
# for demonstration purposes only, please make sure to use proper certificates in production instead
RUN keytool -genkeypair -storepass password -storetype PKCS12 -keyalg RSA -keysize 2048 -dname "CN=server" -alias server -ext "SAN:c=DNS:localhost,IP:127.0.0.1" -keystore conf/server.keystore
#COPY ./apple-identity-provider-1.13.0.jar /opt/keycloak/providers/
COPY ./keycloak-theme-for-kc-22-to-25.jar /opt/keycloak/providers/
RUN /opt/keycloak/bin/kc.sh build

FROM quay.io/keycloak/keycloak:latest
COPY --from=builder /opt/keycloak/ /opt/keycloak/

# change these values to point to a running postgres instance
ENV KC_DB=postgres
#ENV KC_DB_URL=jdbc:postgresql://db:5432/keycloak
#ENV KC_DB_USERNAME=keycloak
#ENV KC_DB_PASSWORD=xcBRLe6Asfzbf3mT
ENV KC_HOSTNAME=id.woiken.cloud
ENV KC_HOSTNAME_URL=https://id.woiken.cloud

#COPY keywind.jar /opt/keycloak/providers/

ENTRYPOINT ["/opt/keycloak/bin/kc.sh"]
