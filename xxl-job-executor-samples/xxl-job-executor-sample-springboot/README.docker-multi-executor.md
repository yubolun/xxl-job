# Docker 多执行器自动注册测试

这个编排会启动三个相同 `appname` 的 Spring Boot 执行器。它们位于同一个 Docker 网络，并固定使用三个容器 IP 和端口：`172.30.0.11:19991`、`172.30.0.12:19992`、`172.30.0.13:19993`，因此调度中心会把它们注册为同一个执行器组下的三个地址。

## 启动

先确保调度中心已经启动，并且宿主机可以访问：

```text
http://127.0.0.1:8080/xxl-job-admin
```

在本目录执行：

```bash
./docker-multi-executor.sh
```

脚本会先构建示例 JAR，再构建执行器镜像并启动三个容器。默认使用项目本地 Admin 配置中的 ASCII 令牌 `xxl-job-multi-test-token`，调度中心地址默认是 `http://host.docker.internal:8080/xxl-job-admin`。

调度中心不在宿主机的 `8080` 端口时，可以在启动前覆盖配置：

```bash
XXL_JOB_ADMIN_ADDRESSES=http://host.docker.internal:8888/xxl-job-admin \
XXL_JOB_ADMIN_ACCESSTOKEN=your_token \
./docker-multi-executor.sh
```

启动后查看容器和注册日志：

```bash
docker compose -f docker-compose.multi-executor.yml ps
docker compose -f docker-compose.multi-executor.yml logs -f executor-1 executor-2 executor-3
```

## 创建并手动执行测试任务

先在调度中心使用数据库客户端执行本目录的 [docker-multi-executor-test-job.sql](docker-multi-executor-test-job.sql)。脚本会创建自动注册执行器组 `xxl-job-executor-multi` 和停止状态的任务，任务处理器是 `dockerMultiExecutorTestHandler`，重复执行不会重复创建。

然后在 Admin 页面确认：

1. “执行器”页面能看到 `xxl-job-executor-multi`，地址应包含：

```text
http://172.30.0.11:19991/
http://172.30.0.12:19992/
http://172.30.0.13:19993/
```

2. “任务管理”页面打开 `Docker 多执行器手动测试`，确认 JobHandler 是 `dockerMultiExecutorTestHandler`。
3. 点击“执行一次”，在执行日志中查看 `executorIp`、`executorPort` 和容器 hostname。
4. 任务默认使用 `ROUND` 路由策略，连续点击“执行一次”可以观察三个执行器轮流执行。

## 宿主机调度中心的兼容设置

如果调度中心运行在 Docker Desktop 宿主机进程中，宿主机进程可能无法直接访问容器网段。此时可以让执行器注册宿主机映射地址，同时仍保留三个不同的容器 IP：

```bash
XXL_JOB_EXECUTOR_ADDRESS_1=http://host.docker.internal:19991/ \
XXL_JOB_EXECUTOR_ADDRESS_2=http://host.docker.internal:19992/ \
XXL_JOB_EXECUTOR_ADDRESS_3=http://host.docker.internal:19993/ \
./docker-multi-executor.sh
```

对应的三个宿主机端口是 `19991`、`19992`、`19993`。如果调度中心也运行在同一个 Docker 网络中，保持默认配置即可使用三个固定容器 IP 和端口。

停止并清理测试容器：

```bash
docker compose -f docker-compose.multi-executor.yml down
```
