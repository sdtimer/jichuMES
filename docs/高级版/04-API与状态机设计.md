# 海外挤出MES系统API与状态机设计（高级版 Professional Edition）

> **版本**：Professional Edition v1.0
> **说明**：本文档为高级版完整API与状态机设计，包含基础版全部接口加上 🔸 标注的高级版扩展功能。
> **多语言**：所有API均支持 `Accept-Language` Header 实现国际化响应消息。

---

## 1. API设计规范

### 1.1 RESTful API设计原则

#### 1.1.1 URL设计规范
- **基础路径**：`/api/v1/`
- **资源命名**：使用名词复数形式（英文小写，连字符分隔）
- **层级关系**：不超过3层
- **参数传递**：查询参数用于过滤/分页，路径参数用于资源定位

示例：
```
GET    /api/v1/orders                    # 获取订单列表
GET    /api/v1/orders/{id}               # 获取订单详情
POST   /api/v1/orders                    # 创建订单
PUT    /api/v1/orders/{id}               # 更新订单
DELETE /api/v1/orders/{id}               # 删除订单
POST   /api/v1/orders/{id}/release       # 下发订单（状态操作）
GET    /api/v1/orders/{id}/workorders    # 获取订单的工单列表
🔸 GET /api/v1/molds                     # 获取模具列表
🔸 POST /api/v1/mold-changes             # 创建换模记录
🔸 POST /api/v1/waste-records            # 记录废料
🔸 GET /api/v1/reports/oee               # OEE报表
```

#### 1.1.2 HTTP方法规范
| 方法 | 用途 | 幂等性 | 示例 |
|------|------|:------:|------|
| GET | 查询资源 | ✅ | 获取订单列表 |
| POST | 创建资源或执行操作 | ❌ | 创建订单、开始生产 |
| PUT | 更新资源(全量) | ✅ | 更新订单信息 |
| PATCH | 更新资源(部分) | ✅ | 🔸更新模具状态 |
| DELETE | 删除资源 | ✅ | 删除草稿订单 |

#### 1.1.3 状态码规范
| 状态码 | 含义 | 使用场景 |
|--------|------|----------|
| 200 OK | 请求成功 | GET/PUT/PATCH成功 |
| 201 Created | 创建成功 | POST创建资源成功 |
| 204 No Content | 删除成功 | DELETE成功 |
| 400 Bad Request | 请求参数错误 | 参数校验失败 |
| 401 Unauthorized | 未认证 | Token无效或过期 |
| 403 Forbidden | 无权限 | IOT签名验证失败/无操作权限 |
| 404 Not Found | 资源不存在 | ID不存在 |
| 409 Conflict | 状态冲突 | 状态机流转不合法 |
| 429 Too Many Requests | 请求过多 | 触发限流 |
| 500 Internal Server Error | 服务器错误 | 未知异常 |

#### 1.1.4 统一响应格式

**成功响应**：
```json
{
  "code": 200,
  "msg": "success",
  "data": {
    // 业务数据
  }
}
```

**分页响应**：
```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "records": [],
    "total": 100,
    "size": 10,
    "current": 1,
    "pages": 10
  }
}
```

**错误响应（国际化）**：
```json
// Accept-Language: en-US
{
  "code": 400,
  "msg": "Parameter validation failed",
  "data": null
}
// Accept-Language: zh-CN
{
  "code": 400,
  "msg": "参数校验失败",
  "data": null
}
```

### 1.2 认证与鉴权

#### 1.2.1 JWT Token认证
```
Authorization: Bearer {token}
```

**登录获取Token**：
```
POST /api/v1/auth/login
请求体：
{
  "username": "admin",
  "password": "encrypted_password"
}
响应：
{
  "code": 200,
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiJ9...",
    "refreshToken": "eyJhbGciOiJIUzI1NiJ9...",
    "expiresIn": 7200,
    "tokenType": "Bearer"
  }
}
```

#### 1.2.2 Token刷新机制
```
POST /api/v1/auth/refresh
请求体：
{
  "refreshToken": "eyJhbGciOiJIUzI1NiJ9..."
}
响应：
{
  "code": 200,
  "data": {
    "accessToken": "new_access_token...",
    "expiresIn": 7200
  }
}
```

### 1.3 多语言请求头规范

所有API均通过 `Accept-Language` Header 控制返回消息语言：

| Header值 | 语言 | 说明 |
|-----------|------|------|
| zh-CN | 简体中文 | 中文环境 |
| en-US | 英文 | 默认语言 |
| 🔸 es-ES | 西班牙语 | 高级版可扩展 |
| 🔸 pt-BR | 葡萄牙语(巴西) | 高级版可扩展 |
| 🔸 ar-SA | 阿拉伯语 | 高级版可扩展(RTL) |

---

## 2. 核心API接口设计

### 2.1 基础数据API

#### 2.1.1 车间管理API

**获取车间列表**
```
GET /api/v1/workshops?name=&status=&pageNum=1&pageSize=10
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "workshopCode": "WS001",
        "workshopName": "Extrusion Workshop 1",
        "workshopType": "EXTRUSION",
        "area": 1000.00,
        "manager": "John Smith",
        "phone": "+86-13800138000",
        "status": 1
      }
    ],
    "total": 1
  }
}
```

**创建车间**
```
POST /api/v1/workshops
请求体：
{
  "workshopCode": "WS001",
  "workshopName": "Extrusion Workshop 1",
  "workshopType": "EXTRUSION",
  "area": 1000.00,
  "manager": "John Smith",
  "phone": "+86-13800138000",
  "remark": ""
}
响应：
{
  "code": 201,
  "msg": "Created successfully",
  "data": { "id": 1 }
}
```

#### 2.1.2 生产线管理API

**获取生产线列表**
```
GET /api/v1/production-lines?workshopId=1&status=&pageNum=1&pageSize=10
```

**创建生产线（🔸含高级版增强字段）**
```
POST /api/v1/production-lines
请求体：
{
  "lineCode": "LINE001",
  "lineName": "Extrusion Line 1",
  "workshopId": 1,
  "lineType": "PIPE",
  "capacity": 100.00,
  "screwDiameter": 65,
  "maxExtrusionDia": 200,
  "minExtrusionDia": 20,
  "iotDeviceId": "IOT_LINE_001",
  "iotEnable": 1
}
响应：
{
  "code": 201,
  "msg": "Created successfully",
  "data": {
    "id": 1,
    "runStatus": "IDLE"
  }
}
```

**更新生产线IOT配置**
```
PUT /api/v1/production-lines/{id}/iot-config
请求体：
{
  "iotDeviceId": "IOT_LINE_001",
  "iotEnable": 1
}
```

#### 2.1.3 设备管理API

**获取设备列表**
```
GET /api/v1/equipments?lineId=1&equipmentType=&status=&pageNum=1&pageSize=10
```

**创建设备**
```
POST /api/v1/equipments
请求体：
{
  "equipmentCode": "EQ001",
  "equipmentName": "Length Meter 1",
  "lineId": 1,
  "equipmentType": "METER",
  "equipmentModel": "JM-100",
  "manufacturer": "Liansu",
  "iotDeviceId": "IOT_METER_001",
  "iotEnable": 1
}
```

**更新设备状态**
```
PATCH /api/v1/equipments/{id}/status
请求体：
{
  "status": 1  // 0-Disabled, 1-Normal, 2-Maintenance
}
```

#### 2.1.4 班次管理API

**获取班次列表**
```
GET /api/v1/shifts
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "shiftCode": "SHIFT_DAY",
        "shiftName": "Day Shift",
        "startTime": "08:00",
        "endTime": "20:00",
        "duration": 720,
        "crossDay": false,
        "status": 1
      }
    ]
  }
}
```

#### 2.1.5 员工管理API

**获取员工列表**
```
GET /api/v1/employees?workshopId=1&position=&status=&pageNum=1&pageSize=10
```

**创建员工**
```
POST /api/v1/employees
请求体：
{
  "employeeCode": "EMP001",
  "employeeName": "John Smith",
  "position": "OPERATOR",
  "workshopId": 1,
  "phone": "+86-13800138001",
  "userId": 10
}
```

#### 2.1.6 物料管理API（🔸含增强字段）

**创建产品物料（管材增强版）**
```
POST /api/v1/materials
请求体：
{
  "materialCode": "PROD001",
  "materialName": "PE100 DN110 SDR11 Pipe",
  "materialType": "PRODUCT",
  "materialGrade": "PE100",
  "specification": "DN110",
  "unit": "PCS",
  "diameter": 110,
  "wallThickness": 10.0,
  "pressureClass": "SDR11",
  "color": "Black",
  "cutLength": 6000,
  "linearDensity": 3.14,
  "unitWeight": 18.84
}
响应：
{
  "code": 201,
  "msg": "Created successfully",
  "data": { "id": 1 }
}
```

#### 🔸 2.1.7 模具管理API（高级版专有）

**获取模具列表**
```
GET /api/v1/molds?moldCode=&status=&lineId=&pageNum=1&pageSize=10
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "moldCode": "MOLD001",
        "moldName": "DN110 Die Head",
        "moldType": "DIE_HEAD",
        "applicableDiaMin": 100,
        "applicableDiaMax": 120,
        "materialId": 1,
        "materialName": "PE100 DN110 SDR11 Pipe",
        "status": "AVAILABLE",
        "currentLineId": null,
        "currentLineName": null,
        "useCount": 15,
        "totalProductionLength": 75000.00,
        "lastMaintenanceDate": "2026-01-15",
        "createdTime": "2025-06-01 10:00:00"
      }
    ],
    "total": 10
  }
}
```

**创建模具**
```
POST /api/v1/molds
请求体：
{
  "moldCode": "MOLD001",
  "moldName": "DN110 Die Head",
  "moldType": "DIE_HEAD",
  "applicableDiaMin": 100,
  "applicableDiaMax": 120,
  "materialId": 1,
  "remark": "For PE100 DN110 pipes"
}
响应：
{
  "code": 201,
  "msg": "Mold created successfully",
  "data": {
    "id": 1,
    "status": "AVAILABLE"
  }
}
```

**更新模具信息**
```
PUT /api/v1/molds/{id}
请求体：
{
  "moldName": "DN110 Die Head (Updated)",
  "applicableDiaMin": 100,
  "applicableDiaMax": 125,
  "remark": "Extended range"
}
```

**删除模具**
```
DELETE /api/v1/molds/{id}
响应：
{
  "code": 200,
  "msg": "Mold deleted successfully"
}
// 注意：IN_USE状态的模具不可删除
```

**🔸 更新模具状态（状态机驱动）**
```
PATCH /api/v1/molds/{id}/status
请求体：
{
  "status": "REPAIR",
  "reason": "Die head surface wear detected"
}
响应：
{
  "code": 200,
  "msg": "Mold status updated to REPAIR"
}
// 错误场景：
{
  "code": 409,
  "msg": "Cannot transition from IN_USE to SCRAP. Must be AVAILABLE or REPAIR first."
}
```

**获取模具使用统计**
```
GET /api/v1/molds/{id}/statistics
响应：
{
  "code": 200,
  "data": {
    "moldId": 1,
    "moldCode": "MOLD001",
    "useCount": 15,
    "totalProductionLength": 75000.00,
    "totalProductionWeight": 23550.00,
    "averageChangeTime": 35.5,
    "averageSetupTime": 28.2,
    "lastUsedDate": "2026-02-08",
    "recentUsages": [
      {
        "workOrderCode": "WO20260208001",
        "lineCode": "LINE001",
        "startTime": "2026-02-08 08:00:00",
        "endTime": "2026-02-08 18:00:00",
        "productionLength": 5200.00
      }
    ]
  }
}
```

### 2.2 订单管理API

#### 2.2.1 生产订单CRUD

