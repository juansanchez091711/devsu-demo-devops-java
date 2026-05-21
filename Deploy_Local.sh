#!/bin/bash
DOCKER_USER="juansanchez091711"
NAME_APP="app-java"
NAME_REPOSITORY="demo-devops-java"
TAG="latest"
PORT=8000


NAME_DB="jdbc:h2:file:./data/devsu"
USERNAME_DB="user"
PASSWORD_DB="password"


docker stop $NAME_APP 2>/dev/null
docker rm $NAME_APP 2>/dev/null


docker build -t $DOCKER_USER/$NAME_REPOSITORY:$TAG .

if [ $? -ne 0 ]; then
  echo "Error al construir la imagen"
  exit 1
fi

# Run
docker run -d \
  -p $PORT:$PORT \
  --name $NAME_APP \
  -e PORT=$PORT \
  -e NAME_DB=$NAME_DB \
  -e USERNAME_DB=$USERNAME_DB \
  -e PASSWORD_DB=$PASSWORD_DB \
  $DOCKER_USER/$NAME_REPOSITORY:$TAG

if [ $? -ne 0 ]; then
  echo "Hay un problema en la ejecucion"
  exit 1
else
  echo "El contenedor inicio correctamente"

  if docker ps --filter "name=$NAME_APP" --filter "status=running" | grep $NAME_APP > /dev/null; then
    echo "Para ingresar a la aplicación, copia la siguiente URL en tu navegador: http://localhost:$PORT/api/swagger-ui.html"
  else
    echo "El contenedor no está corriendo como se esperaba"
    exit 1
  fi
fi



