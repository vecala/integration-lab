# Documento de Arquitectura — Integration Lab v1

## Visión general

Este laboratorio v.1 define un entorno local, basado en Docker Compose, para validar un patrón de plataforma de integración centrado en gobierno de APIs, automatización ligera e implementación desacoplada de backends. La primera versión del laboratorio queda compuesta por WSO2 API Manager, MySQL, Adminer, n8n y Prism Mock Server, organizados por stacks independientes y conectados mediante una red Docker compartida. [cite:467][cite:470][cite:466][cite:586]

El objetivo de esta primera versión es disponer de una base funcional para demostrar el ciclo de vida API end-to-end: definición de contrato OpenAPI, simulación de backend, publicación y securización en API Manager, y automatización/integración rápida con n8n, sin necesidad de tener todavía microservicios Spring Boot reales desarrollados. [cite:470][web:543][web:490][web:485]

## Objetivos del laboratorio

Los objetivos funcionales de esta versión son los siguientes:

- Probar WSO2 API Manager como capa de gobierno, seguridad y exposición de APIs. [cite:467][cite:470]
- Disponer de un backend simulado para diseñar y probar APIs antes de construir implementación real. [web:485][web:543]
- Incorporar una herramienta low-code para integraciones y automatizaciones rápidas con sistemas externos. [web:490][cite:586]
- Mantener una estructura simple, reproducible y fácil de volver a desplegar desde cero. [file:514][file:513]
- Evitar, en esta primera iteración, añadir complejidad de CI/CD con Jenkins hasta que existan microservicios reales o pipelines que justifiquen esa capa. [web:590][web:595]

## Alcance de la versión v1

Esta versión del laboratorio incluye las siguientes piezas:

| Componente | Rol en el laboratorio | Observaciones |
|---|---|---|
| WSO2 API Manager 4.7 | Gobierno, publicación, seguridad y exposición de APIs [cite:467][cite:470] | Se adopta una versión pública y reciente del producto, evitando imágenes privadas de producción [cite:467] |
| MySQL | Persistencia para el producto y soporte del laboratorio [file:514] | Se levanta antes que WSO2 y se espera a healthcheck [file:513][file:514] |
| Adminer | Administración rápida de base de datos [file:514] | Útil para validación manual de esquemas y tablas [file:514] |
| n8n | Automatización e integración rápida low-code [web:490] | Se incorpora como stack opcional del laboratorio [web:490] |
| Prism Mock Server | Backend simulado basado en OpenAPI [web:485][web:543] | Permite probar APIs sin backend real |

Quedan explícitamente fuera de v1 los siguientes elementos:

- Jenkins o una capa completa de CI/CD, pospuesta hasta una fase donde existan builds, pipelines y despliegues reales que aporten valor claro. [web:590][web:595]
- Microservicios Spring Boot productivos, que se dejan para una evolución posterior del laboratorio. [cite:470][cite:588]
- Observabilidad avanzada, secretos enterprise y topologías HA/cluster, que no son necesarias para esta primera versión funcional.

## Principios de diseño

La arquitectura del laboratorio sigue varios principios sencillos pero importantes:

1. Separación por stacks: cada componente vive en su propia carpeta `infra/<stack>` con su `docker-compose.yml` y su `.env`, facilitando evolución y mantenimiento. [file:513][file:514][file:516]
2. Red compartida de Docker: todos los componentes se conectan a `integration-lab-net`, lo que permite comunicación interna por DNS de contenedor y desacopla la topología de los puertos expuestos al host. [file:513][file:514]
3. Evolución incremental: primero se valida contrato, publicación y mock; después se sustituye el backend simulado por implementación real. [cite:470][web:543]
4. Modularidad tecnológica: WSO2 cubre gobierno, Prism cubre simulación de APIs y n8n cubre automatización ligera, evitando sobrecargar un único producto con todos los roles. [cite:470][web:490][web:485]

## Arquitectura lógica