**创建生产订单**
```
POST /api/v1/production-orders
请求体：
{
  "orderName": "Customer A Order",
  "orderType": "NORMAL",
  "customerName": "Customer A",
  "materialId": 1,
  "planQuantity": 1000,
  "planLength": 6000000.00,
  "unit": "PCS",
  "planStartDate": "2026-02-10",
  "planEndDate": "2026-02-15",
  "priority": 5,
  "remark": ""
}
响应：
{
  "code": 201,
  "msg": "Production order created",
  "data": {
    "id": 1,
    "orderCode": "PO20260210001"
  }
}
```

**获取订单列表**
```
GET /api/v1/production-orders?orderCode=&status=&materialId=&startDate=&endDate=&pageNum=1&pageSize=10
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "orderCode": "PO20260210001",
        "orderName": "Customer A Order",
        "materialName": "PE100 DN110 SDR11 Pipe",
        "specification": "DN110",
        "planQuantity": 1000,
        "completedQuantity": 500,
        "completionRate": 50.00,
        "status": "IN_PROGRESS",
        "planStartDate": "2026-02-10",
        "planEndDate": "2026-02-15"
      }
    ],
    "total": 1
  }
}
```

**获取订单详情**
```
GET /api/v1/production-orders/{id}
响应：
{
  "code": 200,
  "data": {
    "id": 1,
    "orderCode": "PO20260210001",
    "orderName": "Customer A Order",
    "orderType": "NORMAL",
    "customerName": "Customer A",
    "materialId": 1,
    "materialCode": "PROD001",
    "materialName": "PE100 DN110 SDR11 Pipe",
    "specification": "DN110",
    "planQuantity": 1000,
    "completedQuantity": 500,
    "completedLength": 3000000.00,
    "completedWeight": 9420.00,
    "planStartDate": "2026-02-10",
    "planEndDate": "2026-02-15",
    "actualStartDate": "2026-02-10",
    "status": "IN_PROGRESS",
    "priority": 5,
    "workOrders": [
      {
        "id": 1,
        "workOrderCode": "WO20260210001",
        "planQuantity": 500,
        "completedQuantity": 500,
        "status": "COMPLETED"
      },
      {
        "id": 2,
        "workOrderCode": "WO20260210002",
        "planQuantity": 500,
        "completedQuantity": 0,
        "status": "DISPATCHED"
      }
    ]
  }
}
```

**下发订单**
```
POST /api/v1/production-orders/{id}/release
响应：
{
  "code": 200,
  "msg": "Order released successfully"
}
```

**关闭订单**
```
POST /api/v1/production-orders/{id}/close
请求体：
{
  "closeReason": "Customer cancelled the order"
}
```

### 2.3 工单管理API

#### 2.3.1 工单CRUD

**创建工单**
```
POST /api/v1/work-orders
请求体：
{
  "productionOrderId": 1,
  "materialId": 1,
  "planQuantity": 500,
  "planLength": 3000000.00,
  "workshopId": 1,
  "planStartTime": "2026-02-10 08:00:00",
  "planEndTime": "2026-02-10 20:00:00",
  "priority": 5,
  "remark": ""
}
响应：
{
  "code": 201,
  "msg": "Work order created",
  "data": {
    "id": 1,
    "workOrderCode": "WO20260210001"
  }
}
```

**获取工单列表**
```
GET /api/v1/work-orders?workOrderCode=&productionOrderId=&status=&lineId=&operatorId=&startTime=&endTime=&pageNum=1&pageSize=10
```

**获取工单详情（🔸含高级版字段）**
```
GET /api/v1/work-orders/{id}
响应：
{
  "code": 200,
  "data": {
    "id": 1,
    "workOrderCode": "WO20260210001",
    "productionOrderCode": "PO20260210001",
    "materialName": "PE100 DN110 SDR11 Pipe",
    "specification": "DN110",
    "planQuantity": 500,
    "completedQuantity": 250,
    "qualifiedQuantity": 240,
    "defectiveQuantity": 10,
    "completionRate": 50.00,
    "qualifiedRate": 96.00,
    "status": "IN_PROGRESS",
    "lineId": 1,
    "lineName": "Extrusion Line 1",
    "operatorId": 1,
    "operatorName": "John Smith",
    "actualStartTime": "2026-02-10 08:05:00",
    "duration": 120,
    "moldId": 1,
    "moldCode": "MOLD001",
    "moldName": "DN110 Die Head",
    "wasteWeight": 15.5,
    "setupEndTime": "2026-02-10 08:35:00"
  }
}
```

#### 2.3.2 工单派工API

**派工**
```
POST /api/v1/work-orders/{id}/dispatch
请求体：
{
  "lineId": 1,
  "shiftId": 1,
  "operatorId": 1,
  "planStartTime": "2026-02-10 08:00:00",
  "planEndTime": "2026-02-10 20:00:00"
}
响应：
{
  "code": 200,
  "msg": "Work order dispatched successfully"
}
```

#### 2.3.3 工单执行API

**开始生产（🔸含换模检测逻辑）**
```
POST /api/v1/work-orders/{id}/start
请求体：
{
  "operatorId": 1,
  "lineId": 1,
  "remark": ""
}
响应（无需换模）：
{
  "code": 200,
  "msg": "Production started",
  "data": {
    "reportId": 1,
    "needMoldChange": false,
    "workOrderStatus": "IN_PROGRESS",
    "lineRunStatus": "RUNNING"
  }
}
响应（🔸需要换模）：
{
  "code": 200,
  "msg": "Mold change required. Entering SETUP mode.",
  "data": {
    "reportId": 1,
    "needMoldChange": true,
    "currentMoldId": 2,
    "currentMoldCode": "MOLD-DN63",
    "requiredMoldId": 1,
    "requiredMoldCode": "MOLD-DN110",
    "workOrderStatus": "SETUP",
    "lineRunStatus": "SETUP"
  }
}
```

**生产报工**
```
POST /api/v1/work-orders/{id}/report
请求体：
{
  "reportQuantity": 100,
  "reportLength": 600000.00,
  "reportWeight": 1884.0,
  "qualifiedQuantity": 98,
  "defectiveQuantity": 2,
  "operatorId": 1,
  "dataSource": "MANUAL",
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "Report submitted",
  "data": {
    "reportId": 2,
    "cumulativeQuantity": 350,
    "completionRate": 70.00
  }
}
```

**暂停生产（🔸含停机类型）**
```
POST /api/v1/work-orders/{id}/pause
请求体：
{
  "pauseReason": "Equipment fault",
  "operatorId": 1,
  "downtimeType": "UNPLANNED",
  "downtimeReason": "EQUIPMENT_FAULT",
  "equipmentId": 3,
  "description": "Haul-off machine stopped unexpectedly"
}
响应：
{
  "code": 200,
  "msg": "Production paused",
  "data": {
    "downtimeId": 1,
    "exceptionId": 5
  }
}
```

**恢复生产**
```
POST /api/v1/work-orders/{id}/resume
请求体：
{
  "operatorId": 1,
  "remark": "Fault repaired"
}
响应：
{
  "code": 200,
  "msg": "Production resumed"
}
```

**完工报工（🔸含停机废料）**
```
POST /api/v1/work-orders/{id}/complete
请求体：
{
  "finalQuantity": 500,
  "finalLength": 3000000.00,
  "finalWeight": 9420.0,
  "qualifiedQuantity": 490,
  "defectiveQuantity": 10,
  "operatorId": 1,
  "shutdownWasteWeight": 8.5,
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "Work order completed"
}
```

**关闭工单**
```
POST /api/v1/work-orders/{id}/close
请求体：
{
  "closeReason": "Work order cancelled"
}
```

### 🔸 2.4 换模/换型管理API（高级版专有）

**创建换模记录**
```
POST /api/v1/mold-changes
请求体：
{
  "lineId": 1,
  "workOrderId": 2,
  "oldMoldId": 2,
  "newMoldId": 1,
  "changeReason": "PRODUCT_CHANGE",
  "operatorId": 1
}
响应：
{
  "code": 201,
  "msg": "Mold change record created",
  "data": {
    "id": 1,
    "changeCode": "MC20260210001",
    "status": "CHANGING"
  }
}
```

**换模完成/进入调试**
```
POST /api/v1/mold-changes/{id}/setup
响应：
{
  "code": 200,
  "msg": "Mold change completed. Entering setup/debug phase.",
  "data": {
    "status": "SETUP",
    "changeDuration": 25,
    "setupStartTime": "2026-02-10 08:30:00"
  }
}
```

**调试完成**
```
POST /api/v1/mold-changes/{id}/complete
请求体：
{
  "wasteWeight": 15.5,
  "wasteLength": 20.0,
  "remark": "Setup completed, parameters stable"
}
响应：
{
  "code": 200,
  "msg": "Setup completed. Production can begin.",
  "data": {
    "status": "COMPLETED",
    "setupDuration": 28,
    "totalDuration": 53,
    "wasteRecordId": 12
  }
}
```

**获取换模记录列表**
```
GET /api/v1/mold-changes?lineId=&moldId=&startTime=&endTime=&pageNum=1&pageSize=10
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "changeCode": "MC20260210001",
        "lineName": "Extrusion Line 1",
        "oldMoldCode": "MOLD-DN63",
        "newMoldCode": "MOLD-DN110",
        "changeReason": "PRODUCT_CHANGE",
        "status": "COMPLETED",
        "changeStartTime": "2026-02-10 08:05:00",
        "changeEndTime": "2026-02-10 08:30:00",
        "setupEndTime": "2026-02-10 08:58:00",
        "changeDuration": 25,
        "setupDuration": 28,
        "totalDuration": 53,
        "wasteWeight": 15.5,
        "operatorName": "John Smith"
      }
    ],
    "total": 1
  }
}
```

### 🔸 2.5 废料管理API（高级版专有）

**记录废料**
```
POST /api/v1/waste-records
请求体：
{
  "workOrderId": 1,
  "lineId": 1,
  "wasteType": "STARTUP",
  "wasteWeight": 15.5,
  "wasteLength": 20.0,
  "wasteReason": "Start-up waste during mold change",
  "moldChangeId": 1,
  "operatorId": 1
}
响应：
{
  "code": 201,
  "msg": "Waste record created"
}
```

**wasteType 废料类型枚举**：
| 类型 | 英文 | 中文 | 说明 |
|------|------|------|------|
| STARTUP | Start-up waste | 开机废料 | 换模/开机调试产生 |
| MOLD_CHANGE | Mold change waste | 换模废料 | 换模过程中产生 |
| PROCESS | Process waste | 过程废料 | 正常生产截头/截尾 |
| SHUTDOWN | Shutdown waste | 停机废料 | 停机/完工时产生 |
| QUALITY | Quality waste | 质量废料 | 质检不合格料 |

**查询废料记录**
```
GET /api/v1/waste-records?workOrderId=&lineId=&wasteType=&startTime=&endTime=&pageNum=1&pageSize=10
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "workOrderCode": "WO20260210001",
        "lineName": "Extrusion Line 1",
        "wasteType": "STARTUP",
        "wasteWeight": 15.5,
        "wasteLength": 20.0,
        "wasteReason": "Start-up waste during mold change",
        "moldChangeCode": "MC20260210001",
        "operatorName": "John Smith",
        "createdTime": "2026-02-10 08:58:00"
      }
    ],
    "total": 1
  }
}
```

### 🔸 2.6 停机管理API（高级版专有）

**创建停机记录**
```
POST /api/v1/downtimes
请求体：
{
  "lineId": 1,
  "workOrderId": 1,
  "downtimeType": "UNPLANNED",
  "downtimeReason": "EQUIPMENT_FAULT",
  "equipmentId": 3,
  "operatorId": 1,
  "description": "Haul-off machine stopped unexpectedly"
}
响应：
{
  "code": 201,
  "msg": "Downtime record created",
  "data": {
    "id": 1,
    "exceptionId": 5
  }
}
```

**downtimeType 停机类型**：
| 类型 | 说明 |
|------|------|
| PLANNED | 计划停机 |
| UNPLANNED | 非计划停机（自动创建异常记录） |

