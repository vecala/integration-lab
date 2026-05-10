# integration-lab

Laboratorio local de integración con stacks separados para MySQL y WSO2 API Manager sobre una red Docker compartida.

## Estructura

```text
integration-lab/
├── README.md
├── .env
├── infra/
│   ├── mysql/
│   │   ├── docker-compose.yml
│   │   ├── .env
│   │   └── init/
│   │       ├── 00-create-databases.sql
│   │       └── 01-create-users.sql
│   ├── shared/
│   │   └── create-network.sh
│   └── wso2-apim/
│       ├── docker-compose.yml
│       ├── .env
│       ├── conf/
│       │   └── deployment.toml
│       └── dbscripts/
│           └── README.md
```

## 1. Crear la red compartida

```bash
cd infra/shared
chmod +x create-network.sh
./create-network.sh
```

## 2. Levantar MySQL y Adminer

```bash
cd ../mysql
docker compose --env-file .env up -d
```

Servicios disponibles:
- MySQL: `localhost:3306`
- Adminer: `http://localhost:8080`

## 3. Cargar scripts SQL de WSO2

Primero arranca MySQL. Después descarga WSO2 API Manager 4.3.0 desde:
- https://github.com/wso2/product-apim/releases/tag/v4.3.0

Extrae los scripts y copia:
- `dbscripts/apimgt/mysql.sql` sobre `apim_db`
- `dbscripts/shared/mysql.sql` sobre `apim_shared_db`
- `dbscripts/identity/mysql.sql` sobre `regdb`

Puedes importarlos desde Adminer o con CLI:

```bash
docker exec -i ilab-mysql mysql -uroot -p${MYSQL_ROOT_PASSWORD} apim_db < apimgt-mysql.sql
docker exec -i ilab-mysql mysql -uroot -p${MYSQL_ROOT_PASSWORD} apim_shared_db < shared-mysql.sql
docker exec -i ilab-mysql mysql -uroot -p${MYSQL_ROOT_PASSWORD} regdb < identity-mysql.sql
```

## 4. Levantar WSO2 API Manager

```bash
cd ../wso2-apim
docker compose --env-file .env up -d
```

Servicios disponibles:
- Publisher/DevPortal/Admin: `https://localhost:9443`
- Gateway HTTPS: `https://localhost:8243`
- Gateway HTTP: `http://localhost:8280`

## 5. Uso desde Spring Boot

Tus microservicios Spring Boot, si se conectan desde la misma red Docker compartida, podrán usar:
- Host: `mysql-corp`
- Puerto: `3306`

Si ejecutas Spring Boot fuera de Docker, usa:
- Host: `localhost`
- Puerto: `3306`

## Notas

- `deployment.toml` solo configura la conexión de WSO2 a MySQL; no crea tablas.
- Los scripts SQL de WSO2 deben cargarse antes de arrancar APIM.
- MySQL queda desacoplado de WSO2 para poder reutilizarlo con otros servicios.

