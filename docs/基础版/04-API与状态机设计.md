# 海外挤出MES系统API与状态机设计（基础版）

> **版本**：Standard Edition（基础版）
> **定位**：随设备销售、开箱即用、简单易用
> **适用场景**：1~3条产线，单体应用部署
> **多语言支持**：中文(zh-CN) / 英文(en-US)

---

## 1. API设计规范

### 1.1 RESTful API设计原则

#### 1.1.1 URL设计规范
- **基础路径**：`/api/v1/`
- **资源命名**：使用名词复数形式，小写字母，连字符分隔
- **层级关系**：不超过3层
- **参数传递**：查询参数用于过滤，路径参数用于资源定位

示例：
```
GET    /api/v1/orders                    # 获取订单列表
GET    /api/v1/orders/{id}               # 获取订单详情
POST   /api/v1/orders                    # 创建订单
PUT    /api/v1/orders/{id}               # 更新订单
DELETE /api/v1/orders/{id}               # 删除订单
POST   /api/v1/orders/{id}/release       # 下发订单（操作型API）
GET    /api/v1/orders/{id}/workorders    # 获取订单的工单列表
```

#### 1.1.2 HTTP方法规范
| HTTP方法 | 语义 | 示例 |
|---------|------|------|
| GET | 查询资源 | 获取订单列表、获取工单详情 |
| POST | 创建资源或执行操作 | 创建订单、下发订单、报工 |
| PUT | 更新资源（全量） | 更新车间信息 |
| PATCH | 更新资源（部分） | 更新设备状态 |
| DELETE | 删除资源 | 删除草稿订单 |

#### 1.1.3 状态码规范
| 状态码 | 含义 | 使用场景 |
|-------|------|---------|
| 200 OK | 请求成功 | 查询、更新操作 |
| 201 Created | 创建成功 | POST创建资源 |
| 204 No Content | 删除成功 | DELETE操作 |
| 400 Bad Request | 请求参数错误 | 参数校验失败 |
| 401 Unauthorized | 未认证 | Token无效或过期 |
| 403 Forbidden | 无权限 | 角色权限不足 |
| 404 Not Found | 资源不存在 | ID不存在 |
| 409 Conflict | 资源冲突 | 编码重复 |
| 500 Internal Server Error | 服务器错误 | 系统异常 |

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

**错误响应**：
```json
{
  "code": 400,
  "msg": "Parameter validation failed",
  "data": null
}
```

> **多语言说明**：`msg` 字段的内容由后端根据请求头 `Accept-Language` 自动返回对应语言的消息文本。

### 1.2 认证与鉴权

#### 1.2.1 JWT Token认证
```
Authorization: Bearer {token}
```

**登录接口**：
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
    "token": "eyJhbGciOiJIUzI1NiJ9...",
    "refreshToken": "xxx",
    "expiresIn": 7200,
    "userInfo": {
      "userId": 1,
      "userName": "admin",
      "nickName": "管理员",
      "roles": ["admin"],
      "permissions": ["*:*:*"],
      "lang": "en-US"
    }
  }
}
```

#### 1.2.2 Token刷新机制
```
POST /api/v1/auth/refresh
请求体：
{
  "refreshToken": "xxx"
}
响应：
{
  "code": 200,
  "data": {
    "token": "new_token...",
    "expiresIn": 7200
  }
}
```

#### 1.2.3 请求头规范
| 请求头 | 必需 | 说明 |
|-------|:----:|------|
| Authorization | 是（除登录接口外） | Bearer Token |
| Content-Type | 是 | application/json |
| Accept-Language | 否 | 语言偏好：zh-CN / en-US，默认en-US |

---

## 2. 核心API接口设计

### 2.1 基础数据API

#### 2.1.1 车间管理API

**获取车间列表**
```
GET /api/v1/workshops
参数：
  - name: 车间名称（模糊查询）
  - status: 状态（0-停用, 1-正常）
  - pageNum: 页码（默认1）
  - pageSize: 每页数量（默认10）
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
        "manager": "John",
        "phone": "+1-555-0100",
        "status": 1,
        "createTime": "2026-02-01 08:00:00"
      }
    ],
    "total": 1,
    "size": 10,
    "current": 1,
    "pages": 1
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
  "manager": "John",
  "phone": "+1-555-0100",
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "Created successfully",
  "data": {
    "id": 1
  }
}
```

**更新车间**
```
PUT /api/v1/workshops/{id}
请求体：
{
  "workshopName": "Extrusion Workshop A",
  "area": 1200.00,
  "manager": "John",
  "phone": "+1-555-0100"
}
响应：
{
  "code": 200,
  "msg": "Updated successfully"
}
```

**删除车间**
```
DELETE /api/v1/workshops/{id}
响应：
{
  "code": 200,
  "msg": "Deleted successfully"
}
```

#### 2.1.2 生产线管理API

**获取生产线列表**
```
GET /api/v1/production-lines
参数：
  - workshopId: 车间ID
  - lineName: 生产线名称（模糊查询）
  - status: 状态
  - pageNum: 页码
  - pageSize: 每页数量
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "lineCode": "LINE001",
        "lineName": "Extrusion Line 1",
        "workshopId": 1,
        "workshopName": "Extrusion Workshop 1",
        "lineType": "PIPE",
        "capacity": 100.00,
        "iotDeviceId": "IOT_LINE_001",
        "iotEnable": 1,
        "status": 1
      }
    ],
    "total": 1
  }
}
```

**创建生产线**
```
POST /api/v1/production-lines
请求体：
{
  "lineCode": "LINE001",
  "lineName": "Extrusion Line 1",
  "workshopId": 1,
  "lineType": "PIPE",
  "capacity": 100.00,
  "iotDeviceId": "IOT_LINE_001",
  "iotEnable": 1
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
GET /api/v1/equipments
参数：
  - lineId: 生产线ID
  - equipmentType: 设备类型（EXTRUDER/CALIBRATOR/COOLER/HAULER/CUTTER/METER/SCALE）
  - status: 状态
  - pageNum: 页码
  - pageSize: 每页数量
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
  "manufacturer": "Manufacturer A",
  "iotDeviceId": "IOT_METER_001",
  "iotEnable": 1
}
```

**更新设备状态**
```
PATCH /api/v1/equipments/{id}/status
请求体：
{
  "status": 1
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
        "shiftCode": "DAY",
        "shiftName": "Day Shift",
        "startTime": "08:00",
        "endTime": "20:00",
        "durationMinutes": 720,
        "crossDay": 0,
        "status": 1
      },
      {
        "id": 2,
        "shiftCode": "NIGHT",
        "shiftName": "Night Shift",
        "startTime": "20:00",
        "endTime": "08:00",
        "durationMinutes": 720,
        "crossDay": 1,
        "status": 1
      }
    ]
  }
}
```

**创建/更新班次**
```
POST /api/v1/shifts
请求体：
{
  "shiftCode": "DAY",
  "shiftName": "Day Shift",
  "startTime": "08:00",
  "endTime": "20:00"
}
```

#### 2.1.5 员工管理API

**获取员工列表**
```
GET /api/v1/employees
参数：
  - workshopId: 车间ID
  - position: 岗位（OPERATOR/INSPECTOR/SCHEDULER/MANAGER）
  - status: 状态
  - pageNum: 页码
  - pageSize: 每页数量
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
  "phone": "+1-555-0101",
  "userId": 10
}
```

#### 2.1.6 物料管理API（简化版）

> **注意**：基础版物料为简化版，不包含口径/壁厚/压力等级/线密度等管材专属字段。

**获取物料列表**
```
GET /api/v1/materials
参数：
  - materialCode: 物料编码
  - materialName: 物料名称
  - materialType: 类型（RAW-原料, PRODUCT-产品）
  - status: 状态
  - pageNum: 页码
  - pageSize: 每页数量
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "materialCode": "PROD001",
        "materialName": "PE Pipe DN110",
        "materialType": "PRODUCT",
        "specification": "DN110",
        "unit": "PCS",
        "status": 1
      }
    ],
    "total": 1
  }
}
```

**创建物料**
```
POST /api/v1/materials
请求体：
{
  "materialCode": "PROD001",
  "materialName": "PE Pipe DN110",
  "materialType": "PRODUCT",
  "specification": "DN110",
  "unit": "PCS",
  "remark": ""
}
```

#### 2.1.7 客户管理API

**获取客户列表**
```
GET /api/v1/customers
参数：
  - customerCode: 客户编码（模糊查询）
  - customerName: 客户名称（模糊查询）
  - status: 状态（0=停用, 1=启用）
  - pageNum: 页码
  - pageSize: 每页数量
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "customerCode": "CUST001",
        "customerName": "ABC Plastics Co., Ltd.",
        "shortName": "ABC Plastics",
        "contactPerson": "John Smith",
        "contactPhone": "+1-555-0100",
        "email": "john@abcplastics.com",
        "address": "123 Industrial Ave, Houston, TX",
        "country": "USA",
        "status": 1,
        "createTime": "2026-02-10 10:00:00"
      }
    ],
    "total": 1
  }
}
```

**获取客户详情**
```
GET /api/v1/customers/{id}
响应：
{
  "code": 200,
  "data": {
    "id": 1,
    "customerCode": "CUST001",
    "customerName": "ABC Plastics Co., Ltd.",
    "shortName": "ABC Plastics",
    "contactPerson": "John Smith",
    "contactPhone": "+1-555-0100",
    "email": "john@abcplastics.com",
    "address": "123 Industrial Ave, Houston, TX",
    "country": "USA",
    "status": 1,
    "remark": "",
    "createBy": "admin",
    "createTime": "2026-02-10 10:00:00"
  }
}
```

**创建客户**
```
POST /api/v1/customers
请求体：
{
  "customerCode": "CUST001",
  "customerName": "ABC Plastics Co., Ltd.",
  "shortName": "ABC Plastics",
  "contactPerson": "John Smith",
  "contactPhone": "+1-555-0100",
  "email": "john@abcplastics.com",
  "address": "123 Industrial Ave, Houston, TX",
  "country": "USA",
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "Created successfully",
  "data": {
    "id": 1
  }
}
```

**更新客户**
```
PUT /api/v1/customers/{id}
请求体：
{
  "customerName": "ABC Plastics Co., Ltd.",
  "shortName": "ABC Plastics",
  "contactPerson": "John Smith",
  "contactPhone": "+1-555-0200",
  "email": "john@abcplastics.com",
  "address": "456 Industrial Ave, Houston, TX",
  "country": "USA"
}
响应：
{
  "code": 200,
  "msg": "Updated successfully"
}
```

**删除客户**
```
DELETE /api/v1/customers/{id}
响应：
{
  "code": 200,
  "msg": "Deleted successfully"
}
错误响应（存在关联订单时）：
{
  "code": 500,
  "msg": "该客户已被 3 个生产订单引用，无法删除"
}
```

**启用/停用客户**
```
PUT /api/v1/customers/{id}/status
请求体：
{
  "status": 0
}
响应：
{
  "code": 200,
  "msg": "Status updated successfully"
}
```

**导出客户列表**
```
POST /api/v1/customers/export
参数：同列表查询参数
响应：Excel文件下载
```

### 2.2 订单管理API

#### 2.2.1 创建生产订单
```
POST /api/v1/production-orders
请求体：
{
  "orderName": "Customer A Order",
  "orderType": "NORMAL",
  "customerId": 1,
  "materialId": 1,
  "planQuantity": 1000,
  "planLength": 5000.00,
  "unit": "PCS",
  "planStartDate": "2026-02-10",
  "planEndDate": "2026-02-15",
  "priority": 5,
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "Created successfully",
  "data": {
    "id": 1,
    "orderCode": "PO20260210001"
  }
}
```

#### 2.2.2 获取订单列表
```
GET /api/v1/production-orders
参数：
  - orderCode: 订单编码
  - status: 订单状态（CREATED/RELEASED/IN_PROGRESS/COMPLETED/CLOSED）
  - materialId: 产品ID
  - customerName: 客户名称
  - startDate: 开始日期
  - endDate: 结束日期
  - pageNum: 页码
  - pageSize: 每页数量
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "orderCode": "PO20260210001",
        "orderName": "Customer A Order",
        "materialName": "PE Pipe DN110",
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