**downtimeReason 停机原因**：
| 原因代码 | 英文 | 中文 |
|----------|------|------|
| MOLD_CHANGE | Mold change | 换模 |
| MAINTENANCE | Maintenance | 保养维护 |
| CLEANING | Cleaning | 清洗 |
| EQUIPMENT_FAULT | Equipment fault | 设备故障 |
| MATERIAL_SHORT | Material shortage | 缺料 |
| QUALITY_ISSUE | Quality issue | 质量问题 |
| OTHER | Other | 其他 |

**结束停机**
```
POST /api/v1/downtimes/{id}/end
响应：
{
  "code": 200,
  "msg": "Downtime ended",
  "data": {
    "duration": 45,
    "startTime": "2026-02-10 10:00:00",
    "endTime": "2026-02-10 10:45:00"
  }
}
```

**查询停机记录**
```
GET /api/v1/downtimes?lineId=&downtimeType=&downtimeReason=&startTime=&endTime=&pageNum=1&pageSize=10
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "lineName": "Extrusion Line 1",
        "workOrderCode": "WO20260210001",
        "downtimeType": "UNPLANNED",
        "downtimeReason": "EQUIPMENT_FAULT",
        "equipmentName": "Haul-off Machine",
        "description": "Haul-off machine stopped unexpectedly",
        "startTime": "2026-02-10 10:00:00",
        "endTime": "2026-02-10 10:45:00",
        "duration": 45,
        "operatorName": "John Smith",
        "exceptionId": 5
      }
    ],
    "total": 1
  }
}
```

### 2.7 数据采集API

#### 2.7.1 IOT数据接收API

**接收IOT推送数据**
```
POST /api/v1/iot/data/push
请求头：
  X-IOT-Sign: {signature}
  X-IOT-Timestamp: {timestamp}
请求体：
{
  "deviceId": "IOT_METER_001",
  "deviceType": "METER",
  "dataType": "LENGTH",
  "value": 100.5,
  "unit": "m",
  "workOrderCode": "WO20260210001",
  "timestamp": "2026-02-10T10:30:00"
}
响应：
{
  "code": 200,
  "msg": "Data received",
  "data": { "dataId": 1 }
}
```

**批量接收IOT数据**
```
POST /api/v1/iot/data/batch-push
请求体：
{
  "dataList": [
    { "deviceId": "IOT_METER_001", "dataType": "LENGTH", "value": 100.5, "timestamp": "2026-02-10T10:30:00" },
    { "deviceId": "IOT_SCALE_001", "dataType": "WEIGHT", "value": 18.84, "timestamp": "2026-02-10T10:30:05" }
  ]
}
```

#### 🔸 2.7.2 IOT工艺参数采集API（高级版专有）

**推送工艺参数数据**
```
POST /api/v1/iot/data/push
请求体：
{
  "deviceId": "IOT_LINE_001",
  "deviceType": "EXTRUDER",
  "dataType": "MELT_TEMP",
  "value": 195.0,
  "unit": "℃",
  "workOrderCode": "WO20260210001",
  "timestamp": "2026-02-10T10:30:00"
}
```

**支持的工艺参数类型**：
| dataType | 参数名 | 单位 | 说明 |
|----------|--------|------|------|
| HAUL_SPEED | 牵引速度 | m/min | Haul-off speed |
| SCREW_SPEED | 螺杆转速 | rpm | Screw rotation speed |
| ZONE_TEMP | 区段温度 | ℃ | Barrel zone temperature |
| MELT_TEMP | 熔体温度 | ℃ | Melt temperature |
| MELT_PRESSURE | 熔体压力 | MPa | Melt pressure |
| COOL_TEMP | 冷却水温 | ℃ | Cooling water temperature |
| VACUUM | 真空度 | kPa | Vacuum level |

**🔸 参数越限自动报警逻辑**：
当接收到工艺参数数据时，系统自动与配置的阈值比较。如果越限，则：
1. IOT数据状态标记为 `ABNORMAL`
2. 自动创建异常记录（类型 `DATA`，级别 `HIGH`）
3. 触发报警通知

#### 2.7.3 数据查询API

**查询计米数据**
```
GET /api/v1/data/length?workOrderId=&equipmentId=&startTime=&endTime=&pageNum=1&pageSize=10
```

**查询称重数据**
```
GET /api/v1/data/weight?workOrderId=&equipmentId=&startTime=&endTime=&pageNum=1&pageSize=10
```

**查询IOT原始数据**
```
GET /api/v1/iot/data?equipmentId=&dataType=&processStatus=&startTime=&endTime=&pageNum=1&pageSize=10
```

### 2.8 质量管理API

#### 2.8.1 质检记录API（🔸含管材标准质检项）

**创建质检记录（高级版增强）**
```
POST /api/v1/quality-checks
请求体：
{
  "workOrderId": 1,
  "checkType": "FIRST",
  "checkQuantity": 1,
  "qualifiedQuantity": 1,
  "defectiveQuantity": 0,
  "checkResult": "QUALIFIED",
  "inspectorId": 2,
  "checkItems": [
    {
      "checkItem": "WALL_THICKNESS",
      "checkItemName": "Wall Thickness",
      "standardValue": 10.0,
      "upperTolerance": 0.5,
      "lowerTolerance": -0.3,
      "checkValue": "10.1",
      "unit": "mm",
      "checkResult": "QUALIFIED"
    },
    {
      "checkItem": "OUTER_DIAMETER",
      "checkItemName": "Outer Diameter",
      "standardValue": 110.0,
      "upperTolerance": 0.5,
      "lowerTolerance": -0.5,
      "checkValue": "110.2",
      "unit": "mm",
      "checkResult": "QUALIFIED"
    },
    {
      "checkItem": "OVALITY",
      "checkItemName": "Ovality",
      "standardValue": 0,
      "upperTolerance": 1.0,
      "lowerTolerance": 0,
      "checkValue": "0.3",
      "unit": "mm",
      "checkResult": "QUALIFIED"
    },
    {
      "checkItem": "APPEARANCE",
      "checkItemName": "Appearance",
      "standardValue": null,
      "checkValue": "Smooth, no scratches",
      "checkResult": "QUALIFIED"
    },
    {
      "checkItem": "LENGTH",
      "checkItemName": "Length",
      "standardValue": 6000,
      "upperTolerance": 50,
      "lowerTolerance": -50,
      "checkValue": "6005",
      "unit": "mm",
      "checkResult": "QUALIFIED"
    }
  ],
  "remark": ""
}
响应：
{
  "code": 201,
  "msg": "Quality check record created",
  "data": {
    "id": 1,
    "checkCode": "QC20260210001",
    "triggerAction": "FIRST_CHECK_PASS_TO_IN_PROGRESS"
  }
}
```

**获取质检记录列表**
```
GET /api/v1/quality-checks?workOrderId=&checkType=&checkResult=&startTime=&endTime=&pageNum=1&pageSize=10
```

**🔸 质检项目公差配置API**
```
GET /api/v1/quality-check-items?materialId=1
响应：
{
  "code": 200,
  "data": [
    {
      "id": 1,
      "materialId": 1,
      "checkItem": "WALL_THICKNESS",
      "checkItemName": "Wall Thickness",
      "standardValue": 10.0,
      "upperTolerance": 0.5,
      "lowerTolerance": -0.3,
      "unit": "mm",
      "required": true
    },
    {
      "id": 2,
      "materialId": 1,
      "checkItem": "OUTER_DIAMETER",
      "checkItemName": "Outer Diameter",
      "standardValue": 110.0,
      "upperTolerance": 0.5,
      "lowerTolerance": -0.5,
      "unit": "mm",
      "required": true
    },
    {
      "id": 3,
      "materialId": 1,
      "checkItem": "OVALITY",
      "checkItemName": "Ovality",
      "standardValue": 0,
      "upperTolerance": 1.0,
      "lowerTolerance": 0,
      "unit": "mm",
      "required": true
    }
  ]
}
```

### 2.9 异常管理API

**创建异常**
```
POST /api/v1/exceptions
请求体：
{
  "exceptionType": "EQUIPMENT",
  "exceptionLevel": "HIGH",
  "exceptionTitle": "Extruder temperature anomaly",
  "exceptionDesc": "Zone 3 temperature exceeds set value",
  "workOrderId": 1,
  "lineId": 1,
  "equipmentId": 1,
  "reporterId": 1,
  "remark": ""
}
响应：
{
  "code": 201,
  "msg": "Exception reported",
  "data": {
    "id": 1,
    "exceptionCode": "EX20260210001"
  }
}
```

**获取异常列表**
```
GET /api/v1/exceptions?exceptionType=&exceptionLevel=&status=&workOrderId=&lineId=&startTime=&endTime=&pageNum=1&pageSize=10
```

**分配异常处理人**
```
POST /api/v1/exceptions/{id}/assign
请求体：
{
  "handlerId": 2,
  "remark": "Please check zone 3 heater"
}
```

**处理异常**
```
POST /api/v1/exceptions/{id}/handle
请求体：
{
  "handleResult": "Replaced thermocouple, temperature back to normal",
  "handlerId": 2
}
```

**关闭异常**
```
POST /api/v1/exceptions/{id}/close
请求体：
{
  "closeReason": "Issue resolved, verified OK"
}
```

### 2.10 数据分析API

#### 2.10.1 生产看板API（🔸增强版）

**获取生产看板数据**
```
GET /api/v1/dashboard/production?lineId=1
响应：
{
  "code": 200,
  "data": {
    "lineInfo": {
      "lineId": 1,
      "lineName": "Extrusion Line 1",
      "status": "RUNNING"
    },
    "currentWorkOrder": {
      "workOrderCode": "WO20260210001",
      "materialName": "PE100 DN110 SDR11 Pipe",
      "planQuantity": 500,
      "completedQuantity": 250,
      "completionRate": 50.00
    },
    "shiftOutput": {
      "shiftName": "Day Shift",
      "outputQuantity": 100,
      "outputLength": 600000.0,
      "outputWeight": 1884.0
    },
    "dailyOutput": {
      "date": "2026-02-10",
      "outputQuantity": 250,
      "outputLength": 1500000.0,
      "outputWeight": 4710.0
    },
    "processParams": {
      "haulSpeed": 2.5,
      "screwSpeed": 35,
      "meltTemp": 195.0,
      "meltPressure": 18.5,
      "zoneTempList": [180, 185, 190, 195, 200],
      "coolTemp": 18.0,
      "vacuum": -0.06
    },
    "currentMold": {
      "moldId": 1,
      "moldCode": "MOLD001",
      "moldName": "DN110 Die Head"
    },
    "todayWaste": {
      "totalWeight": 25.5,
      "wasteRate": 0.54,
      "byType": {
        "STARTUP": 15.5,
        "PROCESS": 7.0,
        "QUALITY": 3.0
      }
    },
    "equipments": [
      { "equipmentCode": "EQ001", "equipmentName": "Length Meter 1", "status": "NORMAL" },
      { "equipmentCode": "EQ002", "equipmentName": "Scale 1", "status": "NORMAL" }
    ],
    "pendingExceptions": 1
  }
}
```

**获取车间总览**
```
GET /api/v1/dashboard/workshop?workshopId=1
响应：
{
  "code": 200,
  "data": {
    "totalLines": 5,
    "runningLines": 3,
    "setupLines": 1,
    "downLines": 1,
    "idleLines": 0,
    "totalWorkOrders": 10,
    "inProgressWorkOrders": 4,
    "completedWorkOrders": 6,
    "todayOutput": {
      "quantity": 2000,
      "length": 12000000.0,
      "weight": 37680.0
    },
    "qualifiedRate": 96.5,
    "todayWasteRate": 0.8,
    "pendingExceptions": 3
  }
}
```

#### 2.10.2 报表API

