# Práctica 3.4 – Dockerizar una aplicación web

## 1. Objetivo de la práctica

El objetivo de esta práctica es dockerizar una aplicación web (el juego 2048), publicar su imagen en Docker Hub y desplegarla en una instancia EC2 de AWS.

Para ello utilizaremos varias herramientas:

- **Docker:** para crear y ejecutar contenedores.
- **Docker Hub:** para almacenar y compartir la imagen Docker.
- **GitHub:** para guardar el proyecto y su configuración.
- **GitHub Actions:** para automatizar la creación y publicación de la imagen.
- **AWS EC2:** para alojar la aplicación en un servidor accesible desde Internet.

El proceso general consiste en crear la imagen Docker, publicarla en Docker Hub y utilizarla posteriormente en el servidor de AWS.

## 2. Preparación del entorno

### 2.1. Crear la instancia EC2

En primer lugar, creamos una instancia EC2 en AWS utilizando Ubuntu como sistema operativo.

Durante la configuración:

1. Creamos la instancia y seleccionamos Ubuntu.
2. Configuramos el acceso mediante SSH.
3. Asignamos una dirección IP elástica para que la dirección pública del servidor no cambie.
4. Comprobamos que podemos conectarnos a la instancia desde nuestro equipo mediante SSH y Visual Studio Code.

La instancia EC2 será el servidor donde desplegaremos finalmente nuestra aplicación.

### 2.2. Crear el repositorio de GitHub

Creamos un repositorio en GitHub llamado `practica3.4`, donde guardaremos los archivos necesarios para realizar la práctica.

Desde nuestro equipo local trabajaremos en el proyecto y subiremos los cambios al repositorio.

### 2.3. Crear el repositorio en Docker Hub

Creamos un repositorio en Docker Hub llamado `nginx-2048`.

Este repositorio será el lugar donde publicaremos la imagen Docker para que posteriormente pueda descargarse desde otros equipos, como nuestra instancia EC2.

También generamos un **Access Token** en Docker Hub. Este token permite autenticar las operaciones de publicación de imágenes sin utilizar directamente la contraseña de nuestra cuenta.

## 3. Crear la imagen Docker

### 3.1. Crear el Dockerfile

En la raíz del proyecto creamos un archivo llamado `Dockerfile`.

Este archivo contiene las instrucciones necesarias para construir nuestra imagen. En nuestro caso, utilizamos Ubuntu como imagen base, instalamos NGINX y Git, descargamos el código del juego 2048 y configuramos NGINX para que se ejecute en primer plano.

El contenido del Dockerfile es:

```dockerfile
# Imagen base
FROM ubuntu:latest

# Actualizar paquetes e instalar NGINX y Git
RUN apt-get update && apt-get install -y nginx git

# Limpiar el directorio web de NGINX
RUN rm -f /var/www/html/*

# Descargar la aplicación web 2048
RUN git clone https://github.com/josejuansanchez/2048.git /var/www/html/

# Puerto utilizado por NGINX
EXPOSE 80

# Mantener NGINX ejecutándose en primer plano
CMD ["nginx", "-g", "daemon off;"]
```

### 3.2. Construir la imagen

Desde la terminal, situándonos en la carpeta donde se encuentra el Dockerfile, ejecutamos:

```bash
docker build -t nginx-2048 .
```

Con este comando Docker lee el Dockerfile y construye una imagen llamada `nginx-2048`.

### 3.3. Comprobar las imágenes creadas

Para consultar las imágenes disponibles en nuestro equipo ejecutamos:

```bash
docker images
```

Así podemos comprobar que la imagen se ha creado correctamente.

### 3.4. Etiquetar la imagen

Antes de subir la imagen a Docker Hub, debemos asociarla al nombre de usuario y al repositorio correspondiente.

Ejecutamos:

```bash
docker tag nginx-2048 johndoe06/nginx-2048:1.0
```

También añadimos la etiqueta `latest`:

```bash
docker tag nginx-2048 johndoe06/nginx-2048:latest
```

Las etiquetas permiten identificar distintas versiones de una misma imagen. En este caso, `1.0` identifica una versión concreta y `latest` señala la etiqueta que utilizaremos como referencia de la última versión publicada.

### 3.5. Probar el contenedor localmente

Antes de publicar la imagen, comprobamos que funciona correctamente ejecutándola en nuestro equipo:

```bash
docker run -d --name web-2048 -p 8080:80 nginx-2048:latest
```

Este comando crea y ejecuta un contenedor llamado `web-2048`.

Además, conecta el puerto `8080` de nuestro equipo con el puerto `80` del contenedor, donde está funcionando NGINX.

Podemos acceder al juego desde el navegador mediante:

```text
http://localhost:8080
```

Para consultar los contenedores que están funcionando utilizamos:

```bash
docker ps
```

## 4. Publicar la imagen en Docker Hub

### 4.1. Iniciar sesión

Para poder subir nuestra imagen a Docker Hub, primero iniciamos sesión:

```bash
docker login
```

Introducimos nuestro nombre de usuario de Docker Hub y el Access Token que hemos generado anteriormente.

### 4.2. Subir las imágenes

Una vez autenticados, publicamos las dos etiquetas:

```bash
docker push johndoe06/nginx-2048:1.0
```

