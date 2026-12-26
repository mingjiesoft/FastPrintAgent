# FastPrintAgent 专业打印服务解决方案

**轻量级企业分布式打印中间件｜HTTP(S) 同步 + MQTT 异步双协议｜基于 FastReport 引擎｜零代码可视化模板设计**

当前版本：**V2.0** ｜ 平台：Windows ｜ 接口文档：[`FastPrintAgent打印服务接口对接说明书.html`](https://mingjiesoft.github.io/FastPrintAgent/FastPrintAgent打印服务接口对接说明书.html)

> 告别端口映射、内网穿透与打印任务丢失：一套 JSON、两种协议通道，覆盖本地内网、云端远程、工控物联网及多网点分布式打印全场景。



---

## 目录

- [一、项目简介](#一项目简介)
- [二、HTTP 与 MQTT 协议对比](#二http-与-mqtt-协议对比)
- [三、核心优势](#三核心优势)
- [四、适用场景](#四适用场景)
- [五、核心功能](#五核心功能)
- [六、快速开始](#六快速开始)
- [七、API 接口文档](#七api-接口文档)
- [八、客户端使用指南](#八客户端使用指南)
- [九、模板设计教程](#九模板设计教程)
- [十、授权与试用](#十授权与试用)
- [十一、常见问题排障](#十一常见问题排障)
- [十二、版本记录与规划](#十二版本记录与规划)
- [十三、联系方式](#十三联系方式)

---

## 一、项目简介

FastPrintAgent 是一款轻量、高性能的企业级分布式打印中间件，基于成熟的 FastReport 报表引擎开发。核心能力是解析 JSON 报文并自动转换为报表数据集，无需手写字段映射，在 FastReport 设计器中拖拽完成报表设计。

内置 HTTP(S) 同步 + MQTT 异步双通信协议，兼顾传统本地对接与物联网云端分布式场景，补齐传统 HTTP 打印依赖内网穿透、动态 IP 适配差、断网丢任务、多设备集群管控困难等短板，一套中间件即可覆盖局域网本地打印、云端远程打印、工控物联网设备打印全业务场景。

程序支持 Windows 系统服务常驻与桌面客户端双模式运行。内置可视化无代码模板设计能力，支持单据在线打印、在线预览、PDF 导出归档，适用于企业信息化、工业自动化、物联网边缘计算等场景的标准化打印服务。

### 整体架构

```text
业务系统（ERP / MES / WMS / HIS / POS / 餐饮 SaaS ...）—— 只输出标准 JSON
        │  HTTP(S) POST /api/print              │  MQTT publish 指令主题
        ▼                                        ▼
  FastPrintAgent（Windows 服务 ASuperService + 桌面客户端 FastPrintAgent.exe）
    ├─ 参数校验 → 模板加载 → JSON 转数据集 → FastReport 渲染
    ├─ TPrintQueueManager：每台打印机独立线程 + 专属 FIFO 队列（单节点最多 50 个队列实例）
    ├─ ExportManager：PDF 导出独立队列（与物理打印互不抢占资源）
    └─ 全链路日志 / 打印机状态检测 / 结果回执（HTTP 响应 或 MQTT responseTopic）
        ▼
   本地打印机 / PDF 文件

  Hub 模板中心：只管模板与配置（正式 / 编辑中 / 历史版本三目录，增量同步 + 版本回滚），
                不转发打印任务，避免全局单点。
```

---

## 二、HTTP 与 MQTT 协议对比（核心差异化优势）

| 对比维度   | HTTP(S) 同步调用                           | MQTT 异步推送                                          |
| ------ | -------------------------------------- | -------------------------------------------------- |
| 网络环境要求 | 需调用方能访问 Agent 的 9798 端口，跨网需端口映射 / 内网穿透 | Agent 主动外连 Broker，无需固定公网 IP、无需端口映射、无需暴露本机端口        |
| 连接与结果  | 短连接，请求完成后同步返回执行结果                      | 长连接常驻、自动断线重连，结果通过 `responseTopic` 异步回执             |
| 断网处理   | 由调用方处理超时与重试                            | Agent 本地缓存断网期间任务，恢复后按序补发；`printTaskId` 24 小时内幂等防重打 |
| 适用场景   | 同网段内网业务系统、单机 / 单工位快速对接                 | 跨网段、跨城市连锁门店、云端下发、工控机、物联网终端                         |
| 运维方式   | 逐台设备配置网络与防火墙                           | 统一 Broker 管理，可批量管控全部打印终端                           |
| 典型用户   | 本地单一系统、局域网快速对接                         | 分布式项目、云端 SaaS、工控物联网、全国多门店集群                        |

---

## 三、核心优势

- **双协议兼容，无缝切换**：同一套打印模板、同一套业务 JSON，无需修改业务代码即可在 HTTP(S)、MQTT 之间切换。
- **业务解耦**：业务系统只需输出标准 JSON，不感知打印机硬件、报表模板与底层驱动。
- **企业级统一打印中台**：多套异构系统统一接入，统一调度打印机、模板与日志，避免重复开发打印逻辑。
- **全开发语言兼容**：C++、C#、Java、Python、Delphi、PHP、Go 等语言统一 JSON 入参，无需适配底层驱动。
- **多打印机集中管控**：接口按需指定目标打印机，适配多设备、多打印机统一调度。
- **零代码可视化模板设计**：内置 FastReport 可视化设计器，拖拽生成报表，原生支持条码、二维码、电子签章、金额大写自动汇总。
- **双运行模式**：Windows 系统服务 7×24 小时无人值守运行 + 桌面可视化客户端，兼顾生产稳定与日常调试。
- **一站式调试工具箱**：JSON 格式化、Base64 图片互转、全量日志追溯、一键模板设计，降低对接与排障成本。

---

## 四、适用场景

### 4.1 HTTP(S) 适配场景

- 企业内网 ERP、进销存、OA、财务报销、CRM 等单据打印
- 本地单工位、单设备局域网快速对接
- 老旧本地业务系统改造，快速接入标准化打印

### 4.2 MQTT 适配场景（核心优势场景）

- **工业工控**：MES 生产系统、工位工控机、自动化产线报表打印
- **连锁业态**：餐饮门店、商超零售、物流网点分布式打印
- **医疗政务**：HIS / LIS 跨网段报表打印、PDF 电子归档
- **物联网**：边缘设备、智能终端等无固定 IP 设备远程下发打印任务
- **分布式集群**：多厂区、多机房、跨地域设备统一调度
- **云服务对接**：云 ERP、云 MES、云零售、云政务等跨云远程打印

---

## 五、核心功能

### 5.1 标准化双协议接口

统一 JSON 入参，HTTP(S) 同步与 MQTT 异步复用同一套请求数据，支持直接打印、在线预览、PDF 导出归档三种指令，切换通信方式无需改动业务数据。

### 5.2 灵活部署

支持 Windows 系统服务（开机自启、无人值守）与桌面可视化客户端双模式，支持分布式多机器批量部署。

### 5.3 企业级报表能力

基于 FastReport 报表内核，支持复杂嵌套表格、明细自动汇总、金额大写转换、Base64 电子签章嵌入、自定义页面排版。

### 5.4 打印状态监测

支持判断打印机是否在线、离线、缺纸、卡纸等状态，异常时返回明确错误信息。

### 5.5 全能调试工具箱

- **JSON 工具**：格式化、压缩、折叠，快速校验请求数据
- **多媒体工具**：图片与 Base64 字符串双向互转
- **模板工具**：一键唤起报表设计器，自动绑定测试数据
- **日志工具**：全量留存 HTTP(S)、MQTT 请求日志，双击日志可一键回填请求参数

### 5.6 多打印机独立线程队列

内置 `TPrintQueueManager` 调度引擎，每台物理打印机分配**独立工作线程 + 专属任务队列**：

- 同一打印机任务严格 FIFO 排队，顺序可控；
- 单台打印机卡纸、缺纸、慢打只影响自身队列，不阻塞其他打印机；
- 队列按需懒加载：首次收到某台打印机任务时才创建对应线程与队列，**单节点最多支持 50 个打印机队列实例**；
- PDF 导出由独立的 `ExportManager` 队列处理，导出任务不占用打印线程，打印与导出并发互不影响。

### 5.7 模板集中分发

模板由 Hub 中心统一管理与版本控制，分 `PrintTemplate`（正式）/ `PrintTemplateModifying`（编辑中）/ `PrintTemplateHistory`（历史版本）三目录隔离；更新后通过 `TemplateUpdate` 广播通知，客户端防抖后增量拉取变更模板并原子替换落盘，支持带鉴权的客户端上传与版本回滚，发布不中断在线打印。

> Hub 只负责模板与配置管理，不转发打印任务；打印任务走 HTTP(S) 或 MQTT 直连对应 Agent。

---

## 六、快速开始

### 6.1 运行环境

- Windows 64 位系统（工控机、门店收银机、Windows Server 均可）
- 安装 / 卸载需以管理员身份执行
- 目标打印机驱动已安装，且系统自检可正常打印

### 6.2 安装部署

1. 下载安装包，解压至纯英文路径（避免中文路径导致异常）
2. 右键以管理员身份运行「安装服务.bat」，自动完成 Windows 服务（`ASuperService`）安装
3. 服务安装后自动启动，默认端口 **9798**，同时支持 **HTTP 与 HTTPS** 访问（HTTPS 使用 `cert\server.pem` 自签名证书，TLS 1.2）
4. 进入「计算机管理 → 服务」，确认 `ASuperService` 状态为「正在运行」，即部署成功
5. 左键点击系统托盘图标打开客户端主界面（`FastPrintAgent.exe`），在「参数设置」中配置 HTTP 端口、默认打印机、MQTT 连接地址与账号密码等

- **卸载**：右键以管理员身份运行「卸载服务.bat」。
- **升级**：先备份 `PrintTemplate` 目录与配置，替换程序文件后重新运行「安装服务.bat」；建议在业务低峰期操作。

> HTTPS 自签名证书说明：联调阶段客户端可临时跳过证书校验（仅建议在可信局域网使用）；跨不可信网络请将 `cert\server.pem` 导入为受信任证书并恢复校验。

### 6.3 HTTP(S) 调用规范

- 请求方式：`POST`
- 请求头：`Content-Type: application/json`（UTF-8，缺失返回 415）
- 接口地址：
  - HTTP：`http://<IP>:9798/api/print`
  - HTTPS：`https://<IP>:9798/api/print`

#### 6.3.1 最简调用示例（直接打印 print-report）

```json
{
  "command": "print-report",
  "requester": "ERP-System",
  "printTaskId": "T20261226-0001",
  "reportTemplate": "SalesOrder",
  "printer": "",
  "printCn": 1,
  "printData": {
    "title": "销售订单",
    "orderNo": "SO20240520001",
    "customer": "张三",
    "items": [
      {"product": "笔记本电脑", "quantity": 1, "price": 5999},
      {"product": "鼠标", "quantity": 2, "price": 99}
    ]
  }
}
```

成功响应：

```json
{
  "printTaskId": "T20261226-0001",
  "code": 0,
  "msg": "success",
  "timestamp_ms": 1790000000000,
  "printer": "Generic / Text Only"
}
```

curl 示例（HTTPS 联调跳过证书校验用 `-k`，生产建议改用受信任证书）：

```bash
curl -k -X POST "https://127.0.0.1:9798/api/print" \
  -H "Content-Type: application/json" \
  -d @payload.json
```

#### 6.3.2 其他指令

- **预览 `show-report`**：请求体与 `print-report` 相同，仅把 `command` 改为 `show-report`；Agent 端弹出报表预览窗口，不下发打印。
- **导出 PDF `export-pdf`**：不依赖打印机，`exportFileName` 必填。

```json
{
  "command": "export-pdf",
  "requester": "ERP-System",
  "printTaskId": "T20261226-0002",
  "reportTemplate": "SalesOrder",
  "exportFileName": "D:\\PDF\\SO202612260001.pdf",
  "printCn": 1,
  "printData": {
    "title": "销售订单",
    "orderNo": "SO20240520001",
    "customer": "张三",
    "items": [
      {"product": "笔记本电脑", "quantity": 1, "price": 5999},
      {"product": "鼠标", "quantity": 2, "price": 99}
    ]
  }
}
```

### 6.4 MQTT 调用规范

- **Broker**：由部署方提供（如 EMQX 或云 MQTT），Agent 端在客户端「参数设置」中填写 BrokerHostName / BrokerPort / ClientID / UserName / Password / UseSSL
- **指令主题**：服务端订阅的主题，部署相关（配置项 `MQTT_SubscribeTopic`，文档示例 `fastprint/command`，以现场实际为准）
- **结果主题**：由请求体 `responseTopic` 指定（推荐 `fastprint/result/<你的ClientID>`）
- **QoS**：服务端订阅默认 QoS 1，调用方发布 / 订阅建议同样使用 QoS 1
- **Payload**：UTF-8 JSON 字符串，结构与 HTTP 请求体一致

#### 6.4.1 MQTT 请求示例

```json
{
  "command": "print-report",
  "requester": "ERP-System",
  "printTaskId": "T20261226-0003",
  "responseTopic": "fastprint/result/erp-01",
  "reportTemplate": "SalesOrder",
  "printer": "",
  "printCn": 1,
  "printData": {
    "title": "销售订单",
    "orderNo": "SO20240520001",
    "customer": "张三",
    "items": [
      {"product": "笔记本电脑", "quantity": 1, "price": 5999},
      {"product": "鼠标", "quantity": 2, "price": 99}
    ]
  }
}
```

#### 6.4.2 MQTT 异步回执（发布至 responseTopic）

```json
{
  "printTaskId": "T20261226-0003",
  "timestamp_ms": 1790000000001,
  "code": 0,
  "printer": "Generic / Text Only",
  "msg": "success"
}
```

> 不填写 `responseTopic` 时，结果仅在服务端记录，可调用 `GET /api/print/result?printTaskId=...` 查询。

### 6.5 全功能示例查看

打开客户端主界面 → **帮助** → **JSON 示例**，可查看嵌套明细、金额汇总、金额大写、Base64 电子签章、PDF 导出等可直接复用的完整案例；各语言（C# / C++ / Java / Python / Delphi）对接代码见 [`FastPrintAgent打印服务接口对接说明书.html`](./FastPrintAgent打印服务接口对接说明书.html)。

---

## 七、API 接口文档

### 7.1 接口清单

| 接口功能                   | 请求方式与地址                          |
| ---------------------- | -------------------------------- |
| 提交打印 / 预览 / 导出任务（核心）   | `POST /api/print`                |
| 健康检查                   | `GET /api/health`                |
| 按 printTaskId 查询执行结果   | `GET` 或 `POST /api/print/result` |

> 基础地址：`http://<IP>:9798` 或 `https://<IP>:9798`；完整端点与各语言示例见接口对接说明书。

### 7.2 公共请求参数（HTTP / MQTT 通用）

| 参数名            | 类型     | 必填   | 说明                                                                                                                                                         |
| -------------- | ------ | ---- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| command        | string | 是    | 指令：`print-report`（直接打印）；`show-report`（预览，Agent 端弹窗不打印）；`export-pdf`（导出 PDF）                                                                                |
| requester      | string | 是    | 调用方系统标识（如 `ERP-System`），用于日志溯源与多系统区分                                                                                                                       |
| printTaskId    | string | 是    | 业务端自定义唯一任务编号；用于回执匹配与幂等，**同一 ID 在 24 小时内重复提交会被拒绝**（`printTaskId already exists`）                                                                            |
| reportTemplate | string | 是    | FastReport 模板文件名，存放于 `PrintTemplate` 目录，仅传文件名、不带 `.fr3` 后缀；支持中文名                                                                                           |
| printer        | string | 否    | 目标打印机全称；**可留空**，留空时按优先级取：程序默认打印机 > 系统默认打印机                          |
| printCn        | int    | 是    | 打印份数，必须为正整数（> 0）                                                                                                                                           |
| exportFileName | string | 条件必填 | 仅 `command=export-pdf` 时必填，PDF 完整保存路径；目标目录需有写入权限；中文字体请使用微软雅黑、宋体、黑体等系统自带字体                                                                                  |
| printData      | object | 是    | 业务打印数据；**不可为空对象 `{}` 或空数组**，至少包含一个字段；顶层不接受嵌套对象，支持数组（数组元素可为对象）及多层数组嵌套；支持中文键名；字段名以 `_base64image` 结尾时自动渲染为图片（示例为不带 `data:image/...;base64,` 前缀的纯 Base64 字符串） |

### 7.3 MQTT 专属参数

| 参数名           | 类型     | 必填 | 说明                                                                                                        |
| ------------- | ------ | -- | --------------------------------------------------------------------------------------------------------- |
| responseTopic | string | 否  | 任务执行完成后，结果回执发布到该 MQTT 主题；**可选**，填写后实现异步闭环，不填则通过 `/api/print/result` 查询。建议 `fastprint/result/<你的ClientID>` |

### 7.4 统一响应

| 字段           | 类型     | 说明                                   |
| ------------ | ------ | ------------------------------------ |
| printTaskId  | string | 回显任务 ID                              |
| code         | int    | `0` 成功；`-1` 失败 / 被拒绝；`1` 超时（仅结果查询接口） |
| msg          | string | 结果描述（成功为 `success`，失败为原因）            |
| timestamp_ms | long   | 服务端处理时间戳（Unix 毫秒）                    |
| printer      | string | 实际生效的打印机名（`export-pdf` 等不涉及打印的指令可为空） |
| found        | bool   | 仅 `/api/print/result` 返回：结果是否已产生     |

**HTTP 状态码约定**：正常业务失败通常仍返回 HTTP 200，以响应体 `code` 判断；参数缺失 / 非法返回 400 + `code:-1`；缺少 `Content-Type: application/json` 返回 415。

成功响应：

```json
{
  "printTaskId": "T20261226-0001",
  "code": 0,
  "msg": "ok",
  "timestamp_ms": 1790000000000,
  "printer": "Generic / Text Only"
}
```

失败响应：

```json
{
  "printTaskId": "T20261226-0002",
  "code": -1,
  "msg": "Missing or invalid fields: reportTemplate",
  "timestamp_ms": 1790000000001
}
```

### 7.5 结果查询

```http
GET https://127.0.0.1:9798/api/print/result?printTaskId=T20261226-0001
```

```json
{
  "printTaskId": "T20261226-0001",
  "found": true,
  "code": 0,
  "msg": "success",
  "timestamp_ms": 1790000000002,
  "printer": "Generic / Text Only"
}
```

未命中时：`found:false`、`code:-1`、`msg:"Print result not found ..."`。

> **安全建议**：服务面向局域网 / 内网场景设计，请勿直接暴露公网，建议用防火墙仅放行调用方 IP 访问 9798 端口；跨不可信网络请使用 HTTPS 并导入受信任证书；MQTT 建议启用 TLS 与独立账号密码。

---


## 八、客户端使用指南

### 8.1 系统托盘

程序常驻右下角托盘；左键点击托盘图标打开客户端主界面。

### 8.2 主界面核心功能

- **打印调试**：内置 JSON 编辑器、Base64 双向转换，支持一键打印、预览、PDF 导出
- **模板设计**：自动绑定 JSON 测试数据，一键打开报表设计器
- **日志查询**：全量记录 HTTP(S)、MQTT 请求日志，双击日志一键回填参数
- **参数设置**：自定义 HTTP 端口、默认打印机、MQTT 服务连接地址与账号密码
- **帮助中心**：注册激活入口、JSON 示例、接口对接教程

---

## 九、模板设计教程

1. 打开客户端主界面，切换到「打印调试」页面
2. 粘贴业务 JSON 请求数据，或从历史日志回填参数
3. 点击「模板设计」，程序自动生成空白模板并绑定对应数据集
4. 拖拽表格、条码、二维码、图片、文本等控件完成布局
5. 将控件绑定 `printData` 中的字段，调整字体、边距、分页规则
6. 保存模板（自动存入 `PrintTemplate` 目录），接口填写模板名即可调用

---

## 十、授权与试用

- **免费试用**：安装后自动激活 30 天全功能免费试用，无功能限制。
- **正式授权**：在客户端帮助页面复制机器码，联系商务获取注册码完成永久激活。

| 版本类型    | 授权方式     | 适用场景                    |
| ------- | -------- | ----------------------- |
| 标准版     | 单台电脑永久授权 | 个人开发者、小微企业、单台工控机独立部署    |
| 企业版（推荐） | 企业不限设备授权 | 多设备办公、工厂车间、连锁门店、分布式集群打印 |

> 本仓库为二进制发行仓库，FastPrintAgent 为商业软件，保留所有权利；源码授权与私有化部署另行洽谈。



---

## 十一、常见问题排障

| 现象                                                   | 原因与处理                                                                       |
| ---------------------------------------------------- | --------------------------------------------------------------------------- |
| `SSL: Self signed certificate`                       | 客户端未信任自签证书：联调阶段可临时跳过校验，生产建议将 `cert\server.pem` 导入受信任证书，或在可信局域网内改用 HTTP      |
| `{"code":-1,"msg":"Missing or invalid fields: ..."}` | 必填字段缺失或非法：检查 `printCn` 为正整数、`printData` 非空、`export-pdf` 已填 `exportFileName` |
| `printTaskId already exists`                         | 同一任务 ID 24 小时内重复提交，请更换唯一 ID                                                 |
| MQTT 发布任务没反应                                         | 确认发布到服务端实际订阅的指令主题（咨询部署方），Broker 地址 / 账号 / QoS 与 Agent 配置一致                  |
| MQTT 收不到结果                                           | 确认请求体已填 `responseTopic` 且调用方已订阅该主题、QoS ≥ 1；或改用 `/api/print/result` 查询       |
| HTTP 404 / 415                                       | 路径须为 `/api/print`；请求头须带 `Content-Type: application/json`                    |

---

## 十二、版本记录与规划

| 版本           | 主要变更                                                                                                                                                               |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| V1.0         | 首个版本：标准 HTTP 接口、统一 JSON 模型、FastReport 模板设计、服务 / 客户端双模式                                                                                                             |
| V1.2         | 新增 MQTT 异步协议、自定义回执主题、printTaskId 全链路追踪，支持云服务与分布式远程打印                                                                                                               |
| **V2.0（当前）** | HTTP / MQTT 统一请求体与字段标准化（`command` / `reportTemplate` / `requester`）；新增多打印机独立线程队列调度；新增 Hub 模板集中分发（广播 + 增量拉取 + 原子落盘）；新增 MQTT 异步回执闭环（`responseTopic`）；支持结果查询等 HTTP 接口 |

**后续规划**（以实际发布为准）：模板管理 Web 后台、打印机离线与任务失败告警、复杂表达式扩展、高并发场景压测与内存队列调优。

---

## 十三、联系方式

正式授权采购、技术对接、功能定制、私有化部署咨询：

**倪杰 13506316883（微信同号）**