**日产量报表**
```
GET /api/v1/reports/daily-output?startDate=2026-02-01&endDate=2026-02-10&lineId=&materialId=
响应：
{
  "code": 200,
  "data": [
    {
      "reportDate": "2026-02-10",
      "lineName": "Extrusion Line 1",
      "materialName": "PE100 DN110 SDR11 Pipe",
      "totalQuantity": 500,
      "totalLength": 3000000.0,
      "totalWeight": 9420.0,
      "qualifiedQuantity": 490,
      "defectiveQuantity": 10,
      "qualifiedRate": 98.0
    }
  ]
}
```

**🔸 OEE报表API（高级版专有）**
```
GET /api/v1/reports/oee?startDate=2026-02-10&endDate=2026-02-10&lineId=1
响应：
{
  "code": 200,
  "data": [
    {
      "reportDate": "2026-02-10",
      "lineId": 1,
      "lineName": "Extrusion Line 1",
      "plannedTime": 720,
      "downtimeMinutes": 65,
      "runningMinutes": 655,
      "availability": 90.97,
      "theoreticalOutput": 1637.5,
      "actualOutput": 1500.0,
      "performance": 91.60,
      "totalQuantity": 500,
      "qualifiedQuantity": 490,
      "quality": 98.00,
      "oee": 81.62,
      "downtimeBreakdown": [
        { "reason": "MOLD_CHANGE", "minutes": 25, "count": 1 },
        { "reason": "EQUIPMENT_FAULT", "minutes": 40, "count": 1 }
      ]
    }
  ]
}
```

**🔸 废料统计API（高级版专有）**
```
GET /api/v1/reports/waste-statistics?startDate=2026-02-01&endDate=2026-02-10&lineId=
响应：
{
  "code": 200,
  "data": {
    "totalWasteWeight": 250.5,
    "totalOutputWeight": 47100.0,
    "wasteRate": 0.53,
    "byType": [
      { "wasteType": "STARTUP", "typeName": "Start-up", "weight": 100.0, "count": 10, "percentage": 39.92 },
      { "wasteType": "MOLD_CHANGE", "typeName": "Mold Change", "weight": 50.0, "count": 5, "percentage": 19.96 },
      { "wasteType": "PROCESS", "typeName": "Process", "weight": 60.5, "count": 25, "percentage": 24.15 },
      { "wasteType": "SHUTDOWN", "typeName": "Shutdown", "weight": 25.0, "count": 8, "percentage": 9.98 },
      { "wasteType": "QUALITY", "typeName": "Quality", "weight": 15.0, "count": 5, "percentage": 5.99 }
    ],
    "byLine": [
      { "lineId": 1, "lineName": "Extrusion Line 1", "wasteWeight": 120.5, "wasteRate": 0.51 },
      { "lineId": 2, "lineName": "Extrusion Line 2", "wasteWeight": 130.0, "wasteRate": 0.55 }
    ],
    "trend": [
      { "date": "2026-02-01", "wasteWeight": 22.0, "wasteRate": 0.47 },
      { "date": "2026-02-02", "wasteWeight": 28.5, "wasteRate": 0.60 }
    ]
  }
}
```

**🔸 设备利用率API（高级版专有）**
```
GET /api/v1/reports/equipment-utilization?startDate=2026-02-01&endDate=2026-02-10&lineId=
响应：
{
  "code": 200,
  "data": [
    {
      "lineId": 1,
      "lineName": "Extrusion Line 1",
      "totalMinutes": 14400,
      "runningMinutes": 12000,
      "setupMinutes": 500,
      "downMinutes": 900,
      "idleMinutes": 1000,
      "utilization": 83.33,
      "dailyDetail": [
        { "date": "2026-02-01", "runningMinutes": 650, "utilization": 90.28 },
        { "date": "2026-02-02", "runningMinutes": 600, "utilization": 83.33 }
      ]
    }
  ]
}
```

**🔸 换模统计API（高级版专有）**
```
GET /api/v1/reports/mold-change-statistics?startDate=2026-02-01&endDate=2026-02-10&lineId=
响应：
{
  "code": 200,
  "data": {
    "totalChanges": 15,
    "avgChangeDuration": 28.5,
    "avgSetupDuration": 25.3,
    "avgTotalDuration": 53.8,
    "totalWasteWeight": 232.5,
    "byLine": [
      {
        "lineId": 1,
        "lineName": "Extrusion Line 1",
        "changeCount": 8,
        "avgChangeDuration": 26.0,
        "avgSetupDuration": 22.5,
        "totalWaste": 124.0
      }
    ],
    "byMold": [
      {
        "moldId": 1,
        "moldCode": "MOLD001",
        "moldName": "DN110 Die Head",
        "changeCount": 5,
        "avgSetupDuration": 20.0,
        "avgWaste": 15.0
      }
    ],
    "trend": [
      { "date": "2026-02-01", "count": 2, "avgDuration": 55.0 },
      { "date": "2026-02-02", "count": 1, "avgDuration": 48.0 }
    ]
  }
}
```

**异常统计报表**
```
GET /api/v1/reports/exception-statistics?startDate=&endDate=&exceptionType=
响应：
{
  "code": 200,
  "data": {
    "byType": [
      { "exceptionType": "EQUIPMENT", "count": 10, "avgHandleTime": 120 },
      { "exceptionType": "QUALITY", "count": 5, "avgHandleTime": 60 },
      { "exceptionType": "DATA", "count": 3, "avgHandleTime": 30 }
    ],
    "byLevel": [
      { "exceptionLevel": "HIGH", "count": 8 },
      { "exceptionLevel": "MEDIUM", "count": 7 },
      { "exceptionLevel": "LOW", "count": 3 }
    ],
    "trend": [
      { "date": "2026-02-09", "count": 3 },
      { "date": "2026-02-10", "count": 2 }
    ]
  }
}
```

### 2.11 系统管理API

#### 2.11.1 IOT配置API

**获取IOT配置**
```
GET /api/v1/system/iot-config
```

**更新IOT配置**
```
PUT /api/v1/system/iot-config
请求体：
{
  "apiUrl": "https://iot.example.com/api",
  "apiKey": "xxx",
  "mqttBroker": "mqtt.example.com",
  "mqttPort": 1883,
  "mqttUsername": "mes",
  "mqttPassword": "xxx",
  "enablePush": 1,
  "enablePull": 0
}
```

**测试IOT连接**
```
POST /api/v1/system/iot-config/test
响应：
{
  "code": 200,
  "msg": "Connection successful",
  "data": {
    "success": true,
    "message": "IOT platform connection is normal",
    "latency": 50
  }
}
```

### 2.12 多语言API

**获取语言包**
```
GET /api/v1/system/lang/{lang}
示例：GET /api/v1/system/lang/en-US
响应：
{
  "code": 200,
  "data": {
    "lang": "en-US",
    "messages": {
      "common.success": "Success",
      "common.error": "Error",
      "order.created": "Order created successfully",
      "order.released": "Order released successfully",
      "workOrder.setup": "Entering setup/debug phase",
      "moldChange.completed": "Mold change completed",
      "waste.recorded": "Waste record created",
      "exception.paramOverLimit": "Parameter {param} exceeded limit: {value} (Max: {max})"
    }
  }
}
```

**切换语言**
```
PUT /api/v1/system/lang/switch
请求体：
{
  "lang": "en-US"
}
响应：
{
  "code": 200,
  "msg": "Language switched to English"
}
```

**🔸 获取可用语种列表（高级版支持更多语种）**
```
GET /api/v1/system/lang/available
响应：
{
  "code": 200,
  "data": [
    { "code": "zh-CN", "name": "简体中文", "nativeName": "简体中文", "enabled": true },
    { "code": "en-US", "name": "English", "nativeName": "English", "enabled": true },
    { "code": "es-ES", "name": "Spanish", "nativeName": "Español", "enabled": false },
    { "code": "pt-BR", "name": "Portuguese", "nativeName": "Português", "enabled": false },
    { "code": "ar-SA", "name": "Arabic", "nativeName": "العربية", "enabled": false }
  ]
}
```

---

## 3. 状态机设计

### 3.1 生产订单状态机

#### 3.1.1 状态定义

```java
public enum OrderStatus {
    CREATED("已创建", "Created"),
    RELEASED("已下发", "Released"),
    IN_PROGRESS("生产中", "In Progress"),
    COMPLETED("已完成", "Completed"),
    CLOSED("已关闭", "Closed");

    private final String labelZh;
    private final String labelEn;
}
```

#### 3.1.2 状态流转图

```mermaid
stateDiagram-v2
    [*] --> CREATED: Create Order
    CREATED --> RELEASED: Release
    CREATED --> CLOSED: Close
    RELEASED --> IN_PROGRESS: Work order starts production
    RELEASED --> CLOSED: Close
    IN_PROGRESS --> COMPLETED: All work orders completed
    IN_PROGRESS --> CLOSED: Close
    COMPLETED --> CLOSED: Close
    CLOSED --> [*]
```

#### 3.1.3 状态流转规则

| 当前状态 | 允许的目标状态 | 触发条件 | 业务规则 |
|---------|--------------|---------|---------|
| CREATED | RELEASED, CLOSED | 下发/关闭操作 | 至少有一个工单才能下发 |
| RELEASED | IN_PROGRESS, CLOSED | 工单开始生产/关闭 | 自动触发：首个工单开始生产时 |
| IN_PROGRESS | COMPLETED, CLOSED | 所有工单完成/关闭 | 完成数量≥计划数量时允许完成 |
| COMPLETED | CLOSED | 关闭操作 | 记录关闭原因 |

#### 3.1.4 状态流转代码实现

```java
@Service
public class ProductionOrderStateMachine {

    private static final Map<OrderStatus, List<OrderStatus>> TRANSITIONS = new HashMap<>();

    static {
        TRANSITIONS.put(OrderStatus.CREATED,
            Arrays.asList(OrderStatus.RELEASED, OrderStatus.CLOSED));
        TRANSITIONS.put(OrderStatus.RELEASED,
            Arrays.asList(OrderStatus.IN_PROGRESS, OrderStatus.CLOSED));
        TRANSITIONS.put(OrderStatus.IN_PROGRESS,
            Arrays.asList(OrderStatus.COMPLETED, OrderStatus.CLOSED));
        TRANSITIONS.put(OrderStatus.COMPLETED,
            Arrays.asList(OrderStatus.CLOSED));
    }

    public boolean canTransition(OrderStatus from, OrderStatus to) {
        List<OrderStatus> allowed = TRANSITIONS.get(from);
        return allowed != null && allowed.contains(to);
    }

    @Transactional
    public void transition(Long orderId, OrderStatus targetStatus, String reason) {
        ProductionOrder order = orderMapper.selectById(orderId);
        OrderStatus currentStatus = order.getStatus();

        if (!canTransition(currentStatus, targetStatus)) {
            // i18n: 使用MessageSource获取国际化消息
            throw new BusinessException(
                messageSource.getMessage("order.invalidTransition",
                    new Object[]{currentStatus, targetStatus}, LocaleContextHolder.getLocale()));
        }

        beforeTransition(order, targetStatus);
        order.setStatus(targetStatus);
        orderMapper.updateById(order);
        logStateChange(orderId, currentStatus, targetStatus, reason);
        afterTransition(order, currentStatus, targetStatus);
    }

    private void beforeTransition(ProductionOrder order, OrderStatus targetStatus) {
        switch (targetStatus) {
            case RELEASED:
                Long woCount = workOrderMapper.countByOrderId(order.getId());
                if (woCount == 0) {
                    throw new BusinessException("order.noWorkOrders");
                }
                break;
            case IN_PROGRESS:
                Long inProgressCount = workOrderMapper.countByOrderAndStatus(
                    order.getId(), WorkOrderStatus.IN_PROGRESS);
                if (inProgressCount == 0) {
                    throw new BusinessException("order.noActiveWorkOrders");
                }
                break;
            case COMPLETED:
                if (order.getCompletedQuantity().compareTo(order.getPlanQuantity()) < 0) {
                    throw new BusinessException("order.planNotReached");
                }
                break;
        }
    }

    private void afterTransition(ProductionOrder order, OrderStatus from, OrderStatus to) {
        switch (to) {
            case RELEASED:
                notificationService.sendOrderReleased(order);
                break;
            case COMPLETED:
                order.setActualEndDate(LocalDate.now());
                orderMapper.updateById(order);
                notificationService.sendOrderCompleted(order);
                break;
            case CLOSED:
                workOrderService.closeByOrder(order.getId());
                break;
        }
    }
}
```