#### 2.2.3 获取订单详情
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
    "materialName": "PE Pipe DN110",
    "specification": "DN110",
    "planQuantity": 1000,
    "completedQuantity": 500,
    "planLength": 5000.00,
    "completedLength": 2500.00,
    "planStartDate": "2026-02-10",
    "planEndDate": "2026-02-15",
    "actualStartDate": "2026-02-10",
    "status": "IN_PROGRESS",
    "priority": 5,
    "remark": ""
  }
}
```

#### 2.2.4 下发订单
```
POST /api/v1/production-orders/{id}/release
响应：
{
  "code": 200,
  "msg": "Order released successfully"
}
```

#### 2.2.5 关闭订单
```
POST /api/v1/production-orders/{id}/close
请求体：
{
  "closeReason": "Order cancelled by customer"
}
响应：
{
  "code": 200,
  "msg": "Order closed successfully"
}
```

### 2.3 工单管理API

#### 2.3.1 创建工单
```
POST /api/v1/work-orders
请求体：
{
  "productionOrderId": 1,
  "materialId": 1,
  "planQuantity": 500,
  "planLength": 2500.00,
  "workshopId": 1,
  "planStartTime": "2026-02-10 08:00:00",
  "planEndTime": "2026-02-10 20:00:00",
  "priority": 5,
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "Created successfully",
  "data": {
    "id": 1,
    "workOrderCode": "WO20260210001"
  }
}
```

#### 2.3.2 获取工单列表
```
GET /api/v1/work-orders
参数：
  - workOrderCode: 工单编码
  - productionOrderId: 生产订单ID
  - status: 工单状态（CREATED/DISPATCHED/IN_PROGRESS/PAUSED/COMPLETED/CLOSED）
  - lineId: 生产线ID
  - operatorId: 操作员ID
  - startTime: 开始时间
  - endTime: 结束时间
  - pageNum: 页码
  - pageSize: 每页数量
```

#### 2.3.3 获取工单详情
```
GET /api/v1/work-orders/{id}
响应：
{
  "code": 200,
  "data": {
    "id": 1,
    "workOrderCode": "WO20260210001",
    "productionOrderCode": "PO20260210001",
    "materialName": "PE Pipe DN110",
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
    "shiftName": "Day Shift",
    "actualStartTime": "2026-02-10 08:05:00",
    "duration": 120
  }
}
```

#### 2.3.4 工单派工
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
  "msg": "Dispatched successfully"
}
```

#### 2.3.5 开始生产

> **基础版说明**：开始生产直接进入IN_PROGRESS状态，无需换模检测，无SETUP状态。

```
POST /api/v1/work-orders/{id}/start
请求体：
{
  "operatorId": 1,
  "lineId": 1,
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "Production started successfully",
  "data": {
    "reportId": 1
  }
}
```

#### 2.3.6 生产报工
```
POST /api/v1/work-orders/{id}/report
请求体：
{
  "reportQuantity": 100,
  "reportLength": 500.00,
  "reportWeight": 150.5,
  "qualifiedQuantity": 95,
  "defectiveQuantity": 5,
  "operatorId": 1,
  "dataSource": "MANUAL",
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "Report submitted successfully",
  "data": {
    "reportId": 2,
    "cumulativeQuantity": 350,
    "completionRate": 70.00
  }
}
```

#### 2.3.7 暂停生产
```
POST /api/v1/work-orders/{id}/pause
请求体：
{
  "pauseReason": "Equipment malfunction",
  "operatorId": 1
}
响应：
{
  "code": 200,
  "msg": "Production paused"
}
```

#### 2.3.8 恢复生产
```
POST /api/v1/work-orders/{id}/resume
请求体：
{
  "operatorId": 1,
  "remark": "Issue resolved"
}
响应：
{
  "code": 200,
  "msg": "Production resumed"
}
```

#### 2.3.9 完工报工
```
POST /api/v1/work-orders/{id}/complete
请求体：
{
  "finalQuantity": 500,
  "finalLength": 2500.00,
  "finalWeight": 750.5,
  "qualifiedQuantity": 480,
  "defectiveQuantity": 20,
  "operatorId": 1,
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "Work order completed successfully"
}
```

#### 2.3.10 关闭工单
```
POST /api/v1/work-orders/{id}/close
请求体：
{
  "closeReason": "Order cancelled"
}
响应：
{
  "code": 200,
  "msg": "Work order closed"
}
```

### 2.4 IOT数据API

#### 2.4.1 接收IOT推送数据

> **基础版说明**：仅支持计米(LENGTH)和称重(WEIGHT)两种数据类型，不支持工艺参数采集。

```
POST /api/v1/iot/data/push
请求头：
  X-IOT-Sign: {签名}
  X-IOT-Timestamp: {时间戳}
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
  "msg": "Data received successfully",
  "data": {
    "dataId": 1
  }
}
```