La arquitectura lógica del laboratorio puede entenderse como una composición de cuatro capas:

- **Persistencia y soporte**: MySQL y Adminer. [file:514]
- **Gobierno API**: WSO2 API Manager 4.7. [cite:467][cite:470]
- **Backends simulados**: Prism leyendo especificaciones OpenAPI desde ficheros YAML. [web:543][web:485]
- **Automatización e integración**: n8n para flujos low-code y orquestaciones rápidas. [web:490]

Flujo típico de uso del laboratorio:

1. Se define un contrato OpenAPI en un fichero YAML.
2. Prism levanta un mock HTTP de esa especificación. [web:543][web:485]
3. WSO2 API Manager publica una API apuntando al mock como backend. [cite:470]
4. Los consumidores prueban autenticación, políticas, suscripción y exposición a través de APIM. [cite:470]
5. n8n puede consumir o integrar esas APIs como parte de automatizaciones o flujos de prueba. [web:490]
6. Más adelante, el mock puede sustituirse por un microservicio Spring Boot sin cambiar el contrato público de la API. [cite:470][cite:588]

## Estructura de carpetas

La estructura objetivo del laboratorio v1 es la siguiente:

```text
Integration-lab/
  infra/
    mysql/
      docker-compose.yml
      .env
    wso2-apim/
      docker-compose.yml
      .env
      dbscripts/
      conf/
    n8n/
      docker-compose.yml
      .env
      data/
    mock-server/
      docker-compose.yml
      .env
      specs/
  scripts/
    init-lab.sh
    up-all.sh
    down-all.sh
    status.sh
```

Esta organización mantiene el laboratorio dividido por responsabilidades y alinea el patrón operativo de todos los componentes. [file:513][file:514][file:516]

## Scripts operativos

La operación base del laboratorio se apoya en cuatro scripts bash.

### init-lab.sh

`init-lab.sh` crea la red compartida si no existe, valida el stack MySQL, lo levanta, espera a que el contenedor quede healthy, comprueba si los esquemas de WSO2 ya existen, importa SQL si es necesario, y después valida/levanta WSO2, n8n y Prism. [file:514]

Este script es el más adecuado para una primera puesta en marcha o para reconstruir el laboratorio desde cero. También documenta implícitamente el orden correcto de dependencias del entorno. [file:514]

### up-all.sh

`up-all.sh` se usa cuando el laboratorio ya está inicializado y solo hace falta arrancarlo. Verifica la red, levanta MySQL, espera a su healthcheck y, una vez lista la base de datos, levanta WSO2, n8n y Prism. [file:513]

### down-all.sh

`down-all.sh` para el laboratorio en orden inverso al arranque, comenzando por los consumidores y terminando por la infraestructura base: Prism, n8n, WSO2 y finalmente MySQL/Adminer. Ese orden reduce errores por dependencias activas durante el apagado. [file:515]

### status.sh

`status.sh` muestra el estado de cada stack mediante `docker compose ps`, separando la salida por componente para facilitar diagnóstico rápido. [file:516]

## Componentes del laboratorio

### WSO2 API Manager

WSO2 API Manager actúa como la capa principal de gobierno y exposición. En este laboratorio se utiliza una versión pública reciente de la línea 4.x, alineada con la preferencia de usar imágenes open-source disponibles públicamente y evitar imágenes privadas de producción. [cite:467]

En la práctica, WSO2 se utiliza para:

- publicar APIs;
- securizarlas;
- probar el flujo Publisher/DevPortal/Gateway;
- abstraer el backend real, que inicialmente puede ser un mock Prism. [cite:470]

### MySQL y Adminer

MySQL aporta persistencia al entorno y se arranca antes que WSO2, dado que este depende de la base de datos para operar correctamente. Los scripts esperan explícitamente a que MySQL alcance estado `healthy` antes de continuar. [file:513][file:514]

Adminer se incluye como utilidad de soporte para revisar esquemas, tablas y validar importaciones SQL durante la inicialización y mantenimiento del laboratorio. [file:514]