### 🔸 3.2 生产工单状态机（含SETUP状态 - 高级版增强）

#### 3.2.1 状态定义

```java
public enum WorkOrderStatus {
    CREATED("已创建", "Created"),
    DISPATCHED("已派工", "Dispatched"),
    SETUP("调试中", "Setup/Debug"),       // 🔸 高级版专有：换模/开机调试阶段
    IN_PROGRESS("生产中", "In Progress"),
    PAUSED("已暂停", "Paused"),
    COMPLETED("已完成", "Completed"),
    CLOSED("已关闭", "Closed");

    private final String labelZh;
    private final String labelEn;
}
```

#### 3.2.2 状态流转图

```mermaid
stateDiagram-v2
    [*] --> CREATED: Create work order
    CREATED --> DISPATCHED: Dispatch
    CREATED --> CLOSED: Close
    DISPATCHED --> SETUP: Start (mold change needed) 🔸
    DISPATCHED --> IN_PROGRESS: Start (no mold change)
    DISPATCHED --> CLOSED: Close
    SETUP --> IN_PROGRESS: First check passed / Debug complete 🔸
    SETUP --> CLOSED: Close
    IN_PROGRESS --> PAUSED: Pause (downtime)
    IN_PROGRESS --> COMPLETED: Complete
    IN_PROGRESS --> CLOSED: Close
    PAUSED --> IN_PROGRESS: Resume
    PAUSED --> CLOSED: Close
    COMPLETED --> CLOSED: Close
    CLOSED --> [*]

    note right of SETUP
        🔸 SETUP是挤出生产特有状态
        换模/开机调试阶段
        此阶段产出计为废料
        首检合格后进入正式生产
    end note
```

**说明**：`SETUP`（调试中）是挤出生产特有的状态。当换模/换型后，产线需要经历开机调试阶段，此阶段产出为废料。首检合格后才进入正式生产 `IN_PROGRESS` 状态。

#### 3.2.3 状态流转规则

| 当前状态 | 允许的目标状态 | 触发条件 | 业务规则 |
|---------|--------------|---------|---------|
| CREATED | DISPATCHED, CLOSED | 派工/关闭 | 派工需指定产线、班次、操作员 |
| DISPATCHED | 🔸SETUP, IN_PROGRESS, CLOSED | 开始生产 | 需换模→SETUP；无需换模→IN_PROGRESS |
| 🔸SETUP | IN_PROGRESS, CLOSED | 首检合格/调试完成 | 首检合格后自动流转；不合格保持SETUP |
| IN_PROGRESS | PAUSED, COMPLETED, CLOSED | 暂停/完工/关闭 | 暂停同步创建停机记录 |
| PAUSED | IN_PROGRESS, CLOSED | 恢复/关闭 | 恢复时停机记录自动关闭 |
| COMPLETED | CLOSED | 关闭 | 更新订单完成数量 |

#### 3.2.4 完整Java代码实现

```java
@Service
public class WorkOrderStateMachine {

    @Autowired
    private MessageSource messageSource;
    @Autowired
    private WorkOrderMapper workOrderMapper;
    @Autowired
    private MoldService moldService;
    @Autowired
    private MoldChangeService moldChangeService;
    @Autowired
    private WasteRecordService wasteRecordService;
    @Autowired
    private DowntimeService downtimeService;
    @Autowired
    private LineRunStatusService lineRunStatusService;
    @Autowired
    private NotificationService notificationService;

    private static final Map<WorkOrderStatus, List<WorkOrderStatus>> TRANSITIONS = new HashMap<>();

    static {
        TRANSITIONS.put(WorkOrderStatus.CREATED,
            Arrays.asList(WorkOrderStatus.DISPATCHED, WorkOrderStatus.CLOSED));
        TRANSITIONS.put(WorkOrderStatus.DISPATCHED,
            Arrays.asList(WorkOrderStatus.SETUP, WorkOrderStatus.IN_PROGRESS, WorkOrderStatus.CLOSED));
        TRANSITIONS.put(WorkOrderStatus.SETUP,
            Arrays.asList(WorkOrderStatus.IN_PROGRESS, WorkOrderStatus.CLOSED));
        TRANSITIONS.put(WorkOrderStatus.IN_PROGRESS,
            Arrays.asList(WorkOrderStatus.PAUSED, WorkOrderStatus.COMPLETED, WorkOrderStatus.CLOSED));
        TRANSITIONS.put(WorkOrderStatus.PAUSED,
            Arrays.asList(WorkOrderStatus.IN_PROGRESS, WorkOrderStatus.CLOSED));
        TRANSITIONS.put(WorkOrderStatus.COMPLETED,
            Arrays.asList(WorkOrderStatus.CLOSED));
    }

    public boolean canTransition(WorkOrderStatus from, WorkOrderStatus to) {
        List<WorkOrderStatus> allowed = TRANSITIONS.get(from);
        return allowed != null && allowed.contains(to);
    }

    @Transactional
    public TransitionResult transition(Long workOrderId, WorkOrderStatus targetStatus,
                                       TransitionContext context) {
        WorkOrder workOrder = workOrderMapper.selectById(workOrderId);
        WorkOrderStatus currentStatus = workOrder.getStatus();

        if (!canTransition(currentStatus, targetStatus)) {
            throw new BusinessException(
                messageSource.getMessage("workOrder.invalidTransition",
                    new Object[]{currentStatus, targetStatus},
                    LocaleContextHolder.getLocale()));
        }

        beforeTransition(workOrder, targetStatus, context);
        updateWorkOrderStatus(workOrder, targetStatus, context);
        logStateChange(workOrderId, currentStatus, targetStatus, context.getReason());
        return afterTransition(workOrder, currentStatus, targetStatus, context);
    }

    private void beforeTransition(WorkOrder workOrder, WorkOrderStatus targetStatus,
                                  TransitionContext context) {
        switch (targetStatus) {
            case DISPATCHED:
                if (context.getLineId() == null || context.getOperatorId() == null) {
                    throw new BusinessException("workOrder.dispatchInfoIncomplete");
                }
                break;
            case SETUP:
                // 🔸 检查模具是否需要更换
                if (context.getNewMoldId() == null) {
                    throw new BusinessException("workOrder.moldRequired");
                }
                MesMold newMold = moldService.getById(context.getNewMoldId());
                if (!"AVAILABLE".equals(newMold.getStatus())) {
                    throw new BusinessException("workOrder.moldNotAvailable");
                }
                break;
            case IN_PROGRESS:
                if (WorkOrderStatus.DISPATCHED.equals(workOrder.getStatus())) {
                    if (workOrder.getLineId() == null) {
                        throw new BusinessException("workOrder.notDispatched");
                    }
                }
                break;
            case COMPLETED:
                if (workOrder.getCompletedQuantity().compareTo(BigDecimal.ZERO) <= 0) {
                    throw new BusinessException("workOrder.noReport");
                }
                break;
        }
    }

    private void updateWorkOrderStatus(WorkOrder workOrder, WorkOrderStatus targetStatus,
                                       TransitionContext context) {
        workOrder.setStatus(targetStatus);
        switch (targetStatus) {
            case DISPATCHED:
                workOrder.setLineId(context.getLineId());
                workOrder.setShiftId(context.getShiftId());
                workOrder.setOperatorId(context.getOperatorId());
                break;
            case SETUP:
                // 🔸 记录进入调试时间
                workOrder.setActualStartTime(LocalDateTime.now());
                workOrder.setMoldId(context.getNewMoldId());
                break;
            case IN_PROGRESS:
                if (workOrder.getActualStartTime() == null) {
                    workOrder.setActualStartTime(LocalDateTime.now());
                }
                if (workOrder.getSetupEndTime() == null
                    && WorkOrderStatus.SETUP.equals(workOrder.getStatus())) {
                    // 🔸 从SETUP到IN_PROGRESS，记录调试结束时间
                    workOrder.setSetupEndTime(LocalDateTime.now());
                }
                break;
            case COMPLETED:
                workOrder.setActualEndTime(LocalDateTime.now());
                break;
        }
        workOrderMapper.updateById(workOrder);
    }

    private TransitionResult afterTransition(WorkOrder workOrder, WorkOrderStatus from,
                                             WorkOrderStatus to, TransitionContext context) {
        TransitionResult result = new TransitionResult();
        switch (to) {
            case DISPATCHED:
                notificationService.sendWorkOrderDispatched(workOrder);
                break;
            case SETUP:
                // 🔸 更新产线运行状态为SETUP
                lineRunStatusService.updateStatus(workOrder.getLineId(), LineRunStatus.SETUP);
                // 🔸 创建换模记录
                if (context.getOldMoldId() != null) {
                    Long moldChangeId = moldChangeService.create(
                        workOrder.getLineId(), workOrder.getId(),
                        context.getOldMoldId(), context.getNewMoldId(),
                        context.getChangeReason(), context.getOperatorId());
                    result.setMoldChangeId(moldChangeId);
                }
                break;
            case IN_PROGRESS:
                // 更新产线运行状态为RUNNING
                lineRunStatusService.updateStatus(workOrder.getLineId(), LineRunStatus.RUNNING);
                // 更新订单状态为生产中
                updateProductionOrderStatus(workOrder.getProductionOrderId());
                break;
            case PAUSED:
                // 🔸 更新产线运行状态为DOWN
                lineRunStatusService.updateStatus(workOrder.getLineId(), LineRunStatus.DOWN);
                // 🔸 自动创建停机记录
                if (context.getDowntimeType() != null) {
                    Long downtimeId = downtimeService.create(
                        workOrder.getLineId(), workOrder.getId(),
                        context.getDowntimeType(), context.getDowntimeReason(),
                        context.getEquipmentId(), context.getOperatorId(),
                        context.getDescription());
                    result.setDowntimeId(downtimeId);
                    // 非计划停机自动创建异常
                    if ("UNPLANNED".equals(context.getDowntimeType())) {
                        Long exceptionId = exceptionService.createFromDowntime(
                            workOrder, context.getDowntimeReason(), context.getDescription());
                        result.setExceptionId(exceptionId);
                    }
                }
                break;
            case COMPLETED:
                // 🔸 更新产线状态为IDLE
                lineRunStatusService.updateStatus(workOrder.getLineId(), LineRunStatus.IDLE);
                // 🔸 记录停机废料
                if (context.getShutdownWasteWeight() != null
                    && context.getShutdownWasteWeight().compareTo(BigDecimal.ZERO) > 0) {
                    wasteRecordService.record(workOrder.getId(), workOrder.getLineId(),
                        "SHUTDOWN", context.getShutdownWasteWeight(), null,
                        "Shutdown waste", null, context.getOperatorId());
                }
                // 更新订单完成进度
                updateProductionOrderProgress(workOrder.getProductionOrderId());
                notificationService.sendWorkOrderCompleted(workOrder);
                break;
        }
        return result;
    }
}

/**
 * 状态流转上下文
 */
@Data
public class TransitionContext {
    private Long lineId;
    private Long shiftId;
    private Long operatorId;
    private String operatorName;
    private String reason;
    // 🔸 高级版扩展字段
    private Long oldMoldId;
    private Long newMoldId;
    private String changeReason;
    private String downtimeType;
    private String downtimeReason;
    private Long equipmentId;
    private String description;
    private BigDecimal shutdownWasteWeight;
}

/**
 * 状态流转结果
 */
@Data
public class TransitionResult {
    private Long moldChangeId;
    private Long downtimeId;
    private Long exceptionId;
}
```

