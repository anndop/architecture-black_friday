# pymongo-api

## Как запустить

Перейдите в директорию sharding-repl-cache

```shell
cd ./sharding-repl-cache
```
Выполните скрипт для запуска проекта и инициализации наполнения MongoDB:

```shell
chmod +x scripts/cluster-init.sh
./scripts/cluster-init.sh
```
(В каталоге sharding-repl-cache в файле README также приведено описание команд запуска инициализации.)

## Как проверить

### Если вы запускаете проект на локальной машине

Откройте в браузере http://localhost:8080

### Если вы запускаете проект на предоставленной виртуальной машине

Узнать белый ip виртуальной машины

```shell
curl --silent http://ifconfig.me
```

Откройте в браузере http://<ip виртуальной машины>:8080

### Проверка на шардах:

```shell
docker exec -it shard11 mongosh --port 27018
```

Выполняем:

```javascript
use somedb;
db.helloDoc.countDocuments();
```

### Проверка кеширования:

Кеширование доступно для эндпоинта /helloDoc/users. 
Второй и последующие вызовы эндпоинта /helloDoc/users выполняются <100мс.

## Доступные эндпоинты

Список доступных эндпоинтов, swagger http://<ip виртуальной машины>:8080/docs
