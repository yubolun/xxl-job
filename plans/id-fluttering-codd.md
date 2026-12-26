# 任务执行时默认携带子系统ID (subId)

## Context

当前任务配置时可以选择子系统ID（`sub_id`），但触发执行时这个信息不会传递给执行器端。需求是：任务执行时，自动将该任务配置的 `subId` 作为独立字段传递给执行器，执行器端通过 `XxlJobHelper.getSubId()` 获取。

## 实现方案

沿着参数传递链路，在每一层新增 `subId` 字段：

### 1. TriggerParam 新增 subId 字段
**文件**: `xxl-job-core/src/main/java/com/xxl/job/core/biz/model/TriggerParam.java`
- 新增 `private String subId;` 字段
- 新增 getter/setter
- 更新 `toString()` 方法

### 2. XxlJobContext 新增 subId 字段
**文件**: `xxl-job-core/src/main/java/com/xxl/job/core/context/XxlJobContext.java`
- 新增 `private final String subId;` 字段
- 修改构造函数，增加 `subId` 参数
- 新增 `getSubId()` getter

### 3. XxlJobHelper 新增 getSubId() 方法
**文件**: `xxl-job-core/src/main/java/com/xxl/job/core/context/XxlJobHelper.java`
- 新增 `public static String getSubId()` 静态方法，与 `getJobParam()` 风格一致

### 4. JobThread 传递 subId 到 XxlJobContext
**文件**: `xxl-job-core/src/main/java/com/xxl/job/core/thread/JobThread.java`（约第122行）
- 构造 `XxlJobContext` 时传入 `triggerParam.getSubId()`

### 5. XxlJobTrigger 设置 subId
**文件**: `xxl-job-admin/src/main/java/com/xxl/job/admin/core/trigger/XxlJobTrigger.java`（约第131-143行）
- 在构建 `TriggerParam` 时，加入 `triggerParam.setSubId(jobInfo.getSubId())`

## 修改文件清单

| 模块 | 文件 | 改动 |
|------|------|------|
| xxl-job-core | `TriggerParam.java` | 新增 subId 字段 + getter/setter + toString |
| xxl-job-core | `XxlJobContext.java` | 新增 subId 字段，修改构造函数 |
| xxl-job-core | `XxlJobHelper.java` | 新增 getSubId() 方法 |
| xxl-job-core | `JobThread.java` | 构造 XxlJobContext 时传 subId |
| xxl-job-admin | `XxlJobTrigger.java` | 构建 TriggerParam 时设置 subId |

## 验证方式

1. `mvn clean package` 编译通过
2. 执行器端业务代码可通过 `XxlJobHelper.getSubId()` 获取到任务配置的子系统ID