### 🔸 3.3 产线运行状态机（高级版专有）

#### 3.3.1 状态定义

```java
public enum LineRunStatus {
    IDLE("空闲", "Idle"),         // 无工单，产线未运行
    SETUP("调试中", "Setup"),     // 换模/开机调试阶段
    RUNNING("生产中", "Running"), // 正常生产运行
    DOWN("停机", "Down");         // 停机状态（计划或非计划）

    private final String labelZh;
    private final String labelEn;
}
```

#### 3.3.2 状态流转图

```mermaid
stateDiagram-v2
    [*] --> IDLE: Initial state
    IDLE --> SETUP: Start mold change/debug
    IDLE --> RUNNING: Start production (no mold change)
    SETUP --> RUNNING: Debug complete / First check passed
    SETUP --> DOWN: Fault during setup
    RUNNING --> DOWN: Downtime (planned/unplanned)
    RUNNING --> IDLE: Work order completed (no follow-up)
    DOWN --> SETUP: Repaired, restart debug
    DOWN --> RUNNING: Repaired, resume production
    DOWN --> IDLE: Long downtime / shutdown

    note right of IDLE : No active work order
    note right of SETUP : Mold change / parameter tuning
    note right of RUNNING : Normal production
    note right of DOWN : Planned or unplanned stop
```

#### 3.3.3 状态流转规则

| 当前状态 | 允许的目标状态 | 触发条件 | 业务规则 |
|---------|--------------|---------|---------|
| IDLE | SETUP, RUNNING | 工单开始 | 需换模→SETUP；不需→RUNNING |
| SETUP | RUNNING, DOWN | 首检合格/调试完成→RUNNING；故障→DOWN | 首检不合格保持SETUP |
| RUNNING | DOWN, IDLE | 停机→DOWN；工单完工无后续→IDLE | IDLE时自动结束产线工作 |
| DOWN | SETUP, RUNNING, IDLE | 修复后按情况恢复 | 需重新调试→SETUP；直接恢复→RUNNING |

#### 3.3.4 产线运行状态机代码实现

```java
@Service
public class LineRunStatusService {

    private static final Map<LineRunStatus, List<LineRunStatus>> TRANSITIONS = new HashMap<>();

    static {
        TRANSITIONS.put(LineRunStatus.IDLE,
            Arrays.asList(LineRunStatus.SETUP, LineRunStatus.RUNNING));
        TRANSITIONS.put(LineRunStatus.SETUP,
            Arrays.asList(LineRunStatus.RUNNING, LineRunStatus.DOWN));
        TRANSITIONS.put(LineRunStatus.RUNNING,
            Arrays.asList(LineRunStatus.DOWN, LineRunStatus.IDLE));
        TRANSITIONS.put(LineRunStatus.DOWN,
            Arrays.asList(LineRunStatus.SETUP, LineRunStatus.RUNNING, LineRunStatus.IDLE));
    }

    @Transactional
    public void updateStatus(Long lineId, LineRunStatus targetStatus) {
        MesProductionLine line = lineMapper.selectById(lineId);
        LineRunStatus currentStatus = line.getRunStatus();

        if (currentStatus == targetStatus) {
            return; // 状态相同，无需流转
        }

        if (!canTransition(currentStatus, targetStatus)) {
            throw new BusinessException(
                messageSource.getMessage("line.invalidStatusTransition",
                    new Object[]{currentStatus, targetStatus},
                    LocaleContextHolder.getLocale()));
        }

        line.setRunStatus(targetStatus);
        line.setStatusUpdateTime(LocalDateTime.now());
        lineMapper.updateById(line);

        // 记录状态变更日志
        logStatusChange(lineId, currentStatus, targetStatus);
    }

    public boolean canTransition(LineRunStatus from, LineRunStatus to) {
        List<LineRunStatus> allowed = TRANSITIONS.get(from);
        return allowed != null && allowed.contains(to);
    }
}
```

### 🔸 3.4 模具状态机（高级版专有）

#### 3.4.1 状态定义

```java
public enum MoldStatus {
    AVAILABLE("可用", "Available"),  // 可用于生产
    IN_USE("使用中", "In Use"),      // 正在产线上使用
    REPAIR("维修中", "Under Repair"),// 送修中
    SCRAP("已报废", "Scrapped");     // 已报废

    private final String labelZh;
    private final String labelEn;
}
```

#### 3.4.2 状态流转图

```mermaid
stateDiagram-v2
    [*] --> AVAILABLE: Register new mold
    AVAILABLE --> IN_USE: Installed on production line
    AVAILABLE --> REPAIR: Send for repair
    AVAILABLE --> SCRAP: Scrap
    IN_USE --> AVAILABLE: Removed from line (mold change)
    IN_USE --> REPAIR: Fault detected during use
    REPAIR --> AVAILABLE: Repair completed
    REPAIR --> SCRAP: Beyond repair
    SCRAP --> [*]: End of lifecycle

    note right of AVAILABLE : Ready for use\nCan be selected for mold change
    note right of IN_USE : Mounted on a line\nCannot be selected by another line
    note right of REPAIR : Under maintenance\nCannot be used
    note right of SCRAP : End of life\nIrreversible
```

#### 3.4.3 状态流转规则

| 当前状态 | 允许的目标状态 | 触发条件 | 业务约束 |
|---------|--------------|---------|---------|
| AVAILABLE | IN_USE, REPAIR, SCRAP | 上机/送修/报废 | IN_USE时绑定产线ID |
| IN_USE | AVAILABLE, REPAIR | 换下/送修 | 换下时清除产线绑定，使用次数+1 |
| REPAIR | AVAILABLE, SCRAP | 修复/报废 | 修复后更新维修日期 |
| SCRAP | （终态） | - | 不可恢复 |

#### 3.4.4 模具状态机代码实现

```java
@Service
public class MoldStateMachine {

    private static final Map<MoldStatus, List<MoldStatus>> TRANSITIONS = new HashMap<>();

    static {
        TRANSITIONS.put(MoldStatus.AVAILABLE,
            Arrays.asList(MoldStatus.IN_USE, MoldStatus.REPAIR, MoldStatus.SCRAP));
        TRANSITIONS.put(MoldStatus.IN_USE,
            Arrays.asList(MoldStatus.AVAILABLE, MoldStatus.REPAIR));
        TRANSITIONS.put(MoldStatus.REPAIR,
            Arrays.asList(MoldStatus.AVAILABLE, MoldStatus.SCRAP));
        // SCRAP is terminal state, no transitions
    }

    @Transactional
    public void transition(Long moldId, MoldStatus targetStatus, MoldTransitionContext context) {
        MesMold mold = moldMapper.selectById(moldId);
        MoldStatus currentStatus = mold.getStatus();

        if (!canTransition(currentStatus, targetStatus)) {
            throw new BusinessException(
                messageSource.getMessage("mold.invalidTransition",
                    new Object[]{currentStatus, targetStatus},
                    LocaleContextHolder.getLocale()));
        }

        // 更新模具状态和相关字段
        mold.setStatus(targetStatus);
        switch (targetStatus) {
            case IN_USE:
                mold.setCurrentLineId(context.getLineId());
                break;
            case AVAILABLE:
                if (MoldStatus.IN_USE.equals(currentStatus)) {
                    mold.setCurrentLineId(null);
                    mold.setUseCount(mold.getUseCount() + 1);
                }
                if (MoldStatus.REPAIR.equals(currentStatus)) {
                    mold.setLastMaintenanceDate(LocalDate.now());
                }
                break;
            case SCRAP:
                mold.setCurrentLineId(null);
                mold.setScrapDate(LocalDate.now());
                mold.setScrapReason(context.getReason());
                break;
        }
        moldMapper.updateById(mold);

        logStatusChange(moldId, currentStatus, targetStatus, context.getReason());
    }

    public boolean canTransition(MoldStatus from, MoldStatus to) {
        List<MoldStatus> allowed = TRANSITIONS.get(from);
        return allowed != null && allowed.contains(to);
    }
}
```

### 3.5 异常状态机

#### 3.5.1 状态定义

```java
public enum ExceptionStatus {
    PENDING("待处理", "Pending"),
    PROCESSING("处理中", "Processing"),
    RESOLVED("已解决", "Resolved"),
    CLOSED("已关闭", "Closed");

    private final String labelZh;
    private final String labelEn;
}
```

#### 3.5.2 状态流转图

```mermaid
stateDiagram-v2
    [*] --> PENDING: Report exception
    PENDING --> PROCESSING: Assign handler
    PENDING --> CLOSED: Close directly
    PROCESSING --> RESOLVED: Handle completed
    PROCESSING --> CLOSED: Close
    RESOLVED --> CLOSED: Confirm & close
    CLOSED --> [*]
```

#### 3.5.3 状态流转规则

| 当前状态 | 允许的目标状态 | 触发条件 |
|---------|--------------|---------|
| PENDING | PROCESSING, CLOSED | 分配处理人/直接关闭 |
| PROCESSING | RESOLVED, CLOSED | 处理完成/关闭 |
| RESOLVED | CLOSED | 确认关闭 |

---

## 4. API安全设计

### 4.1 IOT数据签名验证

```java
@Component
public class IotSignatureValidator {

    @Value("${iot.api.secret}")
    private String apiSecret;

    /**
     * Verify IOT push data signature
     * Algorithm: MD5(body + timestamp + secret)
     * Replay prevention: timestamp within 5 minutes
     */
    public boolean validateSignature(String body, String timestamp, String sign) {
        // Check timestamp freshness (5-minute window)
        long requestTime = Long.parseLong(timestamp);
        long currentTime = System.currentTimeMillis() / 1000;
        if (Math.abs(currentTime - requestTime) > 300) {
            return false;
        }

        String expectedSign = DigestUtils.md5Hex(body + timestamp + apiSecret);
        return expectedSign.equalsIgnoreCase(sign);
    }
}

@RestController
@RequestMapping("/api/v1/iot/data")
public class IotDataController {

    @Autowired
    private IotSignatureValidator signatureValidator;

    @PostMapping("/push")
    public Result<?> pushData(@RequestBody String body,
                             @RequestHeader("X-IOT-Timestamp") String timestamp,
                             @RequestHeader("X-IOT-Sign") String sign) {
        if (!signatureValidator.validateSignature(body, timestamp, sign)) {
            return Result.error(403, messageSource.getMessage(
                "iot.signatureInvalid", null, LocaleContextHolder.getLocale()));
        }
        // Process data...
        return Result.ok();
    }
}
```

### 4.2 接口限流

```java
@Configuration
public class RateLimitConfig {
    @Bean
    public RedisRateLimiter rateLimiter() {
        return new RedisRateLimiter(100, 200); // 100 rps, burst 200
    }
}

@Aspect
@Component
public class RateLimitAspect {
    @Around("@annotation(rateLimit)")
    public Object around(ProceedingJoinPoint point, RateLimit rateLimit) throws Throwable {
        String key = rateLimit.key();
        if (!rateLimiter.tryAcquire(key)) {
            throw new BusinessException(
                messageSource.getMessage("api.rateLimitExceeded", null,
                    LocaleContextHolder.getLocale()));
        }
        return point.proceed();
    }
}
```

---

## 5. 全局异常处理架构

### 5.1 异常处理分层架构