### n8n

n8n se incorpora como herramienta de automatización e integración rápida basada en Docker Compose. Su papel en el laboratorio es permitir construir flujos con otros sistemas o APIs sin necesidad de desarrollar de inmediato microservicios Java o Spring Boot. [web:490][web:475]

Su inclusión encaja especialmente bien en un laboratorio orientado a integración, porque permite demostrar casos de uso end-to-end con bajo esfuerzo inicial. [cite:586][web:490]

### Prism Mock Server

Prism se utiliza como servidor de mocks HTTP generado a partir de especificaciones OpenAPI. Esto permite trabajar contract-first y probar APIs en WSO2 aunque el backend real todavía no exista. [web:485][web:543]

En esta arquitectura, Prism actúa como backend provisional para rutas descritas en un fichero OpenAPI, por ejemplo `GET /customers` o `GET /customers/{customerId}`. Las respuestas pueden definirse mediante schemas o ejemplos explícitos para controlar mejor el JSON devuelto. [web:543][web:578][web:489]

## Diseño de mocks OpenAPI

El fichero YAML usado por Prism no implementa lógica de negocio; define el contrato de la API. En él se describen rutas, métodos, parámetros, esquemas de respuesta y, opcionalmente, ejemplos. [web:543][web:584]

Ejemplo conceptual de rutas útiles para el laboratorio:

- `/` como endpoint raíz o mensaje de servicio activo;
- `/health` para comprobación básica;
- `/customers` para listado de clientes;
- `/customers/{customerId}` para recuperar un cliente concreto;
- `/orders` para simular operaciones de negocio. [web:543][web:489]

Cuando se desea controlar exactamente el JSON devuelto por Prism, conviene usar `example` o `examples` en las respuestas, especialmente en arrays. OpenAPI permite definir el ejemplo del array completo, por ejemplo dos customers en la respuesta de `GET /customers`. [web:578][web:577][web:489]

## Red y comunicaciones

Todos los componentes se conectan a una red Docker compartida llamada `integration-lab-net`, creada por los scripts si no existe. [file:513][file:514]

Esto permite que los componentes del laboratorio se comuniquen por nombre de contenedor. Algunos ejemplos típicos de resolución interna serían:

- WSO2 apuntando a Prism mediante un hostname interno como `prism-mock`;
- n8n consumiendo APIs del laboratorio a través de la misma red;
- herramientas auxiliares accediendo a MySQL dentro de la red compartida.

La red compartida reduce acoplamiento con el host local y permite evolución progresiva de los stacks sin reconfigurar toda la topología. [file:513][file:514]

## Puertos de referencia

Los endpoints principales del laboratorio v1 son los siguientes:

| Servicio | URL/puerto esperado | Uso |
|---|---|---|
| MySQL | `localhost:3306` [file:514] | Persistencia |
| Adminer | `http://localhost:8080` [file:514] | Administración manual de BD |
| WSO2 Publisher / DevPortal | `https://localhost:9443` [file:514] | Gobierno y portal |
| WSO2 Gateway | `https://localhost:8243` [file:514] | Exposición de APIs |
| n8n | `http://localhost:5678` [web:490] | Automatización e integración |
| Prism | `http://localhost:4010` [web:499][web:543] | Mock backend OpenAPI |

En WSO2 4.x, acceder a `https://localhost:9443/` puede devolver 404, porque la raíz no sirve aplicación por defecto; los accesos normales son contextos como `/publisher` y `/devportal`. [web:459][web:462]

## Secuencia recomendada de operación

### Primera construcción del entorno

1. Crear la estructura de carpetas y ficheros de configuración.
2. Verificar `.env` y `docker-compose.yml` de cada stack.
3. Ejecutar `scripts/init-lab.sh`. [file:514]
4. Comprobar estado con `scripts/status.sh`. [file:516]
5. Verificar acceso a WSO2, n8n y Prism.

### Arranque cotidiano

