Convención a utilizar:

scripts/init-lab.sh → inicialización una sola vez.

scripts/up-all.sh → arrancar todo.

scripts/down-all.sh → parar todo.

scripts/status.sh → ver estado.

scripts/logs.sh → revisar logs.

Cómo usarlos
Desde la raíz del proyecto:

bash
cd ~/integration-lab
chmod +x scripts/*.sh
Primera vez:

bash
./scripts/init-lab.sh
Uso diario:

bash
./scripts/up-all.sh
./scripts/status.sh
./scripts/down-all.sh

Importante los scripts calculan su ruta base asi:

bash
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

Descripción de los distintos Scripts:

1) init-lab.sh
Este script:

crea la red compartida;

valida los docker-compose.yml;

levanta MySQL + Adminer;

espera a MySQL;

importa los SQL de WSO2 una sola vez si existen;

y finalmente arranca WSO2.

2) up-all.sh
Este script es para el día a día: arranca lo que ya existe, sin reinicializar SQL.

3) down-all.sh
Este para todo de forma ordenada: primero WSO2 y luego MySQL.

4) status.sh
Este te muestra el estado de ambos stacks, útil para validar rápido antes de entrar en logs o Adminer.