```text
异常处理分层架构：

╔════════════════════════════════════════════════════════════╗
║  Controller层                                              ║
║  - 不捕获异常，由 GlobalExceptionHandler 统一处理           ║
║  - 参数校验用 @Validated + BindingResult                    ║
╚════════════════════════════════════════════════════════════╝
                              │ 异常向上传播
╔════════════════════════════════════════════════════════════╗
║  Service层                                                 ║
║  - 业务校验失败 → 抛出 BusinessException                    ║
║  - 高风险方法 → try-catch 包裹，记录日志后重新抛出           ║
║  - 事务管理 → @Transactional(rollbackFor=Exception.class)   ║
║  - 分段事务 → IOT原始数据用 REQUIRES_NEW 独立保存           ║
╚════════════════════════════════════════════════════════════╝
                              │ 异常自然传播
╔════════════════════════════════════════════════════════════╗
║  Mapper层                                                  ║
║  - 不捕获异常，自然向上传播                                 ║
║  - SQL异常转为 DataAccessException                          ║
╚════════════════════════════════════════════════════════════╝
```

### 5.2 GlobalExceptionHandler 实现

```java
/**
 * 全局异常处理器
 * 位置：mes-framework 模块 com.ruoyi.framework.web.exception
 * 职责：统一捕获并处理所有未被捕获的异常，返回规范化响应
 */
@RestControllerAdvice
@Slf4j
public class GlobalExceptionHandler {

    @Autowired
    private AsyncExceptionLogService asyncExceptionLogService;

    /**
     * 1. 业务异常处理
     * 场景：状态不合法、参数校验失败、业务规则不满足、换模/停机校验失败等
     */
    @ExceptionHandler(BusinessException.class)
    public Result<?> handleBusinessException(BusinessException e,
                                              HttpServletRequest request) {
        log.warn("业务异常 [URI={}]: {}", request.getRequestURI(), e.getMessage());
        return Result.error(e.getCode() != null ? e.getCode() : 400, e.getMessage());
    }

    /**
     * 2. 参数校验异常处理
     * 场景：@Validated 注解触发的参数校验失败
     */
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public Result<?> handleValidationException(MethodArgumentNotValidException e,
                                                HttpServletRequest request) {
        String message = e.getBindingResult().getFieldErrors().stream()
            .map(error -> error.getField() + ": " + error.getDefaultMessage())
            .collect(Collectors.joining("; "));
        log.warn("参数校验失败 [URI={}]: {}", request.getRequestURI(), message);
        return Result.error(400,
            MessageUtils.message("validation.failed") + ": " + message);
    }

    /**
     * 3. 数据库异常处理
     * 场景：SQL执行失败、连接超时、唯一约束冲突等
     */
    @ExceptionHandler(DataAccessException.class)
    public Result<?> handleDataAccessException(DataAccessException e,
                                                HttpServletRequest request) {
        log.error("数据库异常 [URI={}]: {}", request.getRequestURI(), e.getMessage(), e);
        // 异步记录异常日志
        asyncExceptionLogService.record("DB_ERROR", request.getRequestURI(), e);
        return Result.error(500,
            MessageUtils.message("system.db.error"));
    }

    /**
     * 4. 未知异常处理（兜底）
     * 场景：所有未被上述 handler 捕获的异常
     */
    @ExceptionHandler(Exception.class)
    public Result<?> handleException(Exception e,
                                      HttpServletRequest request) {
        log.error("系统异常 [URI={}]: {}", request.getRequestURI(), e.getMessage(), e);
        // 异步记录异常日志
        asyncExceptionLogService.record("SYSTEM_ERROR", request.getRequestURI(), e);
        return Result.error(500,
            MessageUtils.message("system.error"));
    }
}
```

### 5.3 AsyncExceptionLogService 异步异常日志服务

```java
/**
 * 异步异常日志记录服务
 * 位置：mes-framework 模块 com.ruoyi.framework.web.service
 * 职责：异步将异常信息写入数据库，不影响主流程性能
 */
@Service
@Slf4j
public class AsyncExceptionLogService {

    @Autowired
    private ExceptionLogMapper exceptionLogMapper;

    /**
     * 异步记录异常日志
     * @param errorType  异常类型（DB_ERROR / SYSTEM_ERROR / IOT_PROCESS / MOLD_CHANGE 等）
     * @param bizKey     业务键值（URI / 设备ID / 工单号 / 模具ID等）
     * @param exception  异常对象
     */
    @Async("exceptionLogExecutor")
    public void record(String errorType, String bizKey, Exception exception) {
        try {
            ExceptionLog logEntry = new ExceptionLog();
            logEntry.setErrorType(errorType);
            logEntry.setBizKey(bizKey);
            logEntry.setErrorMessage(exception.getMessage());
            logEntry.setStackTrace(getStackTrace(exception, 2000)); // 截取前2000字符
            logEntry.setOccurTime(LocalDateTime.now());
            logEntry.setServerIp(IpUtils.getHostIp());
            logEntry.setRequestUri(bizKey);

            exceptionLogMapper.insert(logEntry);
        } catch (Exception e) {
            // 异常日志记录失败不能影响主流程
            log.error("异常日志记录失败: {}", e.getMessage());
        }
    }

    /**
     * 截取异常堆栈信息
     */
    private String getStackTrace(Exception e, int maxLength) {
        StringWriter sw = new StringWriter();
        e.printStackTrace(new PrintWriter(sw));
        String stackTrace = sw.toString();
        return stackTrace.length() > maxLength
            ? stackTrace.substring(0, maxLength) + "..."
            : stackTrace;
    }
}
```

### 5.4 异步线程池配置

```java
/**
 * 异步任务线程池配置
 * 位置：mes-framework 模块 com.ruoyi.framework.config
 */
@Configuration
@EnableAsync
public class AsyncConfig {

    @Bean("exceptionLogExecutor")
    public Executor exceptionLogExecutor() {
        ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
        executor.setCorePoolSize(2);
        executor.setMaxPoolSize(5);
        executor.setQueueCapacity(100);
        executor.setThreadNamePrefix("exception-log-");
        executor.setRejectedExecutionHandler(new ThreadPoolExecutor.CallerRunsPolicy());
        executor.initialize();
        return executor;
    }
}
```

### 5.5 异常日志表设计

```sql
-- 异常日志表 / Exception Log Table
CREATE TABLE mes_exception_log (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    error_type    VARCHAR(50)   NOT NULL COMMENT '异常类型 (DB_ERROR/SYSTEM_ERROR/IOT_PROCESS/MOLD_CHANGE/BIZ_ERROR)',
    biz_key       VARCHAR(200)  NULL     COMMENT '业务键值 (工单号/设备ID/模具ID/URI等)',
    error_message VARCHAR(500)  NULL     COMMENT '异常消息',
    stack_trace   TEXT          NULL     COMMENT '异常堆栈 (截取前2000字符)',
    request_uri   VARCHAR(200)  NULL     COMMENT '请求URI',
    server_ip     VARCHAR(50)   NULL     COMMENT '服务器IP',
    occur_time    DATETIME      NOT NULL COMMENT '发生时间',
    create_time   DATETIME      DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_error_type (error_type),
    INDEX idx_occur_time (occur_time),
    INDEX idx_biz_key (biz_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='异常日志表';
```

### 5.6 异常处理流程图

```text
客户端请求
    │
    ├─ Controller层
    │   ├─ @Validated 参数校验失败 → MethodArgumentNotValidException
    │   └─ 调用 Service
    │
    ├─ Service层
    │   ├─ 业务校验失败 → throw BusinessException(用户可读消息)
    │   ├─ 高风险方法 try-catch → log.error + throw BusinessException
    │   ├─ 事务回滚 → @Transactional 自动回滚
    │   └─ IOT分段事务 → REQUIRES_NEW 保证原始数据独立保存
    │
    ├─ Mapper层
    │   └─ SQL异常 → DataAccessException
    │
    └─ GlobalExceptionHandler (统一拦截)
        ├─ BusinessException      → 400 + 用户可读消息
        ├─ ValidationException    → 400 + 字段校验详情
        ├─ DataAccessException    → 500 + 通用错误 + 异步记录日志
        └─ Exception(兜底)       → 500 + 通用错误 + 异步记录日志
```

### 5.7 高级版异常类型扩展

高级版在基础版异常类型基础上，增加以下专有异常类型：

| 异常类型 | 触发场景 | 说明 |
|---------|---------|------|
| MOLD_CHANGE | 换模流程异常 | 模具状态校验失败、换模超时等 |
| DOWNTIME_MGMT | 停机管理异常 | 停机分类错误、恢复校验失败等 |
| OEE_CALC | OEE计算异常 | 数据不完整、计算溢出等 |
| PROCESS_PARAM | 工艺参数异常 | 参数越限、采集超时等 |

### 5.8 国际化消息补充

在现有 i18n 资源文件中补充异常处理相关消息：

**messages_en.properties** 补充：
```properties
# Exception handling messages
validation.failed=Parameter validation failed
system.db.error=System error, please try again later
system.error=Internal server error, please contact administrator
operation.failed=Operation [{0}] failed, please try again
mold.change.failed=Mold change operation failed
downtime.record.failed=Downtime record operation failed
```

**messages_zh_CN.properties** 补充：
```properties
# 异常处理消息
validation.failed=参数校验失败
system.db.error=系统异常，请稍后重试
system.error=系统内部错误，请联系管理员
operation.failed=操作[{0}]失败，请重试
mold.change.failed=换模操作失败
downtime.record.failed=停机记录操作失败
```

---

## 6. Swagger配置

```java
@Configuration
@EnableSwagger2
public class SwaggerConfig {

    @Bean
    public Docket api() {
        return new Docket(DocumentationType.SWAGGER_2)
            .apiInfo(apiInfo())
            .select()
            .apis(RequestHandlerSelectors.basePackage("com.mes.controller"))
            .paths(PathSelectors.ant("/api/**"))
            .build()
            .securitySchemes(Collections.singletonList(securityScheme()))
            .securityContexts(Collections.singletonList(securityContext()))
            .tags(
                new Tag("Workshop", "Workshop Management"),
                new Tag("ProductionLine", "Production Line Management"),
                new Tag("Mold", "🔸 Mold Management (Professional)"),
                new Tag("ProductionOrder", "Production Order Management"),
                new Tag("WorkOrder", "Work Order Management"),
                new Tag("MoldChange", "🔸 Mold Change Management (Professional)"),
                new Tag("WasteRecord", "🔸 Waste Record Management (Professional)"),
                new Tag("Downtime", "🔸 Downtime Management (Professional)"),
                new Tag("QualityCheck", "Quality Check Management"),
                new Tag("Exception", "Exception Management"),
                new Tag("IOT", "IOT Data Integration"),
                new Tag("Dashboard", "Dashboard & KPI"),
                new Tag("Report", "Reports & Analytics"),
                new Tag("System", "System Configuration"),
                new Tag("I18n", "Internationalization")
            );
    }

    private ApiInfo apiInfo() {
        return new ApiInfoBuilder()
            .title("Overseas Extrusion MES System API (Professional Edition)")
            .description("Professional Edition MES for extrusion production management with mold management, waste tracking, OEE analytics, and multi-language support")
            .version("1.0.0")
            .build();
    }

    private SecurityScheme securityScheme() {
        return new ApiKey("JWT", "Authorization", "header");
    }
}
```

### 5.1 API注解示例

```java
@Api(tags = "🔸 Mold Management")
@RestController
@RequestMapping("/api/v1/molds")
public class MoldController {

    @ApiOperation("Get mold list")
    @GetMapping
    public Result<PageResult<MoldVO>> list(MoldQueryDTO query) { ... }

    @ApiOperation("Create mold")
    @PostMapping
    public Result<IdVO> create(@RequestBody @Validated MoldDTO dto) { ... }

    @ApiOperation("Update mold status")
    @PatchMapping("/{id}/status")
    public Result<?> updateStatus(@PathVariable Long id,
                                  @RequestBody MoldStatusDTO dto) { ... }

    @ApiOperation("Get mold usage statistics")
    @GetMapping("/{id}/statistics")
    public Result<MoldStatisticsVO> statistics(@PathVariable Long id) { ... }
}
```

---

## 7. 多语言API设计

### 7.1 后端国际化配置