```bash
docker push johndoe06/nginx-2048:latest
```

Docker sube las capas de nuestra imagen al repositorio de Docker Hub.

Una vez finalizado el proceso, podemos entrar en Docker Hub y comprobar que la imagen y sus etiquetas aparecen correctamente.

## 5. Automatizar la publicación con GitHub Actions

### 5.1. Configurar los Secrets

Para que GitHub Actions pueda autenticarse en Docker Hub sin tener que escribir nuestras credenciales directamente en el código, configuramos dos secretos en el repositorio de GitHub:

- `DOCKERHUB_USERNAME`: nuestro nombre de usuario de Docker Hub.
- `DOCKERHUB_TOKEN`: el Access Token generado en Docker Hub.

Estos secretos se guardan en la configuración del repositorio, dentro del apartado de secretos y variables de GitHub Actions.

### 5.2. Configurar el workflow

Creamos un workflow de GitHub Actions dentro de la siguiente ruta del proyecto:

```text
.github/workflows/
```

Este workflow automatiza el proceso de construcción y publicación de la imagen Docker.

De esta forma, cuando subimos cambios al repositorio de GitHub, GitHub Actions puede ejecutar automáticamente los pasos necesarios para construir la imagen y publicarla en Docker Hub.

### 5.3. Comprobar la ejecución

Después de subir los cambios al repositorio, accedemos a la pestaña **Actions** de GitHub.

Desde ahí podemos comprobar si el workflow se ha ejecutado correctamente y si la imagen se ha publicado en Docker Hub.

## 6. Desplegar la aplicación en AWS EC2

Una vez publicada la imagen en Docker Hub, podemos utilizarla desde nuestra instancia EC2.

La idea es que el servidor no tenga que construir la imagen desde cero: simplemente descargará la imagen que ya hemos publicado.

### 6.1. Preparar el proyecto en EC2

Nos conectamos a la instancia EC2 mediante SSH y descargamos el repositorio de GitHub para disponer de los archivos de configuración necesarios para el despliegue.

Si el repositorio ya está descargado, podemos actualizarlo con:

```bash
git pull
```

Es importante distinguir entre este comando y `docker pull`:

- `git pull` descarga los últimos cambios del repositorio de GitHub.
- `docker pull` descarga una imagen desde Docker Hub.

### 6.2. Configurar Docker Compose

Utilizamos un archivo `docker-compose.yml` para definir cómo debe ejecutarse nuestra aplicación.

En él indicamos la imagen publicada en Docker Hub, los puertos que queremos utilizar y la política de reinicio del contenedor.

De esta manera, Docker Compose se encarga de iniciar el servicio utilizando la imagen publicada, sin necesidad de construirla de nuevo en el servidor.

### 6.3. Iniciar el despliegue

Desde la carpeta donde se encuentra el archivo de Docker Compose ejecutamos:

```bash
docker compose up -d
```

Este comando inicia los servicios definidos en el archivo Compose en segundo plano.

Si la imagen todavía no está disponible en el servidor, Docker puede descargarla automáticamente desde Docker Hub.

### 6.4. Acceder a la aplicación

Por último, accedemos al juego desde el navegador utilizando el dominio asociado a la dirección IP elástica de nuestra instancia EC2.

Comprobamos que la aplicación 2048 se muestra correctamente y que podemos jugar desde Internet.

## 7. Resumen del funcionamiento

El proceso completo de la práctica puede resumirse de la siguiente manera:

1. Desarrollamos y preparamos el proyecto en nuestro equipo local.
2. Creamos el Dockerfile y construimos la imagen Docker.
3. Probamos localmente que el contenedor funciona correctamente.
4. Etiquetamos la imagen y la publicamos en Docker Hub.
5. Configuramos GitHub Actions para automatizar la construcción y publicación de la imagen.
6. Preparamos la instancia EC2 y descargamos los archivos de configuración.
7. Utilizamos Docker Compose para desplegar la imagen en el servidor.
8. Accedemos a la aplicación desde el dominio asociado a la IP elástica.

De esta forma, conseguimos separar el desarrollo de la aplicación de su despliegue. Además, gracias a Docker Hub y GitHub Actions, podemos automatizar la publicación de nuevas versiones y facilitar su despliegue en el servidor.

## Capturas y material multimedia

### Instancia creada e IP
![Instancia creada e IP](multimedia/instancia-creadaIP.png)

### Secrets de Github
![Secrets de GitHub](multimedia/secretsGIthub.png)

### Token de DockerHub
![Token de Docker Hub](multimedia/token%20dockerhub.png)

### Creando la imagen
![Creando la imagen](multimedia/creando%20la%20imagen.png)

### Listado de imagenes
![Imágenes creadas](multimedia/imagenesCreadas.png)

### Etiqueta latest
![Etiqueta latest](multimedia/latest.png)

### Push de la imagen Docker
![Push de la imagen Docker](multimedia/push%20de%20la%20imagen%20docker.png)

### Imagen subida a DockerHub
![Imagen subida](multimedia/imagen%20subida.png)

### GithubActions
![Imagen subida](multimedia/githubActions.png)

### Juego en funcionamiento desde el dominio asociado a la IP elástica
![Juego en funcionamiento](multimedia/juego-funcionamiento-dominio.png)