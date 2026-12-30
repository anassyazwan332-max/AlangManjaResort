#!/bin/sh
set -e
CP="/opt/derby/derby.jar:/opt/derby/derbynet.jar:/opt/derby/derbyclient.jar:/opt/derby/derbytools.jar"

# 1. start the database server (reachable only from inside this container)
mkdir -p /tmp/db
java -Xmx96m -Dderby.system.home=/tmp/db -cp "$CP" org.apache.derby.drda.NetworkServerControl start &
tries=0
until java -cp "$CP" org.apache.derby.drda.NetworkServerControl ping >/dev/null 2>&1; do
  tries=$((tries+1)); [ $tries -lt 60 ] || { echo "Database did not start"; exit 1; }
  sleep 2
done

# 2. create the tables the first time
if [ ! -d /tmp/db/alangmanja ]; then
  { echo "connect 'jdbc:derby://localhost:1527/alangmanja;create=true;user=app;password=app';"; cat /opt/app/database.sql; echo "exit;"; } > /tmp/init.sql
  java -cp "$CP" org.apache.derby.tools.ij /tmp/init.sql
fi

# 3. start the website on the port Render gives us
sed -i "s/port=\"8080\"/port=\"${PORT:-8080}\"/" /usr/local/tomcat/conf/server.xml
export CATALINA_OPTS="-Xmx220m"
exec catalina.sh run
