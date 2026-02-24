# pymongo-api

## Как запустить

Запускаем mongodb и приложение

```shell
docker compose up -d
```

Инициализируем set конфигурационных серверов:

```shell
docker exec -it configSrv1 mongosh --port 27017
```

Выполняем:
```javascript
rs.initiate({
  _id: "configReplSet",
  configsvr: true,
  members: [
    { _id: 0, host: "configSrv1:27017" },
    { _id: 1, host: "configSrv2:27017" },
    { _id: 2, host: "configSrv3:27017" }
  ]
});
```

Выход

Инициализируем replica set для каждого шарда:

Для shard1:

```shell
docker exec -it shard11 mongosh --port 27018
```

Выполняем:

```javascript
rs.initiate({
  _id: "shard1",
  members: [
    { _id: 0, host: "shard11:27018" },
    { _id: 1, host: "shard12:27028" },
    { _id: 2, host: "shard13:27038" }
  ]
});
```
Выход (exit)

Для shard2:

```shell
docker exec -it shard21 mongosh --port 27019
```

Выполняем:

```javascript
rs.initiate({
  _id: "shard2",
  members: [
    { _id: 0, host: "shard21:27019" },
    { _id: 1, host: "shard22:27029" },
    { _id: 2, host: "shard23:27039" }
  ]
});
```

Выход

Добавляем шарды в кластер через роутер:

```shell
docker exec -it mongos_router1 mongosh --port 27020
```

Выполняем:

```javascript
sh.addShard("shard1/shard11:27018,shard12:27028,shard13:27038");
sh.addShard("shard2/shard21:27019,shard22:27029,shard23:27039");
sh.enableSharding("somedb");
sh.shardCollection("somedb.helloDoc", { "name" : "hashed" })
```
Выход

Заполняем базу данных тестовыми данными (1000 документов):

```shell
chmod +x scripts/mongo-init.sh
./scripts/mongo-init.sh
```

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