1. Ejecutar `scripts/up-all.sh`. [file:513]
2. Confirmar el estado con `scripts/status.sh`. [file:516]
3. Probar APIs mock y flujos en WSO2/n8n.

### Parada del laboratorio

1. Ejecutar `scripts/down-all.sh`. [file:515]
2. Confirmar que todos los contenedores han parado correctamente.

## Casos de uso soportados por v1

El laboratorio v1 ya permite cubrir varios escenarios útiles:

- Diseño API-first con OpenAPI y backend mock. [web:543][web:485]
- Publicación de APIs en WSO2 antes de tener implementación real. [cite:470]
- Pruebas de suscripción, gateway y seguridad. [cite:470]
- Integraciones rápidas y automatizaciones con n8n. [web:490]
- Validación temprana de contratos con potencial sustitución posterior por microservicios Spring Boot. [cite:470][cite:588]

## Decisiones explícitas de arquitectura

### Decisión 1: cerrar v1 sin Jenkins

Se decide cerrar la primera versión del laboratorio sin Jenkins. Aunque Jenkins puede desplegarse con Docker y encaja bien en escenarios CI/CD, incorporarlo en esta fase añadiría complejidad operativa sin aportar todavía valor proporcional, dado que aún no existen microservicios reales, pipelines de build ni despliegues automatizados que justifiquen su presencia. [web:590][web:595]

La incorporación de Jenkins se difiere a una futura versión del laboratorio, cuando se quiera evolucionar desde un entorno de validación y gobierno API hacia un entorno de plataforma con ciclo DevOps completo. [web:590][web:595]

### Decisión 2: usar Prism en lugar de backend real

Se adopta Prism como mecanismo para desacoplar el diseño y publicación de APIs de la construcción de microservicios. Esto acelera la validación funcional del laboratorio y permite trabajar contract-first. [web:543][web:485]

### Decisión 3: incorporar n8n en v1

Se incorpora n8n en esta primera versión porque añade valor inmediato en automatización e integración rápida, con una curva de adopción baja y despliegue simple en Docker Compose. [web:490][cite:586]

## Evolución futura sugerida

La evolución natural del laboratorio después de esta v1 sería:

1. Sustituir uno o varios mocks de Prism por microservicios Spring Boot reales. [cite:470][cite:588]
2. Añadir observabilidad y métricas si el laboratorio crece en número de componentes.
3. Incorporar Jenkins u otra capa CI/CD cuando existan artefactos y pipelines reales que gestionar. [web:590][web:595]
4. Documentar APIs de negocio más cercanas a casos reales del dominio objetivo, por ejemplo customers, orders, SAP proxy o integraciones específicas. [cite:466][cite:470]

## Requisitos para reconstrucción desde cero

Para reconstruir el laboratorio v1 desde cero se necesita, como mínimo:

- Docker y Docker Compose operativos en la máquina anfitriona.
- Estructura de carpetas del laboratorio.
- Ficheros `.env` y `docker-compose.yml` de cada stack.
- Scripts `init-lab.sh`, `up-all.sh`, `down-all.sh` y `status.sh`. [file:513][file:514][file:515][file:516]
- Especificaciones OpenAPI en `infra/mock-server/specs/` para Prism. [web:543]
- Scripts SQL de WSO2, cuando aplique, en `infra/wso2-apim/dbscripts/`. [file:514]

Con esos elementos, el laboratorio puede levantarse de nuevo y ser entendido por otros usuarios sin depender del contexto de la conversación original.

## Conclusión

El Integration Lab v1 constituye una base funcional, modular y reproducible para validar una arquitectura de integración moderna donde WSO2 cubre el gobierno API, Prism cubre la simulación contract-first y n8n cubre la automatización rápida. [cite:470][web:490][web:485]

La decisión de cerrar esta primera versión sin Jenkins y sin microservicios reales mantiene el alcance controlado y deja preparado un punto de partida sólido para una v2 orientada a implementación real y CI/CD. [web:590][cite:588]