```java
@Configuration
public class I18nConfig {

    @Bean
    public LocaleResolver localeResolver() {
        AcceptHeaderLocaleResolver resolver = new AcceptHeaderLocaleResolver();
        resolver.setDefaultLocale(Locale.US); // Default: English
        return resolver;
    }

    @Bean
    public MessageSource messageSource() {
        ReloadableResourceBundleMessageSource source = new ReloadableResourceBundleMessageSource();
        source.setBasename("classpath:i18n/messages");
        source.setDefaultEncoding("UTF-8");
        return source;
    }
}
```

### 7.2 消息文件示例

**messages_en.properties**：
```properties
order.created=Order created successfully
order.released=Order released successfully
order.invalidTransition=Cannot transition from [{0}] to [{1}]
workOrder.setup=Entering setup/debug phase
workOrder.moldRequired=Mold selection is required
mold.created=Mold created successfully
mold.notAvailable=Mold is not available (current status: {0})
mold.invalidTransition=Cannot transition mold from [{0}] to [{1}]
waste.recorded=Waste record created
downtime.ended=Downtime ended. Duration: {0} minutes
iot.signatureInvalid=IOT signature verification failed
iot.paramOverLimit=Parameter [{0}] exceeded limit: {1} (Threshold: {2})
```

**messages_zh_CN.properties**：
```properties
order.created=订单创建成功
order.released=订单下发成功
order.invalidTransition=不允许从状态[{0}]流转到状态[{1}]
workOrder.setup=进入调试阶段
workOrder.moldRequired=必须选择模具
mold.created=模具创建成功
mold.notAvailable=模具不可用（当前状态：{0}）
mold.invalidTransition=不允许从状态[{0}]流转到状态[{1}]
waste.recorded=废料记录成功
downtime.ended=停机已结束，停机时长：{0}分钟
iot.signatureInvalid=IOT签名验证失败
iot.paramOverLimit=参数[{0}]越限：{1}（阈值：{2}）
```

### 7.3 数据字典国际化

```sql
-- 数据字典增加多语言标签字段
ALTER TABLE sys_dict_data ADD COLUMN label_en VARCHAR(100) COMMENT 'English label';
ALTER TABLE sys_dict_data ADD COLUMN label_es VARCHAR(100) COMMENT 'Spanish label';

-- 示例数据
INSERT INTO sys_dict_data (dict_type, dict_value, dict_label, label_en)
VALUES ('waste_type', 'STARTUP', '开机废料', 'Start-up Waste');
INSERT INTO sys_dict_data (dict_type, dict_value, dict_label, label_en)
VALUES ('waste_type', 'MOLD_CHANGE', '换模废料', 'Mold Change Waste');
INSERT INTO sys_dict_data (dict_type, dict_value, dict_label, label_en)
VALUES ('downtime_reason', 'EQUIPMENT_FAULT', '设备故障', 'Equipment Fault');
```

---

---

## 🆕 8. V1.1新增API接口

### 8.1 称重管理API（同基础版 + 高级版扩展）

高级版称重记录包含模具关联字段，API响应增加模具信息。

**接口列表**:

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 创建称重记录 | POST | /api/v1/weighing-records | 创建称重记录(含模具信息) |
| 查询称重记录 | GET | /api/v1/weighing-records | 分页查询 |
| 称重记录详情 | GET | /api/v1/weighing-records/{id} | 获取详情 |
| 工单称重记录 | GET | /api/v1/weighing-records/work-order/{workOrderId} | 查询工单称重记录 |
| 🔸 模具称重统计 | GET | /api/v1/weighing-records/mold-statistics | 按模具统计节约率 |
| 称重统计 | GET | /api/v1/weighing-records/statistics | 称重统计 |
| 节约率分析 | GET | /api/v1/weighing-records/saving-analysis | 节约率趋势 |

**高级版响应示例**:

```json
{
  "id": 1001,
  "weighingCode": "WR20260210001",
  "moldId": 5,
  "moldCode": "MOLD-DN110-001",
  "moldName": "DN110口模",
  "netWeight": 62.500,
  "standardMweight": 1.250,
  "actualMweight": 1.245,
  "savingRate": 0.40,
  "weightCondition": 1
}
```

### 8.2 装框配置API（同基础版）

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 创建装框配置 | POST | /api/v1/frame-configs | 创建 |
| 更新装框配置 | PUT | /api/v1/frame-configs/{id} | 更新 |
| 删除装框配置 | DELETE | /api/v1/frame-configs/{id} | 删除 |
| 查询装框配置 | GET | /api/v1/frame-configs | 查询 |
| 装框配置详情 | GET | /api/v1/frame-configs/{id} | 详情 |
| 按框号查询 | GET | /api/v1/frame-configs/by-number/{frameNumber} | 按框号查询 |
| 可用框列表 | GET | /api/v1/frame-configs/available | 可用框 |
| 更新框状态 | PATCH | /api/v1/frame-configs/{id}/status | 状态变更 |
| 框使用统计 | GET | /api/v1/frame-configs/usage-statistics | 使用统计 |

### 8.3 采集点配置API（高级版包含更多数据类型）

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 创建采集点 | POST | /api/v1/collection-points | 创建(含工艺参数类型) |
| 更新采集点 | PUT | /api/v1/collection-points/{id} | 更新 |
| 删除采集点 | DELETE | /api/v1/collection-points/{id} | 删除 |
| 查询采集点 | GET | /api/v1/collection-points | 查询 |
| 采集点详情 | GET | /api/v1/collection-points/{id} | 详情 |
| 🔸 按数据类型查询 | GET | /api/v1/collection-points/by-type/{dataType} | 支持工艺参数类型 |
| 创建模板 | POST | /api/v1/collection-point-templates | 创建模板 |
| 查询模板 | GET | /api/v1/collection-point-templates | 查询模板 |
| 应用模板 | POST | /api/v1/collection-point-templates/{id}/apply | 应用到设备 |
| 设备采集点关联 | POST | /api/v1/equipment-points | 创建关联 |
| 设备采集点列表 | GET | /api/v1/equipment-points/equipment/{equipmentId} | 查询设备采集点 |

**高级版数据类型扩展**:

```json
{
  "dataTypeOptions": [
    "LENGTH", "WEIGHT", "STATUS",
    "HAUL_SPEED", "SCREW_SPEED", 
    "ZONE_TEMP", "MELT_TEMP", "MELT_PRESSURE",
    "COOL_TEMP", "VACUUM"
  ]
}
```

### 8.4 报警管理API（高级版支持工艺参数报警）

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 创建报警规则 | POST | /api/v1/alarm-rules | 创建(支持工艺参数) |
| 更新报警规则 | PUT | /api/v1/alarm-rules/{id} | 更新 |
| 删除报警规则 | DELETE | /api/v1/alarm-rules/{id} | 删除 |
| 查询报警规则 | GET | /api/v1/alarm-rules | 查询 |
| 启用/禁用规则 | PATCH | /api/v1/alarm-rules/{id}/status | 状态变更 |
| 查询报警记录 | GET | /api/v1/alarm-records | 查询 |
| 报警记录详情 | GET | /api/v1/alarm-records/{id} | 详情 |
| 确认报警 | POST | /api/v1/alarm-records/{id}/acknowledge | 确认 |
| 处理报警 | POST | /api/v1/alarm-records/{id}/handle | 处理 |
| 关闭报警 | POST | /api/v1/alarm-records/{id}/close | 关闭 |
| 活动报警列表 | GET | /api/v1/alarm-records/active | 活动报警 |
| 未处理报警 | GET | /api/v1/alarm-records/unhandled | 未处理报警 |
| 报警统计 | GET | /api/v1/alarm-records/statistics | 统计分析 |
| 🔸 按设备统计 | GET | /api/v1/alarm-records/equipment-statistics | 设备报警统计 |

### 8.5 异常管理API增强

**高级版mes_exception表新增字段**:
- `alarm_record_id`: 关联报警记录ID
- `alarm_code`: 报警编码

**API响应增强**:

```json
GET /api/v1/exceptions/{id}
{
  "id": 1,
  "exceptionCode": "EX20260210001",
  "exceptionType": "PROCESS_ABNORMAL",
  "alarmRecordId": 5001,
  "alarmCode": "AL20260210001",
  "alarmLevel": "CRITICAL",
  "description": "熔体温度超限(255℃)"
}
```

---

## 9. 🆕 V1.1报警状态机

### 9.1 报警记录状态定义

| 状态 | 说明 | 中文 | 英文 |
|------|------|------|------|
| ACTIVE | 报警触发,等待确认 | 活动 | Active |
| ACKNOWLEDGED | 已确认,待处理 | 已确认 | Acknowledged |
| HANDLED | 已处理,待验证 | 已处理 | Handled |
| RESOLVED | 已恢复正常 | 已恢复 | Resolved |
| CLOSED | 已关闭 | 已关闭 | Closed |

### 9.2 报警状态流转图

```
              IOT参数越限触发
                    ↓
            ┌──────────────┐
            │    ACTIVE    │ ← 初始状态
            │   (活动)      │
            └──────────────┘
                    │ POST /alarm-records/{id}/acknowledge
                    ↓
            ┌──────────────┐
            │ ACKNOWLEDGED │
            │   (已确认)    │
            └──────────────┘
                    │ POST /alarm-records/{id}/handle
                    ↓
            ┌──────────────┐
            │   HANDLED    │
            │   (已处理)    │
            └──────────────┘
                    │ 参数自动恢复正常
                    ↓
            ┌──────────────┐
            │  RESOLVED    │
            │   (已恢复)    │
            └──────────────┘
                    │ POST /alarm-records/{id}/close
                    ↓
            ┌──────────────┐
            │   CLOSED     │
            │   (已关闭)    │ ← 终态
            └──────────────┘
```

---

## 10. 总结

本文档完整设计了海外挤出MES系统高级版（Professional Edition）的API接口和状态机，主要内容包括：

### V1.0 核心内容

1. **API设计规范**：RESTful风格、统一响应格式、JWT认证鉴权、多语言请求头
2. **核心API接口**：覆盖基础数据（含🔸模具管理）、订单管理、工单管理（含🔸SETUP流程）、🔸换模管理、🔸废料管理、🔸停机管理、数据采集（含🔸工艺参数）、质量管理（含🔸管材标准质检项）、异常管理、数据分析（含🔸OEE/废料率/设备利用率/换模统计）
3. **状态机设计**：
   - 订单状态机（5状态）
   - 🔸工单状态机（7状态，含SETUP）
   - 🔸产线运行状态机（4状态：IDLE/SETUP/RUNNING/DOWN）
   - 🔸模具状态机（4状态：AVAILABLE/IN_USE/REPAIR/SCRAP）
   - 异常状态机（4状态）
4. **安全设计**：IOT签名验证、接口限流、国际化错误消息
5. **Swagger配置**：API分组标注高级版专有模块
6. **多语言设计**：Accept-Language驱动、消息国际化、数据字典多语言

### 🆕 V1.1 增强内容

1. **称重管理API**：7个接口(含模具统计)，高级版支持模具关联分析
2. **装框配置API**：9个接口，框资产管理
3. **采集点配置API**：11个接口，支持工艺参数类型扩展
4. **报警管理API**：14个接口，支持规则配置、报警处理和统计
5. **报警状态机**：新增5状态流转(ACTIVE→ACKNOWLEDGED→HANDLED→RESOLVED→CLOSED)
6. **异常API增强**：响应数据增加报警关联字段
7. **物料API增强**：响应数据增加9个V1.1新增字段

🔸 标注的功能为高级版（Professional Edition）V1.0专有，基础版不包含。

---

> **文档版本**：V1.2 | **最后更新**：2026-02-10 | **适用范围**：海外挤出MES系统高级版（Professional Edition）
> **V1.2变更**：新增第5章「全局异常处理架构」，包含GlobalExceptionHandler、AsyncExceptionLogService、异常日志表设计、高级版异常类型扩展