#### 2.4.2 批量接收IOT数据
```
POST /api/v1/iot/data/batch-push
请求头：
  X-IOT-Sign: {签名}
  X-IOT-Timestamp: {时间戳}
请求体：
{
  "dataList": [
    {
      "deviceId": "IOT_METER_001",
      "dataType": "LENGTH",
      "value": 100.5,
      "timestamp": "2026-02-10T10:30:00"
    },
    {
      "deviceId": "IOT_SCALE_001",
      "dataType": "WEIGHT",
      "value": 15.8,
      "timestamp": "2026-02-10T10:30:05"
    }
  ]
}
响应：
{
  "code": 200,
  "msg": "Batch data received successfully",
  "data": {
    "successCount": 2,
    "failCount": 0
  }
}
```

#### 2.4.3 查询计米数据
```
GET /api/v1/data/length
参数：
  - workOrderId: 工单ID
  - equipmentId: 设备ID
  - startTime: 开始时间
  - endTime: 结束时间
  - pageNum: 页码
  - pageSize: 每页数量
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "workOrderCode": "WO20260210001",
        "equipmentCode": "EQ001",
        "lengthValue": 100.5,
        "cumulativeLength": 2500.0,
        "dataSource": "IOT",
        "collectTime": "2026-02-10 10:30:00"
      }
    ],
    "total": 50
  }
}
```

#### 2.4.4 查询称重数据
```
GET /api/v1/data/weight
参数：
  - workOrderId: 工单ID
  - equipmentId: 设备ID
  - startTime: 开始时间
  - endTime: 结束时间
  - pageNum: 页码
  - pageSize: 每页数量
响应：
{
  "code": 200,
  "data": {
    "records": [
      {
        "id": 1,
        "workOrderCode": "WO20260210001",
        "equipmentCode": "EQ_SCALE_001",
        "weightValue": 18.84,
        "cumulativeWeight": 750.5,
        "dataSource": "IOT",
        "collectTime": "2026-02-10 10:35:00"
      }
    ],
    "total": 40
  }
}
```

### 2.5 质检API

> **基础版说明**：简化质检，主要记录合格/不合格判定，不包含管材标准质检项（壁厚/外径/椭圆度公差）配置。

#### 2.5.1 创建质检记录
```
POST /api/v1/quality-checks
请求体：
{
  "workOrderId": 1,
  "checkType": "PATROL",
  "checkQuantity": 50,
  "qualifiedQuantity": 48,
  "defectiveQuantity": 2,
  "checkResult": "QUALIFIED",
  "inspectorId": 1,
  "checkItems": [
    {
      "checkItem": "Appearance",
      "checkStandard": "Smooth surface, no scratches",
      "checkValue": "Pass",
      "checkResult": "QUALIFIED"
    },
    {
      "checkItem": "Dimension",
      "checkStandard": "DN110±2mm",
      "checkValue": "110.5mm",
      "checkResult": "QUALIFIED"
    }
  ],
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "Quality check record created",
  "data": {
    "id": 1,
    "checkCode": "QC20260210001"
  }
}
```

#### 2.5.2 获取质检记录列表
```
GET /api/v1/quality-checks
参数：
  - workOrderId: 工单ID
  - checkType: 质检类型（FIRST/PATROL/FINAL）
  - checkResult: 质检结果（QUALIFIED/UNQUALIFIED）
  - startTime: 开始时间
  - endTime: 结束时间
  - pageNum: 页码
  - pageSize: 每页数量
```

#### 2.5.3 获取质检详情
```
GET /api/v1/quality-checks/{id}
响应：
{
  "code": 200,
  "data": {
    "id": 1,
    "checkCode": "QC20260210001",
    "workOrderCode": "WO20260210001",
    "materialName": "PE Pipe DN110",
    "checkType": "PATROL",
    "checkQuantity": 50,
    "qualifiedQuantity": 48,
    "defectiveQuantity": 2,
    "checkResult": "QUALIFIED",
    "inspectorName": "Mike",
    "checkTime": "2026-02-10 14:00:00",
    "checkItems": [
      {
        "checkItem": "Appearance",
        "checkStandard": "Smooth surface, no scratches",
        "checkValue": "Pass",
        "checkResult": "QUALIFIED"
      }
    ]
  }
}
```

### 2.6 异常管理API

#### 2.6.1 创建异常（手工上报）
```
POST /api/v1/exceptions
请求体：
{
  "exceptionType": "EQUIPMENT",
  "exceptionLevel": "HIGH",
  "exceptionTitle": "Extruder temperature abnormal",
  "exceptionDesc": "Zone 3 temperature exceeds set value",
  "workOrderId": 1,
  "lineId": 1,
  "equipmentId": 1,
  "reporterId": 1,
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "Exception reported successfully",
  "data": {
    "id": 1,
    "exceptionCode": "EX20260210001"
  }
}
```

#### 2.6.2 获取异常列表
```
GET /api/v1/exceptions
参数：
  - exceptionType: 异常类型（EQUIPMENT/QUALITY/PROCESS/OTHER）
  - exceptionLevel: 异常级别（LOW/MEDIUM/HIGH/URGENT）
  - status: 异常状态（PENDING/PROCESSING/RESOLVED/CLOSED）
  - workOrderId: 工单ID
  - lineId: 生产线ID
  - startTime: 开始时间
  - endTime: 结束时间
  - pageNum: 页码
  - pageSize: 每页数量
```

#### 2.6.3 获取异常详情
```
GET /api/v1/exceptions/{id}
响应：
{
  "code": 200,
  "data": {
    "id": 1,
    "exceptionCode": "EX20260210001",
    "exceptionType": "EQUIPMENT",
    "exceptionLevel": "HIGH",
    "exceptionTitle": "Extruder temperature abnormal",
    "exceptionDesc": "Zone 3 temperature exceeds set value",
    "status": "PROCESSING",
    "reporterName": "John Smith",
    "reportTime": "2026-02-10 10:30:00",
    "handlerName": "Tom Lee",
    "handleResult": null,
    "handleTime": null,
    "workOrderCode": "WO20260210001",
    "lineName": "Extrusion Line 1"
  }
}
```

#### 2.6.4 分配异常处理人
```
POST /api/v1/exceptions/{id}/assign
请求体：
{
  "handlerId": 2,
  "remark": "Please check ASAP"
}
响应：
{
  "code": 200,
  "msg": "Exception assigned successfully"
}
```

#### 2.6.5 处理异常
```
POST /api/v1/exceptions/{id}/handle
请求体：
{
  "handleResult": "Replaced thermostat, temperature back to normal",
  "handlerId": 2
}
响应：
{
  "code": 200,
  "msg": "Exception handled successfully"
}
```

#### 2.6.6 关闭异常
```
POST /api/v1/exceptions/{id}/close
请求体：
{
  "closeReason": "Issue resolved and verified"
}
响应：
{
  "code": 200,
  "msg": "Exception closed"
}
```

### 2.7 看板API（基础版）

> **基础版说明**：看板数据为简化版，不包含工艺参数实时值、模具信息和废料率。

#### 2.7.1 获取生产看板数据
```
GET /api/v1/dashboard/production
参数：
  - lineId: 生产线ID（必填）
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
      "materialName": "PE Pipe DN110",
      "planQuantity": 500,
      "completedQuantity": 250,
      "completionRate": 50.00,
      "operatorName": "John Smith",
      "startTime": "2026-02-10 08:05:00"
    },
    "shiftOutput": {
      "shiftName": "Day Shift",
      "outputQuantity": 200,
      "outputLength": 1000.0,
      "outputWeight": 600.5
    },
    "dailyOutput": {
      "date": "2026-02-10",
      "outputQuantity": 250,
      "outputLength": 1250.0,
      "outputWeight": 750.5
    },
    "equipments": [
      {
        "equipmentCode": "EQ001",
        "equipmentName": "Length Meter 1",
        "equipmentType": "METER",
        "status": "NORMAL"
      },
      {
        "equipmentCode": "EQ002",
        "equipmentName": "Scale 1",
        "equipmentType": "SCALE",
        "status": "NORMAL"
      }
    ],
    "pendingExceptions": 1,
    "qualifiedRate": 96.00
  }
}
```

#### 2.7.2 获取车间总览
```
GET /api/v1/dashboard/workshop
参数：
  - workshopId: 车间ID
响应：
{
  "code": 200,
  "data": {
    "workshopName": "Extrusion Workshop 1",
    "totalLines": 3,
    "runningLines": 2,
    "idleLines": 1,
    "totalWorkOrders": 6,
    "inProgressWorkOrders": 2,
    "completedWorkOrders": 4,
    "todayOutput": {
      "quantity": 1500,
      "length": 7500.0,
      "weight": 4500.5
    },
    "qualifiedRate": 96.5,
    "pendingExceptions": 2,
    "lines": [
      {
        "lineId": 1,
        "lineName": "Extrusion Line 1",
        "status": "RUNNING",
        "currentWorkOrder": "WO20260210001",
        "completionRate": 50.00
      },
      {
        "lineId": 2,
        "lineName": "Extrusion Line 2",
        "status": "RUNNING",
        "currentWorkOrder": "WO20260210003",
        "completionRate": 75.00
      },
      {
        "lineId": 3,
        "lineName": "Extrusion Line 3",
        "status": "IDLE",
        "currentWorkOrder": null,
        "completionRate": 0
      }
    ]
  }
}
```

