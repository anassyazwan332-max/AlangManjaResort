FROM tomcat:9.0-jdk11-temurin

ENV M=https://repo1.maven.org/maven2 LIB=/usr/local/tomcat/lib
ADD $M/org/apache/derby/derby/10.14.2.0/derby-10.14.2.0.jar $LIB/derby.jar
ADD $M/org/apache/derby/derbynet/10.14.2.0/derbynet-10.14.2.0.jar $LIB/derbynet.jar
ADD $M/org/apache/derby/derbyclient/10.14.2.0/derbyclient-10.14.2.0.jar $LIB/derbyclient.jar
ADD $M/org/apache/derby/derbytools/10.14.2.0/derbytools-10.14.2.0.jar $LIB/derbytools.jar
ADD $M/org/apache/taglibs/taglibs-standard-spec/1.2.5/taglibs-standard-spec-1.2.5.jar $LIB/jstl-spec.jar
ADD $M/org/apache/taglibs/taglibs-standard-impl/1.2.5/taglibs-standard-impl-1.2.5.jar $LIB/jstl-impl.jar

COPY . /app
RUN rm -rf /usr/local/tomcat/webapps/* \
 && cp -r /app/web /usr/local/tomcat/webapps/ROOT \
 && mkdir -p /usr/local/tomcat/webapps/ROOT/WEB-INF/classes \
 && javac -encoding UTF-8 -cp "$LIB/*" -d /usr/local/tomcat/webapps/ROOT/WEB-INF/classes $(find /app/src/java -name '*.java')

# Start Java DB (create the database first if missing), then Tomcat on Render's port
CMD ["bash", "-c", "set -e; export CP=\"/usr/local/tomcat/lib/*\"; \
 if [ ! -d /data/alangmanja ]; then mkdir -p /data; \
 printf \"connect 'jdbc:derby:/data/alangmanja;create=true;user=app';\\nrun '/app/database.sql';\\nexit;\\n\" > /tmp/init.sql; \
 java -Dderby.stream.error.file=/tmp/derby.log -cp \"$CP\" org.apache.derby.tools.ij /tmp/init.sql; fi; \
 java -Xmx96m -Dderby.system.home=/data -cp \"$CP\" org.apache.derby.drda.NetworkServerControl start -noSecurityManager & \
 sed -i \"s/port=\\\"8080\\\"/port=\\\"${PORT:-10000}\\\"/\" /usr/local/tomcat/conf/server.xml; \
 export CATALINA_OPTS=-Xmx200m; exec catalina.sh run"]
