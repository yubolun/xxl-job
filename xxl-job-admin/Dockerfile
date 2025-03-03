FROM dockerhub.kubekey.local/library/java:v21
USER root
#docker run -e PARAMS="--server.port 9090"
#RUN /bin/cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && echo 'Asia/Shanghai' >/etc/timezone
COPY  ./target/xxl-job-admin-3.0.0.jar /opt
WORKDIR /opt
EXPOSE 8080
RUN chmod +x ./xxl-job-admin-3.0.0.jar

USER 1000
#
ENTRYPOINT ["/bin/sh","-c","java -Dfile.encoding=utf8 -jar xxl-job-admin-3.0.0.jar"]