### 2.8 报表API

#### 2.8.1 日产量报表
```
GET /api/v1/reports/daily-output
参数：
  - startDate: 开始日期（必填）
  - endDate: 结束日期（必填）
  - lineId: 生产线ID（可选）
  - materialId: 产品ID（可选）
响应：
{
  "code": 200,
  "data": [
    {
      "reportDate": "2026-02-10",
      "lineName": "Extrusion Line 1",
      "materialName": "PE Pipe DN110",
      "totalQuantity": 500,
      "totalLength": 2500.0,
      "totalWeight": 750.5,
      "qualifiedQuantity": 480,
      "defectiveQuantity": 20,
      "qualifiedRate": 96.0
    }
  ]
}
```

#### 2.8.2 异常统计报表
```
GET /api/v1/reports/exception-statistics
参数：
  - startDate: 开始日期
  - endDate: 结束日期
  - exceptionType: 异常类型
响应：
{
  "code": 200,
  "data": {
    "byType": [
      {
        "exceptionType": "EQUIPMENT",
        "count": 5,
        "avgHandleTime": 90
      },
      {
        "exceptionType": "QUALITY",
        "count": 3,
        "avgHandleTime": 45
      }
    ],
    "byLevel": [
      { "exceptionLevel": "HIGH", "count": 4 },
      { "exceptionLevel": "MEDIUM", "count": 3 },
      { "exceptionLevel": "LOW", "count": 1 }
    ],
    "trend": [
      { "date": "2026-02-08", "count": 2 },
      { "date": "2026-02-09", "count": 3 },
      { "date": "2026-02-10", "count": 3 }
    ]
  }
}
```

#### 2.8.3 报表导出
```
GET /api/v1/reports/daily-output/export
参数：同日产量查询参数
响应：Excel文件流下载

GET /api/v1/reports/exception-statistics/export
参数：同异常统计查询参数
响应：Excel文件流下载
```

### 2.9 系统配置API

#### 2.9.1 获取IOT配置
```
GET /api/v1/system/iot-config
响应：
{
  "code": 200,
  "data": {
    "id": 1,
    "configName": "IOT Platform",
    "platformType": "STANDARD",
    "apiUrl": "https://iot.example.com/api",
    "mqttBroker": "mqtt.example.com",
    "mqttPort": 1883,
    "enablePush": 1,
    "enablePull": 0,
    "pullInterval": 5,
    "status": 1
  }
}
```

#### 2.9.2 更新IOT配置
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
响应：
{
  "code": 200,
  "msg": "Configuration updated"
}
```

#### 2.9.3 测试IOT连接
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

### 2.10 多语言API（i18n）

#### 2.10.1 获取前端语言包
```
GET /api/v1/system/lang/{lang}
路径参数：
  - lang: 语言代码（zh-CN / en-US）
响应：
{
  "code": 200,
  "data": {
    "lang": "en-US",
    "messages": {
      "common": {
        "save": "Save",
        "cancel": "Cancel",
        "confirm": "Confirm",
        "delete": "Delete",
        "search": "Search",
        "reset": "Reset",
        "add": "Add",
        "edit": "Edit",
        "export": "Export",
        "success": "Operation successful",
        "failed": "Operation failed"
      },
      "menu": {
        "dashboard": "Dashboard",
        "baseData": "Base Data",
        "workshop": "Workshop",
        "productionLine": "Production Line",
        "equipment": "Equipment",
        "shift": "Shift",
        "employee": "Employee",
        "material": "Material",
        "production": "Production",
        "order": "Order",
        "workOrder": "Work Order",
        "qualityCheck": "Quality Check",
        "exception": "Exception",
        "report": "Report",
        "system": "System"
      },
      "order": {
        "orderCode": "Order Code",
        "orderName": "Order Name",
        "customerName": "Customer",
        "planQuantity": "Plan Qty",
        "completedQuantity": "Completed Qty",
        "status": "Status",
        "statusCreated": "Created",
        "statusReleased": "Released",
        "statusInProgress": "In Progress",
        "statusCompleted": "Completed",
        "statusClosed": "Closed"
      },
      "workOrder": {
        "workOrderCode": "WO Code",
        "dispatch": "Dispatch",
        "start": "Start",
        "report": "Report",
        "pause": "Pause",
        "resume": "Resume",
        "complete": "Complete"
      }
    }
  }
}
```

#### 2.10.2 切换语言
```
PUT /api/v1/system/lang/switch
请求体：
{
  "lang": "zh-CN"
}
响应：
{
  "code": 200,
  "msg": "Language switched successfully",
  "data": {
    "lang": "zh-CN"
  }
}
```

> **说明**：切换语言后，后端会更新用户的语言偏好到数据库，同时前端会将语言设置持久化到 LocalStorage，后续请求自动携带 `Accept-Language` 头。

#### 2.10.3 获取数据字典（含多语言标签）
```
GET /api/v1/system/dict/{dictType}
请求头：
  Accept-Language: en-US
