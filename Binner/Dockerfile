FROM ubuntu

ARG VERSION=0.0.0
ARG PORT=8090
ENV BINNER_VERSION=${VERSION}
ENV BINNER_CONFIG=/config/appsettings.json
ENV BINNER_NLOGCONFIG=/config/nlog.config

LABEL org.opencontainers.image.version=${VERSION}
LABEL org.opencontainers.image.source="https://github.com/replaysMike/Binner"
LABEL org.opencontainers.image.vendor="Binner"
LABEL org.opencontainers.image.url="https://binner.io"
LABEL org.opencontainers.image.authors="Michael Brown - support@binner.io"
LABEL org.opencontainers.image.licenses="GPL-3.0"
LABEL org.opencontainers.image.documentation="https://github.com/replaysMike/Binner/blob/master/README.md"
LABEL org.opencontainers.image.description="Binner is a free open-source parts inventory tracking system you can run locally in Windows or Unix environments."

RUN echo "Building image for Binner ${VERSION} on default port ${PORT}"

EXPOSE ${PORT}
WORKDIR /app

#install tools
RUN apt-get -y update; apt-get -y install sudo sed curl wget libicu-dev apt-transport-https ca-certificates

RUN echo "Downloading Binner ${VERSION}"

# download the latest release
#RUN cd /app && curl -sS https://api.github.com/repos/replaysMike/Binner/releases/latest | grep "browser_download_url.*Binner_linux-x64" | cut -d : -f 2,3 | xargs wget -O Binner_linux-x64.tar.gz && tar zxfp ./Binner_linux-x64.tar.gz && chmod +x ./Binner.Web && chmod +x ./install-as-service.sh && chmod +x ./install-certificate.sh

# download a local release
#RUN cd /app && wget -nv -O Binner_linux-x64.tar.gz http://192.168.1.183:8080/Binner_linux-x64.tar.gz && tar zxfp ./Binner_linux-x64.tar.gz && chmod +x ./Binner.Web && chmod +x ./install-as-service.sh && chmod +x ./install-certificate.sh

# download a specified release
RUN cd /app && wget -nv -O Binner_linux-x64.tar.gz https://github.com/replaysMike/Binner/releases/download/v${VERSION}/Binner_linux-x64-${VERSION}.tar.gz && tar zxfp ./Binner_linux-x64.tar.gz && chmod +x ./Binner.Web && chmod +x ./install-as-service.sh && chmod +x ./install-certificate.sh

RUN echo "$(date "+%d.%m.%Y %T") Built from Binner ${VERSION}" > /build_date.info # buildkit

RUN useradd app

RUN chown -R app /app && ls -al /app
# create app configuration (also create a symlink at the end, because Microsoft's logger insists on it being there)
RUN mkdir /config && mv -vn /app/appsettings.json /config && mv -vn /app/nlog.config /config && ln -s /config/appsettings.json /app/appsettings.json

# create database location (Sqlite only)
RUN mkdir -p /data
RUN sed -i -e 's/.\/db\/binner.db/\/data\/binner.db/g' /config/appsettings.json

# create userfiles location
RUN mkdir -p /userfiles
RUN sed -i -e 's/.\/UserFiles/\/userfiles/g' /config/appsettings.json

# create app certificates location
RUN mv -vn /app/Certificates /certificates
RUN sed -i -e 's/.\/Certificates\/localhost.pfx/\/certificates\/localhost.pfx/g' /config/appsettings.json

 # create a symlink for the logs
RUN ln -s /app/logs /logs
RUN sed -i -e 's/.\/logs\//\/logs\//g' /config/nlog.config

RUN cat /config/appsettings.json

RUN chown -R app /app /config /data /userfiles /certificates /logs

# keep a copy of the default configuration, restored by the entrypoint when /config is an empty bind mount
RUN mkdir /defaults && cp /config/appsettings.json /config/nlog.config /defaults/

# the entrypoint starts as root, gives the data folders to PUID:PGID, then runs Binner as that user.
# Defaults to the "app" user of this image; on Unraid for example use PUID=99 PGID=100.
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod 755 /usr/local/bin/docker-entrypoint.sh
ENV PUID=1001
ENV PGID=1001

VOLUME ["/config", "/data", "/userfiles", "/certificates", "/logs"]

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["./Binner.Web"]
