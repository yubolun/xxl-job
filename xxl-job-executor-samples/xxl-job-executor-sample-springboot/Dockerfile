FROM eclipse-temurin:8-jre
LABEL maintainer="xuxueli"

ENV PARAMS=""

ENV TZ=PRC
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

COPY target/xxl-job-executor-sample-springboot-*.jar /tmp/

RUN set -eux; \
    jar_file="$(find /tmp -maxdepth 1 -type f -name 'xxl-job-executor-sample-springboot-*.jar' ! -name '*-sources.jar' ! -name '*-javadoc.jar' | head -n 1)"; \
    test -n "${jar_file}"; \
    cp "${jar_file}" /app.jar; \
    rm -f /tmp/xxl-job-executor-sample-springboot-*.jar

EXPOSE 19991 19992 19993

ENTRYPOINT ["sh","-c","java -jar $JAVA_OPTS /app.jar $PARAMS"]