响应：
{
  "code": 200,
  "data": [
    {
      "dictValue": "EQUIPMENT",
      "dictLabel": "Equipment Exception",
      "dictSort": 1
    },
    {
      "dictValue": "QUALITY",
      "dictLabel": "Quality Exception",
      "dictSort": 2
    }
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
    CREATED --> RELEASED: Release Order
    CREATED --> CLOSED: Close Order
    RELEASED --> IN_PROGRESS: Work Order Started
    RELEASED --> CLOSED: Close Order
    IN_PROGRESS --> COMPLETED: All WO Completed
    IN_PROGRESS --> CLOSED: Close Order
    COMPLETED --> CLOSED: Close Order
    CLOSED --> [*]
```

#### 3.1.3 状态流转规则

| 当前状态 | 允许流转的目标状态 | 触发条件 | 业务规则 |
|---------|------------------|---------|---------|
| CREATED | RELEASED | 手动下发 | 订单信息完整 |
| CREATED | CLOSED | 手动关闭 | 填写关闭原因 |
| RELEASED | IN_PROGRESS | 工单开始生产 | 系统自动触发 |
| RELEASED | CLOSED | 手动关闭 | 关闭关联工单 |
| IN_PROGRESS | COMPLETED | 累计完成量≥计划量 | 系统自动或手动触发 |
| IN_PROGRESS | CLOSED | 手动关闭 | 关闭关联工单 |
| COMPLETED | CLOSED | 手动关闭 | 归档处理 |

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

    /**
     * 校验状态流转是否合法
     */
    public boolean canTransition(OrderStatus from, OrderStatus to) {
        List<OrderStatus> allowedStates = TRANSITIONS.get(from);
        return allowedStates != null && allowedStates.contains(to);
    }

    /**
     * 执行状态流转
     */
    @Transactional
    public void transition(Long orderId, OrderStatus targetStatus, String reason) {
        ProductionOrder order = orderMapper.selectById(orderId);
        OrderStatus currentStatus = order.getStatus();

        // 校验状态流转
        if (!canTransition(currentStatus, targetStatus)) {
            throw new BusinessException(
                MessageUtils.message("order.transition.invalid",
                    currentStatus, targetStatus));
        }

        // 执行状态流转前的业务逻辑
        beforeTransition(order, targetStatus);

        // 更新状态
        order.setStatus(targetStatus);
        orderMapper.updateById(order);

        // 记录状态变更日志
        logStateChange(orderId, currentStatus, targetStatus, reason);

        // 执行状态流转后的业务逻辑
        afterTransition(order, currentStatus, targetStatus);
    }

    /**
     * 状态流转前校验
     */
    private void beforeTransition(ProductionOrder order, OrderStatus targetStatus) {
        switch (targetStatus) {
            case RELEASED:
                // 校验订单信息完整性
                if (order.getMaterialId() == null) {
                    throw new BusinessException(
                        MessageUtils.message("order.material.required"));
                }
                break;
            case IN_PROGRESS:
                // 检查是否有工单开始生产
                Long inProgressCount = workOrderMapper.countByOrderAndStatus(
                    order.getId(), WorkOrderStatus.IN_PROGRESS);
                if (inProgressCount == 0) {
                    throw new BusinessException(
                        MessageUtils.message("order.no.active.workorder"));
                }
                break;
            case COMPLETED:
                // 检查是否达到计划数量
                if (order.getCompletedQuantity().compareTo(
                        order.getPlanQuantity()) < 0) {
                    throw new BusinessException(
                        MessageUtils.message("order.quantity.not.reached"));
                }
                break;
        }
    }

    /**
     * 状态流转后的业务逻辑
     */
    private void afterTransition(ProductionOrder order,
                                 OrderStatus from, OrderStatus to) {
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

### 3.2 生产工单状态机

#### 3.2.1 状态定义

> **基础版重要说明**：工单状态机不包含 SETUP（调试中）状态。从 DISPATCHED 直接进入 IN_PROGRESS。

```java
public enum WorkOrderStatus {
    CREATED("已创建", "Created"),
    DISPATCHED("已派工", "Dispatched"),
    // 基础版无 SETUP 状态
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
    [*] --> CREATED: Create Work Order
    CREATED --> DISPATCHED: Dispatch
    CREATED --> CLOSED: Close
    DISPATCHED --> IN_PROGRESS: Start Production
    DISPATCHED --> CLOSED: Close
    IN_PROGRESS --> PAUSED: Pause
    IN_PROGRESS --> COMPLETED: Complete
    IN_PROGRESS --> CLOSED: Close
    PAUSED --> IN_PROGRESS: Resume
    PAUSED --> CLOSED: Close
    COMPLETED --> CLOSED: Close
    CLOSED --> [*]
```

**与高级版的区别**：
- 基础版：DISPATCHED → IN_PROGRESS（直接开始，无需换模检测）
- 高级版：DISPATCHED → SETUP → IN_PROGRESS（需换模/调试后才开始）

#### 3.2.3 状态流转规则

| 当前状态 | 允许流转的目标状态 | 触发条件 | 业务规则 |
|---------|------------------|---------|---------|
| CREATED | DISPATCHED | 派工操作 | 指定产线、班次、操作员 |
| CREATED | CLOSED | 关闭操作 | 填写关闭原因 |
| DISPATCHED | IN_PROGRESS | 开始生产 | 直接进入生产状态 |
| DISPATCHED | CLOSED | 关闭操作 | 取消派工信息 |
| IN_PROGRESS | PAUSED | 暂停生产 | 填写暂停原因 |
| IN_PROGRESS | COMPLETED | 完工 | 必须有报工记录 |
| IN_PROGRESS | CLOSED | 关闭操作 | 异常情况关闭 |
| PAUSED | IN_PROGRESS | 恢复生产 | 故障修复后恢复 |
| PAUSED | CLOSED | 关闭操作 | 长期无法恢复 |
| COMPLETED | CLOSED | 关闭操作 | 归档处理 |

#### 3.2.4 状态流转代码实现

```java
@Service
public class WorkOrderStateMachine {

    private static final Map<WorkOrderStatus, List<WorkOrderStatus>> TRANSITIONS
        = new HashMap<>();

    static {
        // 基础版：无SETUP状态
        TRANSITIONS.put(WorkOrderStatus.CREATED,
            Arrays.asList(WorkOrderStatus.DISPATCHED, WorkOrderStatus.CLOSED));
        TRANSITIONS.put(WorkOrderStatus.DISPATCHED,
            Arrays.asList(WorkOrderStatus.IN_PROGRESS, WorkOrderStatus.CLOSED));
        TRANSITIONS.put(WorkOrderStatus.IN_PROGRESS,
            Arrays.asList(WorkOrderStatus.PAUSED,
                         WorkOrderStatus.COMPLETED,
                         WorkOrderStatus.CLOSED));
        TRANSITIONS.put(WorkOrderStatus.PAUSED,
            Arrays.asList(WorkOrderStatus.IN_PROGRESS, WorkOrderStatus.CLOSED));
        TRANSITIONS.put(WorkOrderStatus.COMPLETED,
            Arrays.asList(WorkOrderStatus.CLOSED));
    }

    public boolean canTransition(WorkOrderStatus from, WorkOrderStatus to) {
        List<WorkOrderStatus> allowedStates = TRANSITIONS.get(from);
        return allowedStates != null && allowedStates.contains(to);
    }

    @Transactional
    public void transition(Long workOrderId, WorkOrderStatus targetStatus,
                          TransitionContext context) {
        WorkOrder workOrder = workOrderMapper.selectById(workOrderId);
        WorkOrderStatus currentStatus = workOrder.getStatus();

        if (!canTransition(currentStatus, targetStatus)) {
            throw new BusinessException(
                MessageUtils.message("workorder.transition.invalid",
                    currentStatus.getLabelEn(), targetStatus.getLabelEn()));
        }

        beforeTransition(workOrder, targetStatus, context);
        updateWorkOrderStatus(workOrder, targetStatus, context);
        logStateChange(workOrderId, currentStatus, targetStatus,
                      context.getReason());
        afterTransition(workOrder, currentStatus, targetStatus, context);
    }

    private void beforeTransition(WorkOrder workOrder,
                                 WorkOrderStatus targetStatus,
                                 TransitionContext context) {
        switch (targetStatus) {
            case DISPATCHED:
                if (context.getLineId() == null
                    || context.getOperatorId() == null) {
                    throw new BusinessException(
                        MessageUtils.message("workorder.dispatch.info.incomplete"));
                }
                break;
            case IN_PROGRESS:
                if (workOrder.getLineId() == null) {
                    throw new BusinessException(
                        MessageUtils.message("workorder.not.dispatched"));
                }
                break;
            case COMPLETED:
                if (workOrder.getCompletedQuantity()
                    .compareTo(BigDecimal.ZERO) <= 0) {
                    throw new BusinessException(
                        MessageUtils.message("workorder.no.report"));
                }
                break;
        }
    }

    private void updateWorkOrderStatus(WorkOrder workOrder,
                                      WorkOrderStatus targetStatus,
                                      TransitionContext context) {
        workOrder.setStatus(targetStatus);

        switch (targetStatus) {
            case DISPATCHED:
                workOrder.setLineId(context.getLineId());
                workOrder.setShiftId(context.getShiftId());
                workOrder.setOperatorId(context.getOperatorId());
                workOrder.setOperatorName(context.getOperatorName());
                break;
            case IN_PROGRESS:
                if (workOrder.getActualStartTime() == null) {
                    workOrder.setActualStartTime(LocalDateTime.now());
                }
                break;
            case COMPLETED:
                workOrder.setActualEndTime(LocalDateTime.now());
                break;
        }

        workOrderMapper.updateById(workOrder);
    }

    private void afterTransition(WorkOrder workOrder, WorkOrderStatus from,
                               WorkOrderStatus to, TransitionContext context) {
        switch (to) {
            case DISPATCHED:
                notificationService.sendWorkOrderDispatched(workOrder);
                break;
            case IN_PROGRESS:
                updateProductionOrderStatus(workOrder.getProductionOrderId());
                break;
            case PAUSED:
                // 基础版暂停不自动创建停机记录，仅记录暂停原因
                break;
            case COMPLETED:
                updateProductionOrderProgress(
                    workOrder.getProductionOrderId());
                notificationService.sendWorkOrderCompleted(workOrder);
                break;
        }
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
}
```

### 3.3 异常状态机

#### 3.3.1 状态定义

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

#### 3.3.2 状态流转图

```mermaid
stateDiagram-v2
    [*] --> PENDING: Report Exception
    PENDING --> PROCESSING: Assign Handler
    PENDING --> CLOSED: Close Directly
    PROCESSING --> RESOLVED: Handle Complete
    PROCESSING --> CLOSED: Close
    RESOLVED --> CLOSED: Confirm & Close
    CLOSED --> [*]
```

#### 3.3.3 状态流转规则

| 当前状态 | 允许流转的目标状态 | 触发条件 | 业务规则 |
|---------|------------------|---------|---------|
| PENDING | PROCESSING | 分配处理人 | 指定处理人员 |
| PENDING | CLOSED | 直接关闭 | 误报或无需处理 |
| PROCESSING | RESOLVED | 处理完成 | 填写处理结果 |
| PROCESSING | CLOSED | 关闭 | 无法处理或不再需要 |
| RESOLVED | CLOSED | 确认关闭 | 验证处理结果 |

#### 3.3.4 异常状态机代码实现

```java
@Service
public class ExceptionStateMachine {

    private static final Map<ExceptionStatus, List<ExceptionStatus>> TRANSITIONS
        = new HashMap<>();

    static {
        TRANSITIONS.put(ExceptionStatus.PENDING,
            Arrays.asList(ExceptionStatus.PROCESSING, ExceptionStatus.CLOSED));
        TRANSITIONS.put(ExceptionStatus.PROCESSING,
            Arrays.asList(ExceptionStatus.RESOLVED, ExceptionStatus.CLOSED));
        TRANSITIONS.put(ExceptionStatus.RESOLVED,
            Arrays.asList(ExceptionStatus.CLOSED));
    }

    @Transactional
    public void transition(Long exceptionId, ExceptionStatus targetStatus,
                          String handlerId, String result) {
        MesException exception = exceptionMapper.selectById(exceptionId);
        ExceptionStatus currentStatus = exception.getStatus();

        if (!canTransition(currentStatus, targetStatus)) {
            throw new BusinessException(
                MessageUtils.message("exception.transition.invalid",
                    currentStatus, targetStatus));
        }

        exception.setStatus(targetStatus);

        switch (targetStatus) {
            case PROCESSING:
                exception.setHandlerId(Long.parseLong(handlerId));
                exception.setHandleStartTime(LocalDateTime.now());
                break;
            case RESOLVED:
                exception.setHandleResult(result);
                exception.setHandleEndTime(LocalDateTime.now());
                // 计算处理时长（分钟）
                long minutes = ChronoUnit.MINUTES.between(
                    exception.getHandleStartTime(),
                    exception.getHandleEndTime());
                exception.setHandleDuration(minutes);
                break;
            case CLOSED:
                exception.setCloseTime(LocalDateTime.now());
                exception.setCloseReason(result);
                break;
        }

        exceptionMapper.updateById(exception);
        logStateChange(exceptionId, currentStatus, targetStatus, result);
    }
}
```

### 3.4 基础版状态机总览

> **基础版不包含**：产线运行状态机（IDLE/SETUP/RUNNING/DOWN）和模具状态机（AVAILABLE/IN_USE/REPAIR/SCRAP）。

| 状态机 | 状态流转 | 说明 |
|-------|---------|------|
| 订单状态 | CREATED → RELEASED → IN_PROGRESS → COMPLETED → CLOSED | 与高级版相同 |
| 工单状态 | CREATED → DISPATCHED → IN_PROGRESS → PAUSED ⇄ → COMPLETED → CLOSED | **无SETUP状态** |
| 异常状态 | PENDING → PROCESSING → RESOLVED → CLOSED | 与高级版相同 |

---

## 4. API安全设计

### 4.1 IOT接口签名验证

```java
@Component
public class IotSignatureValidator {

    @Value("${iot.api.secret}")
    private String apiSecret;

    /**
     * 验证IOT推送数据的签名
     * 签名算法：MD5(body + timestamp + secret)
     * 时间戳有效期：5分钟
     */
    public boolean validateSignature(String body, String timestamp,
                                     String sign) {
        // 检查时间戳，防止重放攻击（5分钟内有效）
        long requestTime = Long.parseLong(timestamp);
        long currentTime = System.currentTimeMillis() / 1000;
        if (Math.abs(currentTime - requestTime) > 300) {
            return false;
        }

        // 计算签名: MD5(body + timestamp + secret)
        String expectedSign = DigestUtils.md5Hex(
            body + timestamp + apiSecret);

        return expectedSign.equalsIgnoreCase(sign);
    }
}

@RestController
@RequestMapping("/api/v1/iot/data")
public class IotDataController {

    @Autowired
    private IotSignatureValidator signatureValidator;

    @PostMapping("/push")
    public Result<?> pushData(
            @RequestBody String body,
            @RequestHeader("X-IOT-Timestamp") String timestamp,
            @RequestHeader("X-IOT-Sign") String sign) {
        // 验证签名
        if (!signatureValidator.validateSignature(body, timestamp, sign)) {
            return Result.error(403,
                MessageUtils.message("iot.signature.invalid"));
        }

        // 解析并处理数据
        IotDataDTO dto = JSON.parseObject(body, IotDataDTO.class);
        iotDataService.processData(dto);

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
        // 每秒最多100个请求，突发最多200个
        return new RedisRateLimiter(100, 200);
    }
}

// 自定义限流注解
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface RateLimit {
    String key() default "";
    int permitsPerSecond() default 100;
}

@Aspect
@Component
public class RateLimitAspect {

    @Autowired
    private RedisRateLimiter rateLimiter;

    @Around("@annotation(rateLimit)")
    public Object around(ProceedingJoinPoint point,
                         RateLimit rateLimit) throws Throwable {
        String key = rateLimit.key();
        boolean allowed = rateLimiter.tryAcquire(key);

        if (!allowed) {
            throw new BusinessException(
                MessageUtils.message("api.rate.limit.exceeded"));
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
     * 场景：状态不合法、参数校验失败、业务规则不满足等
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
     * @param errorType  异常类型（DB_ERROR / SYSTEM_ERROR / IOT_PROCESS 等）
     * @param bizKey     业务键值（URI / 设备ID / 工单号等）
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
    error_type    VARCHAR(50)   NOT NULL COMMENT '异常类型 (DB_ERROR/SYSTEM_ERROR/IOT_PROCESS/BIZ_ERROR)',
    biz_key       VARCHAR(200)  NULL     COMMENT '业务键值 (工单号/设备ID/URI等)',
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
    │   └─ 事务回滚 → @Transactional 自动回滚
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

### 5.7 国际化消息补充

在现有 i18n 资源文件中补充异常处理相关消息：

**messages_en.properties** 补充：
```properties
# Exception handling messages
validation.failed=Parameter validation failed
system.db.error=System error, please try again later
system.error=Internal server error, please contact administrator
operation.failed=Operation [{0}] failed, please try again
```

**messages_zh_CN.properties** 补充：
```properties
# 异常处理消息
validation.failed=参数校验失败
system.db.error=系统异常，请稍后重试
system.error=系统内部错误，请联系管理员
operation.failed=操作[{0}]失败，请重试
```

---

## 6. Swagger配置示例

```java
@Configuration
@EnableSwagger2
public class SwaggerConfig {

    @Bean
    public Docket api() {
        return new Docket(DocumentationType.SWAGGER_2)
            .apiInfo(apiInfo())
            .select()
            .apis(RequestHandlerSelectors.basePackage(
                "com.mes.controller"))
            .paths(PathSelectors.ant("/api/**"))
            .build()
            .securitySchemes(
                Collections.singletonList(securityScheme()))
            .securityContexts(
                Collections.singletonList(securityContext()));
    }

    private ApiInfo apiInfo() {
        return new ApiInfoBuilder()
            .title("Extrusion MES System API (Standard Edition)")
            .description("Lightweight MES for overseas extrusion production")
            .version("1.0.0")
            .build();
    }

    private SecurityScheme securityScheme() {
        return new ApiKey("JWT", "Authorization", "header");
    }

    private SecurityContext securityContext() {
        return SecurityContext.builder()
            .securityReferences(defaultAuth())
            .build();
    }

    private List<SecurityReference> defaultAuth() {
        AuthorizationScope scope =
            new AuthorizationScope("global", "accessEverything");
        return Collections.singletonList(
            new SecurityReference("JWT",
                new AuthorizationScope[]{scope}));
    }
}

// Controller注解示例
@Api(tags = "Work Order Management")
@RestController
@RequestMapping("/api/v1/work-orders")
public class WorkOrderController {

    @ApiOperation("Create Work Order")
    @PostMapping
    public Result<WorkOrderVO> create(
            @RequestBody @Validated WorkOrderDTO dto) {
        // ...
    }

    @ApiOperation("Start Production")
    @PostMapping("/{id}/start")
    public Result<?> start(
            @ApiParam(value = "Work Order ID", required = true)
            @PathVariable Long id,
            @RequestBody WorkOrderStartDTO dto) {
        // ...
    }
}
```

---

## 7. 多语言（i18n）设计详解

### 7.1 Accept-Language Header处理

```java
@Component
public class I18nInterceptor implements HandlerInterceptor {

    @Override
    public boolean preHandle(HttpServletRequest request,
                            HttpServletResponse response,
                            Object handler) {
        String lang = request.getHeader("Accept-Language");
        if (StringUtils.isBlank(lang)) {
            lang = "en-US"; // 默认英文
        }
        // 设置当前线程语言环境
        LocaleContextHolder.setLocale(parseLocale(lang));
        return true;
    }

    private Locale parseLocale(String lang) {
        switch (lang) {
            case "zh-CN": return Locale.SIMPLIFIED_CHINESE;
            case "en-US": return Locale.US;
            default: return Locale.US;
        }
    }
}
```

### 7.2 后端消息国际化

**资源文件结构**：
```
src/main/resources/
  ├── messages_en.properties
  ├── messages_zh_CN.properties
```

**messages_en.properties**：
```properties
order.create.success=Order created successfully
order.release.success=Order released successfully
order.transition.invalid=Cannot transition from [{0}] to [{1}]
order.material.required=Product material is required
order.no.active.workorder=No active work order found
order.quantity.not.reached=Planned quantity not reached
workorder.dispatch.info.incomplete=Dispatch information is incomplete
workorder.not.dispatched=Work order has not been dispatched
workorder.no.report=No production report, cannot complete
iot.signature.invalid=IOT signature verification failed
api.rate.limit.exceeded=Too many requests, please try again later
exception.transition.invalid=Cannot transition from [{0}] to [{1}]
```

**messages_zh_CN.properties**：
```properties
order.create.success=订单创建成功
order.release.success=订单下发成功
order.transition.invalid=不允许从状态[{0}]流转到状态[{1}]
order.material.required=产品物料不能为空
order.no.active.workorder=没有生产中的工单
order.quantity.not.reached=未达到计划数量
workorder.dispatch.info.incomplete=派工信息不完整
workorder.not.dispatched=工单未派工
workorder.no.report=未报工，无法完工
iot.signature.invalid=IOT签名验证失败
api.rate.limit.exceeded=请求过于频繁，请稍后再试
exception.transition.invalid=不允许从状态[{0}]流转到状态[{1}]
```

**消息工具类**：
```java
@Component
public class MessageUtils {

    private static MessageSource messageSource;

    @Autowired
    public void setMessageSource(MessageSource messageSource) {
        MessageUtils.messageSource = messageSource;
    }

    /**
     * 根据当前线程语言环境获取国际化消息
     */
    public static String message(String code, Object... args) {
        Locale locale = LocaleContextHolder.getLocale();
        return messageSource.getMessage(code, args, code, locale);
    }
}
```

### 7.3 前端国际化方案

**vue-i18n 配置**：
```javascript
// src/i18n/index.js
import { createI18n } from 'vue-i18n'
import zhCN from './locales/zh-CN.json'
import enUS from './locales/en-US.json'

const i18n = createI18n({
  locale: localStorage.getItem('lang') || 'en-US',
  fallbackLocale: 'en-US',
  messages: {
    'zh-CN': zhCN,
    'en-US': enUS
  }
})

export default i18n
```

**语言切换组件**：
```vue
<template>
  <el-dropdown @command="switchLanguage">
    <span class="lang-switch">
      <el-icon><Globe /></el-icon>
      {{ currentLangLabel }}
    </span>
    <template #dropdown>
      <el-dropdown-menu>
        <el-dropdown-item command="en-US">English</el-dropdown-item>
        <el-dropdown-item command="zh-CN">中文</el-dropdown-item>
      </el-dropdown-menu>
    </template>
  </el-dropdown>
</template>

<script setup>
import { useI18n } from 'vue-i18n'
import { switchLangApi } from '@/api/system'

const { locale } = useI18n()
const currentLangLabel = computed(() =>
  locale.value === 'zh-CN' ? '中文' : 'English')

const switchLanguage = async (lang) => {
  locale.value = lang
  localStorage.setItem('lang', lang)
  await switchLangApi({ lang })
  // 设置axios默认请求头
  axios.defaults.headers['Accept-Language'] = lang
}
</script>
```

### 7.4 日期与数字格式化

```javascript
// 日期格式化跟随语言
const dateFormat = computed(() => {
  return locale.value === 'zh-CN'
    ? 'YYYY-MM-DD HH:mm:ss'
    : 'MM/DD/YYYY HH:mm:ss'
})

// 数字格式化
const numberFormat = computed(() => {
  return locale.value === 'zh-CN'
    ? { decimal: '.', thousands: ',' }
    : { decimal: '.', thousands: ',' }
})
```

---

## 8. API接口汇总

### 8.1 基础版API清单

| 模块 | 方法 | API路径 | 说明 |
|------|------|---------|------|
| 认证 | POST | /api/v1/auth/login | 登录 |
| 认证 | POST | /api/v1/auth/refresh | 刷新Token |
| 车间 | CRUD | /api/v1/workshops | 车间管理 |
| 产线 | CRUD | /api/v1/production-lines | 产线管理 |
| 产线 | PUT | /api/v1/production-lines/{id}/iot-config | IOT配置 |
| 设备 | CRUD | /api/v1/equipments | 设备管理 |
| 设备 | PATCH | /api/v1/equipments/{id}/status | 设备状态 |
| 班次 | CRUD | /api/v1/shifts | 班次管理 |
| 员工 | CRUD | /api/v1/employees | 员工管理 |
| 物料 | CRUD | /api/v1/materials | 物料管理 |
| 订单 | CRUD | /api/v1/production-orders | 订单管理 |
| 订单 | POST | /api/v1/production-orders/{id}/release | 下发订单 |
| 订单 | POST | /api/v1/production-orders/{id}/close | 关闭订单 |
| 工单 | CRUD | /api/v1/work-orders | 工单管理 |
| 工单 | POST | /api/v1/work-orders/{id}/dispatch | 派工 |
| 工单 | POST | /api/v1/work-orders/{id}/start | 开始生产 |
| 工单 | POST | /api/v1/work-orders/{id}/report | 报工 |
| 工单 | POST | /api/v1/work-orders/{id}/pause | 暂停 |
| 工单 | POST | /api/v1/work-orders/{id}/resume | 恢复 |
| 工单 | POST | /api/v1/work-orders/{id}/complete | 完工 |
| 工单 | POST | /api/v1/work-orders/{id}/close | 关闭工单 |
| IOT | POST | /api/v1/iot/data/push | IOT数据推送 |
| IOT | POST | /api/v1/iot/data/batch-push | 批量推送 |
| 数据 | GET | /api/v1/data/length | 计米数据 |
| 数据 | GET | /api/v1/data/weight | 称重数据 |
| 质检 | GET/POST | /api/v1/quality-checks | 质检记录 |
| 质检 | GET | /api/v1/quality-checks/{id} | 质检详情 |
| 异常 | GET/POST | /api/v1/exceptions | 异常记录 |
| 异常 | GET | /api/v1/exceptions/{id} | 异常详情 |
| 异常 | POST | /api/v1/exceptions/{id}/assign | 分配处理人 |
| 异常 | POST | /api/v1/exceptions/{id}/handle | 处理异常 |
| 异常 | POST | /api/v1/exceptions/{id}/close | 关闭异常 |
| 看板 | GET | /api/v1/dashboard/production | 生产看板 |
| 看板 | GET | /api/v1/dashboard/workshop | 车间总览 |
| 报表 | GET | /api/v1/reports/daily-output | 日产量 |
| 报表 | GET | /api/v1/reports/exception-statistics | 异常统计 |
| 报表 | GET | /api/v1/reports/daily-output/export | 导出日产量 |
| 报表 | GET | /api/v1/reports/exception-statistics/export | 导出异常统计 |
| 系统 | GET/PUT | /api/v1/system/iot-config | IOT配置 |
| 系统 | POST | /api/v1/system/iot-config/test | 测试IOT连接 |
| i18n | GET | /api/v1/system/lang/{lang} | 获取语言包 |
| i18n | PUT | /api/v1/system/lang/switch | 切换语言 |
| i18n | GET | /api/v1/system/dict/{dictType} | 数据字典 |

### 8.2 🆕 V1.1 新增API接口

#### 8.2.1 称重管理API

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 创建称重记录 | POST | /api/v1/weighing-records | 创建称重记录并计算节约率 |
| 查询称重记录 | GET | /api/v1/weighing-records | 分页查询称重记录 |
| 称重记录详情 | GET | /api/v1/weighing-records/{id} | 获取称重记录详情 |
| 工单称重记录 | GET | /api/v1/weighing-records/work-order/{workOrderId} | 查询某工单的所有称重记录 |
| 称重统计 | GET | /api/v1/weighing-records/statistics | 称重统计(按产线/日期) |
| 节约率分析 | GET | /api/v1/weighing-records/saving-analysis | 节约率趋势分析 |

**创建称重记录示例**:

```json
POST /api/v1/weighing-records
{
  "workOrderId": 123,
  "workOrderCode": "WO20260210001",
  "frameNumber": "FRAME-001",
  "quantity": 50,
  "grossWeight": 67.500,
  "weighingTime": "2026-02-10T14:30:00"
}

Response 200 OK:
{
  "code": 200,
  "message": "称重记录创建成功",
  "data": {
    "id": 1001,
    "weighingCode": "WR20260210001",
    "netWeight": 62.500,
    "frameWeight": 5.000,
    "standardMweight": 1.250,
    "actualMweight": 1.250,
    "savingRate": 0.00,
    "weightCondition": 1,
    "conditionText": "正常节约"
  }
}
```

#### 8.2.2 装框配置API

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 创建装框配置 | POST | /api/v1/frame-configs | 创建装框配置 |
| 更新装框配置 | PUT | /api/v1/frame-configs/{id} | 更新装框配置 |
| 删除装框配置 | DELETE | /api/v1/frame-configs/{id} | 删除装框配置 |
| 查询装框配置 | GET | /api/v1/frame-configs | 分页查询 |
| 装框配置详情 | GET | /api/v1/frame-configs/{id} | 获取详情 |
| 按框号查询 | GET | /api/v1/frame-configs/by-number/{frameNumber} | 根据框号查询 |
| 可用框列表 | GET | /api/v1/frame-configs/available | 查询可用框列表 |
| 更新框状态 | PATCH | /api/v1/frame-configs/{id}/status | 更新框状态 |
| 框使用统计 | GET | /api/v1/frame-configs/usage-statistics | 框使用统计 |

#### 8.2.3 采集点配置API

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 创建采集点 | POST | /api/v1/collection-points | 创建采集点 |
| 更新采集点 | PUT | /api/v1/collection-points/{id} | 更新采集点 |
| 删除采集点 | DELETE | /api/v1/collection-points/{id} | 删除采集点 |
| 查询采集点 | GET | /api/v1/collection-points | 分页查询 |
| 采集点详情 | GET | /api/v1/collection-points/{id} | 获取详情 |
| 按数据类型查询 | GET | /api/v1/collection-points/by-type/{dataType} | 按数据类型查询 |
| 创建采集点模板 | POST | /api/v1/collection-point-templates | 创建模板 |
| 查询模板列表 | GET | /api/v1/collection-point-templates | 查询模板 |
| 应用模板到设备 | POST | /api/v1/collection-point-templates/{id}/apply | 应用模板 |
| 设备采集点关联 | POST | /api/v1/equipment-points | 创建设备采集点关联 |
| 设备采集点列表 | GET | /api/v1/equipment-points/equipment/{equipmentId} | 查询设备的所有采集点 |

#### 8.2.4 报警管理API

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 创建报警规则 | POST | /api/v1/alarm-rules | 创建报警规则 |
| 更新报警规则 | PUT | /api/v1/alarm-rules/{id} | 更新报警规则 |
| 删除报警规则 | DELETE | /api/v1/alarm-rules/{id} | 删除报警规则 |
| 查询报警规则 | GET | /api/v1/alarm-rules | 分页查询 |
| 报警规则详情 | GET | /api/v1/alarm-rules/{id} | 获取详情 |
| 启用/禁用规则 | PATCH | /api/v1/alarm-rules/{id}/status | 启用或禁用 |
| 查询报警记录 | GET | /api/v1/alarm-records | 分页查询报警记录 |
| 报警记录详情 | GET | /api/v1/alarm-records/{id} | 获取详情 |
| 确认报警 | POST | /api/v1/alarm-records/{id}/acknowledge | 确认报警 |
| 处理报警 | POST | /api/v1/alarm-records/{id}/handle | 处理报警 |
| 关闭报警 | POST | /api/v1/alarm-records/{id}/close | 关闭报警 |
| 活动报警列表 | GET | /api/v1/alarm-records/active | 查询活动报警 |
| 未处理报警 | GET | /api/v1/alarm-records/unhandled | 查询未处理报警 |
| 报警统计 | GET | /api/v1/alarm-records/statistics | 报警统计分析 |

**处理报警示例**:

```json
POST /api/v1/alarm-records/1001/handle
{
  "handleMethod": "调整温度设定值",
  "handleResult": "温度已恢复正常范围,继续监控",
  "remark": "检查发现加热器老化,已更换"
}

Response 200 OK:
{
  "code": 200,
  "message": "报警处理成功",
  "data": {
    "id": 1001,
    "alarmStatus": "HANDLED",
    "handlerName": "张三",
    "handleTime": "2026-02-10T15:30:00"
  }
}
```

#### 8.2.5 物料增强API (扩展现有接口)

**物料查询增加过滤条件**:

```
GET /api/v1/materials?productSeries=PE_PIPE
GET /api/v1/materials?hasTolerance=true  (查询已配置公差的物料)
```

**响应数据增加V1.1字段**:

```json
{
  "id": 1,
  "materialCode": "MAT-PE-DN110",
  "materialName": "PE给水管 DN110 SDR11",
  "productSeries": "PE_PIPE",
  "standardMeterWeight": 1.250,
  "upperLimit": 1.280,
  "lowerLimit": 1.220,
  "packingWeight": 0.015,
  "materialBroadCode": "PIPE",
  "materialBroad": "管材",
  "erpCode": "ERP-MAT-001",
  "erpSyncTime": "2026-02-10T10:00:00"
}
```

---

### 8.3 基础版不包含的API（高级版专有）

| 模块 | API | 说明 |
|------|-----|------|
| 模具 | /api/v1/molds | 模具CRUD |
| 换模 | /api/v1/mold-changes | 换模记录 |
| 废料 | /api/v1/waste-records | 废料分类记录 |
| 停机 | /api/v1/downtimes | 停机分类管理 |
| 报表 | /api/v1/reports/waste-statistics | 废料率报表 |
| 报表 | /api/v1/reports/oee | OEE报表 |
| 报表 | /api/v1/reports/equipment-utilization | 设备利用率 |

---

## 9. 🆕 V1.1 报警状态机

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
                    │ acknowledge (确认报警)
                    ↓
            ┌──────────────┐
            │ ACKNOWLEDGED │
            │   (已确认)    │
            └──────────────┘
                    │ handle (处理报警)
                    ↓
            ┌──────────────┐
            │   HANDLED    │
            │   (已处理)    │
            └──────────────┘
                    │ 参数恢复正常
                    ↓
            ┌──────────────┐
            │  RESOLVED    │
            │   (已恢复)    │
            └──────────────┘
                    │ close (关闭)
                    ↓
            ┌──────────────┐
            │   CLOSED     │
            │   (已关闭)    │
            └──────────────┘
```

### 9.3 报警状态流转规则

```python
# 允许的状态流转
ALLOWED_TRANSITIONS = {
    'ACTIVE': ['ACKNOWLEDGED', 'CLOSED'],  # 可确认或直接关闭
    'ACKNOWLEDGED': ['HANDLED', 'CLOSED'],  # 可处理或关闭
    'HANDLED': ['RESOLVED', 'CLOSED'],      # 可恢复或关闭
    'RESOLVED': ['CLOSED'],                 # 只能关闭
    'CLOSED': []                            # 终态
}
```

---

## 10. 总结

本文档详细设计了海外挤出MES系统**基础版**的API接口和状态机，主要内容包括：

### V1.0 核心内容

1. **API设计规范**：RESTful风格、统一响应格式、JWT认证鉴权机制
2. **核心API接口**：涵盖基础数据、订单管理、工单管理、IOT数据采集、质检、异常管理、看板和报表等模块
3. **状态机设计**：生产订单（5个状态）、生产工单（6个状态，无SETUP）、异常（4个状态）的完整状态定义和流转规则
4. **安全设计**：IOT接口签名验证、API限流控制
5. **多语言设计**：Accept-Language处理、后端消息国际化、前端vue-i18n集成、语言切换API
6. **Swagger文档**：接口文档自动生成配置

### 🆕 V1.1 增强内容

1. **称重管理API**：6个接口，支持米重节约率分析和统计
2. **装框配置API**：9个接口，支持框资产管理和使用追踪
3. **采集点配置API**：11个接口，支持模板化配置和设备关联
4. **报警管理API**：14个接口，支持规则配置、报警处理和统计分析
5. **报警状态机**：新增报警记录5状态流转(ACTIVE→ACKNOWLEDGED→HANDLED→RESOLVED→CLOSED)
6. **物料API增强**：响应数据增加9个V1.1新增字段

**设计原则**：
- **简化但完整**：覆盖核心生产执行流程，V1.1增加精细化管理能力
- **开箱即用**：最少配置即可运行
- **多语言原生支持**：中英文切换无缝体验
- **可升级**：预留升级到高级版的扩展能力
- **数据驱动**：V1.1通过米重分析、报警管理提升数据价值

---

> **文档版本**：V1.3 | **最后更新**：2026-02-11 | **适用范围**：海外挤出MES系统基础版（Standard Edition）
> **V1.2变更**：新增第5章「全局异常处理架构」，包含GlobalExceptionHandler、AsyncExceptionLogService、异常日志表设计
> **V1.3变更**：基础数据管理新增客户管理API（§2.1.7），生产订单创建API改用customerId关联客户
