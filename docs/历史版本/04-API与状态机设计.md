# 海外挤出MES系统API与状态机设计

## 1. API设计规范

### 1.1 RESTful API设计原则

#### 1.1.1 URL设计规范
- **基础路径**：`/api/v1/`
- **资源命名**：使用名词复数形式
- **层级关系**：不超过3层
- **参数传递**：查询参数用于过滤，路径参数用于资源定位

示例：
```
GET    /api/v1/orders                    # 获取订单列表
GET    /api/v1/orders/{id}               # 获取订单详情
POST   /api/v1/orders                    # 创建订单
PUT    /api/v1/orders/{id}               # 更新订单
DELETE /api/v1/orders/{id}               # 删除订单
POST   /api/v1/orders/{id}/release       # 下发订单
GET    /api/v1/orders/{id}/workorders    # 获取订单的工单列表
```

#### 1.1.2 HTTP方法规范
- **GET**：查询资源
- **POST**：创建资源或执行操作
- **PUT**：更新资源(全量)
- **PATCH**：更新资源(部分)
- **DELETE**：删除资源

#### 1.1.3 状态码规范
- **200 OK**：请求成功
- **201 Created**：创建成功
- **204 No Content**：删除成功
- **400 Bad Request**：请求参数错误
- **401 Unauthorized**：未认证
- **403 Forbidden**：无权限
- **404 Not Found**：资源不存在
- **500 Internal Server Error**：服务器错误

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
    "records": [
      // 数据列表
    ],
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
  "msg": "参数校验失败",
  "data": null
}
```

### 1.2 认证与鉴权

#### 1.2.1 JWT Token认证
```
Authorization: Bearer {token}
```

#### 1.2.2 Token刷新机制
```
POST /api/v1/auth/refresh
{
  "refreshToken": "xxx"
}
```

## 2. 核心API接口设计

### 2.1 基础数据API

#### 2.1.1 车间管理API

**获取车间列表**
```
GET /api/v1/workshops
参数：
  - name: 车间名称(模糊查询)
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
        "workshopCode": "WS001",
        "workshopName": "挤出车间1",
        "workshopType": "EXTRUSION",
        "area": 1000.00,
        "manager": "张三",
        "phone": "13800138000",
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
  "workshopName": "挤出车间1",
  "workshopType": "EXTRUSION",
  "area": 1000.00,
  "manager": "张三",
  "phone": "13800138000",
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "创建成功",
  "data": {
    "id": 1
  }
}
```

#### 2.1.2 生产线管理API

**获取生产线列表**
```
GET /api/v1/production-lines
参数：
  - workshopId: 车间ID
  - lineName: 生产线名称
  - status: 状态
  - pageNum: 页码
  - pageSize: 每页数量
```

**创建生产线**
```
POST /api/v1/production-lines
请求体：
{
  "lineCode": "LINE001",
  "lineName": "挤出线1",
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
  - equipmentType: 设备类型
  - status: 状态
```

**创建设备**
```
POST /api/v1/equipments
请求体：
{
  "equipmentCode": "EQ001",
  "equipmentName": "计米器1",
  "lineId": 1,
  "equipmentType": "METER",
  "equipmentModel": "JM-100",
  "manufacturer": "联塑",
  "iotDeviceId": "IOT_METER_001",
  "iotEnable": 1
}
```

**更新设备状态**
```
PATCH /api/v1/equipments/{id}/status
请求体：
{
  "status": 1  // 0-停用, 1-正常, 2-维修
}
```

### 2.2 订单管理API

#### 2.2.1 生产订单API

**创建生产订单**
```
POST /api/v1/production-orders
请求体：
{
  "orderName": "客户A订单",
  "orderType": "NORMAL",
  "customerName": "客户A",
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
  "msg": "创建成功",
  "data": {
    "id": 1,
    "orderCode": "PO20260209001"
  }
}
```

**获取订单列表**
```
GET /api/v1/production-orders
参数：
  - orderCode: 订单编码
  - status: 订单状态
  - materialId: 产品ID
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
        "orderCode": "PO20260209001",
        "orderName": "客户A订单",
        "materialName": "PE管",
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
    "orderCode": "PO20260209001",
    "orderName": "客户A订单",
    "orderType": "NORMAL",
    "customerName": "客户A",
    "materialId": 1,
    "materialCode": "MAT001",
    "materialName": "PE管",
    "specification": "DN110",
    "planQuantity": 1000,
    "completedQuantity": 500,
    "planStartDate": "2026-02-10",
    "planEndDate": "2026-02-15",
    "actualStartDate": "2026-02-10",
    "status": "IN_PROGRESS",
    "priority": 5,
    "remark": ""
  }
}
```

**下发订单**
```
POST /api/v1/production-orders/{id}/release
响应：
{
  "code": 200,
  "msg": "下发成功"
}
```

**关闭订单**
```
POST /api/v1/production-orders/{id}/close
请求体：
{
  "closeReason": "订单取消"
}
```

### 2.3 工单管理API

#### 2.3.1 工单CRUD API

**创建工单**
```
POST /api/v1/work-orders
请求体：
{
  "productionOrderId": 1,
  "materialId": 1,
  "planQuantity": 1000,
  "planLength": 5000.00,
  "workshopId": 1,
  "planStartTime": "2026-02-10 08:00:00",
  "planEndTime": "2026-02-10 20:00:00",
  "priority": 5,
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "创建成功",
  "data": {
    "id": 1,
    "workOrderCode": "WO20260209001"
  }
}
```

**获取工单列表**
```
GET /api/v1/work-orders
参数：
  - workOrderCode: 工单编码
  - productionOrderId: 生产订单ID
  - status: 工单状态
  - lineId: 生产线ID
  - operatorId: 操作员ID
  - startTime: 开始时间
  - endTime: 结束时间
  - pageNum: 页码
  - pageSize: 每页数量
```

**获取工单详情**
```
GET /api/v1/work-orders/{id}
响应：
{
  "code": 200,
  "data": {
    "id": 1,
    "workOrderCode": "WO20260209001",
    "productionOrderCode": "PO20260209001",
    "materialName": "PE管",
    "specification": "DN110",
    "planQuantity": 1000,
    "completedQuantity": 500,
    "qualifiedQuantity": 480,
    "defectiveQuantity": 20,
    "completionRate": 50.00,
    "qualifiedRate": 96.00,
    "status": "IN_PROGRESS",
    "lineId": 1,
    "lineName": "挤出线1",
    "operatorId": 1,
    "operatorName": "张三",
    "actualStartTime": "2026-02-10 08:05:00",
    "duration": 120  // 分钟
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
  "msg": "派工成功"
}
```

#### 2.3.3 工单执行API

**开始生产**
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
  "msg": "开始生产成功",
  "data": {
    "reportId": 1
  }
}
```

**生产报工**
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
  "msg": "报工成功",
  "data": {
    "reportId": 2,
    "cumulativeQuantity": 600,
    "completionRate": 60.00
  }
}
```

**暂停生产**
```
POST /api/v1/work-orders/{id}/pause
请求体：
{
  "pauseReason": "设备故障",
  "operatorId": 1
}
```

**恢复生产**
```
POST /api/v1/work-orders/{id}/resume
请求体：
{
  "operatorId": 1,
  "remark": "故障已修复"
}
```

**完工报工**
```
POST /api/v1/work-orders/{id}/complete
请求体：
{
  "finalQuantity": 1000,
  "finalLength": 5000.00,
  "finalWeight": 1500.5,
  "qualifiedQuantity": 960,
  "defectiveQuantity": 40,
  "operatorId": 1,
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "完工成功"
}
```

**关闭工单**
```
POST /api/v1/work-orders/{id}/close
请求体：
{
  "closeReason": "工单取消"
}
```

### 2.3.4 换模/换型API

**创建换模记录**
```
POST /api/v1/mold-changes
请求体：
{
  "lineId": 1,
  "workOrderId": 2,
  "oldMoldId": 1,
  "newMoldId": 3,
  "changeReason": "PRODUCT_CHANGE",
  "operatorId": 1
}
响应：
{
  "code": 200,
  "msg": "换模记录创建成功",
  "data": {
    "id": 1,
    "changeCode": "MC20260209001"
  }
}
```

**换模完成/进入调试**
```
POST /api/v1/mold-changes/{id}/setup
响应：
{
  "code": 200,
  "msg": "已进入调试阶段"
}
```

**调试完成**
```
POST /api/v1/mold-changes/{id}/complete
请求体：
{
  "wasteWeight": 15.5
}
响应：
{
  "code": 200,
  "msg": "换模完成"
}
```

**获取换模记录列表**
```
GET /api/v1/mold-changes
参数：
  - lineId: 产线ID
  - moldId: 模具ID
  - startTime: 开始时间
  - endTime: 结束时间
```

### 2.3.5 废料管理API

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
  "wasteReason": "开机调试废料",
  "moldChangeId": 1,
  "operatorId": 1
}
响应：
{
  "code": 200,
  "msg": "废料记录成功"
}
```

**查询废料记录**
```
GET /api/v1/waste-records
参数：
  - workOrderId: 工单ID
  - lineId: 产线ID
  - wasteType: 废料类型
  - startTime: 开始时间
  - endTime: 结束时间
```

**废料统计报表**
```
GET /api/v1/reports/waste-statistics
参数：
  - startDate: 开始日期
  - endDate: 结束日期
  - lineId: 产线ID
响应：
{
  "code": 200,
  "data": {
    "totalWasteWeight": 250.5,
    "totalOutputWeight": 15000.0,
    "wasteRate": 1.67,
    "byType": [
      { "wasteType": "STARTUP", "weight": 100.0, "count": 10 },
      { "wasteType": "PROCESS", "weight": 80.5, "count": 25 },
      { "wasteType": "SHUTDOWN", "weight": 50.0, "count": 8 },
      { "wasteType": "QUALITY", "weight": 20.0, "count": 5 }
    ]
  }
}
```

### 2.3.6 停机管理API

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
  "description": "牵引机异常停止"
}
```

**结束停机**
```
POST /api/v1/downtimes/{id}/end
响应：
{
  "code": 200,
  "msg": "停机已结束",
  "data": {
    "duration": 45
  }
}
```

**查询停机记录**
```
GET /api/v1/downtimes
参数：
  - lineId: 产线ID
  - downtimeType: 停机类型(PLANNED/UNPLANNED)
  - downtimeReason: 停机原因
  - startTime: 开始时间
  - endTime: 结束时间
```

### 2.3.7 模具管理API

**获取模具列表**
```
GET /api/v1/molds
参数：
  - moldCode: 模具编码
  - status: 模具状态
  - lineId: 所在产线ID
```

**创建模具**
```
POST /api/v1/molds
请求体：
{
  "moldCode": "MOLD001",
  "moldName": "DN110口模",
  "moldType": "口模",
  "applicableDiaMin": 100,
  "applicableDiaMax": 120,
  "materialId": 1
}
```

**更新模具状态**
```
PATCH /api/v1/molds/{id}/status
请求体：
{
  "status": "REPAIR"
}
```

### 2.4 数据采集API

#### 2.4.1 IOT数据接收API

**接收IOT推送数据**
```
POST /api/v1/iot/data/push
请求头：
  X-IOT-Sign: 签名
  X-IOT-Timestamp: 时间戳
请求体：
{
  "deviceId": "IOT_METER_001",
  "deviceType": "METER",
  "dataType": "LENGTH",
  "value": 100.5,
  "unit": "m",
  "workOrderCode": "WO20260209001",
  "timestamp": "2026-02-09T10:30:00"
}
响应：
{
  "code": 200,
  "msg": "数据接收成功",
  "data": {
    "dataId": 1
  }
}
```

**批量接收IOT数据**
```
POST /api/v1/iot/data/batch-push
请求体：
{
  "dataList": [
    {
      "deviceId": "IOT_METER_001",
      "dataType": "LENGTH",
      "value": 100.5,
      "timestamp": "2026-02-09T10:30:00"
    },
    {
      "deviceId": "IOT_SCALE_001",
      "dataType": "WEIGHT",
      "value": 15.8,
      "timestamp": "2026-02-09T10:30:05"
    }
  ]
}
```

#### 2.4.2 数据查询API

**查询计米数据**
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
        "workOrderCode": "WO20260209001",
        "equipmentCode": "EQ001",
        "lengthValue": 100.5,
        "cumulativeLength": 5000.0,
        "dataSource": "IOT",
        "collectTime": "2026-02-09 10:30:00"
      }
    ],
    "total": 1
  }
}
```

**查询称重数据**
```
GET /api/v1/data/weight
参数：
  - workOrderId: 工单ID
  - equipmentId: 设备ID
  - startTime: 开始时间
  - endTime: 结束时间
```

**查询IOT原始数据**
```
GET /api/v1/iot/data
参数：
  - equipmentId: 设备ID
  - dataType: 数据类型
  - processStatus: 处理状态
  - startTime: 开始时间
  - endTime: 结束时间
```

### 2.5 质量管理API

#### 2.5.1 质检记录API

**创建质检记录**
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
      "checkItem": "外观检查",
      "checkStandard": "表面光滑无划痕",
      "checkValue": "合格",
      "checkResult": "QUALIFIED"
    },
    {
      "checkItem": "尺寸检查",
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
  "msg": "质检记录创建成功",
  "data": {
    "id": 1,
    "checkCode": "QC20260209001"
  }
}
```

**获取质检记录列表**
```
GET /api/v1/quality-checks
参数：
  - workOrderId: 工单ID
  - checkType: 质检类型
  - checkResult: 质检结果
  - startTime: 开始时间
  - endTime: 结束时间
```

**获取质检详情**
```
GET /api/v1/quality-checks/{id}
响应：
{
  "code": 200,
  "data": {
    "id": 1,
    "checkCode": "QC20260209001",
    "workOrderCode": "WO20260209001",
    "materialName": "PE管",
    "checkType": "PATROL",
    "checkQuantity": 50,
    "qualifiedQuantity": 48,
    "defectiveQuantity": 2,
    "checkResult": "QUALIFIED",
    "inspectorName": "李四",
    "checkTime": "2026-02-09 14:00:00",
    "checkItems": [
      {
        "checkItem": "外观检查",
        "checkStandard": "表面光滑无划痕",
        "checkValue": "合格",
        "checkResult": "QUALIFIED"
      }
    ]
  }
}
```

### 2.6 异常管理API

#### 2.6.1 异常记录API

**创建异常**
```
POST /api/v1/exceptions
请求体：
{
  "exceptionType": "EQUIPMENT",
  "exceptionLevel": "HIGH",
  "exceptionTitle": "挤出机温度异常",
  "exceptionDesc": "挤出机温度超过设定值",
  "workOrderId": 1,
  "lineId": 1,
  "equipmentId": 1,
  "reporterId": 1,
  "remark": ""
}
响应：
{
  "code": 200,
  "msg": "异常上报成功",
  "data": {
    "id": 1,
    "exceptionCode": "EX20260209001"
  }
}
```

**获取异常列表**
```
GET /api/v1/exceptions
参数：
  - exceptionType: 异常类型
  - exceptionLevel: 异常级别
  - status: 异常状态
  - workOrderId: 工单ID
  - lineId: 生产线ID
  - startTime: 开始时间
  - endTime: 结束时间
```

**分配异常处理人**
```
POST /api/v1/exceptions/{id}/assign
请求体：
{
  "handlerId": 2,
  "remark": ""
}
```

**处理异常**
```
POST /api/v1/exceptions/{id}/handle
请求体：
{
  "handleResult": "已更换温控器，温度恢复正常",
  "handlerId": 2
}
响应：
{
  "code": 200,
  "msg": "异常处理成功"
}
```

**关闭异常**
```
POST /api/v1/exceptions/{id}/close
请求体：
{
  "closeReason": "异常已解决"
}
```

### 2.7 数据分析API

#### 2.7.1 看板数据API

**获取生产看板数据**
```
GET /api/v1/dashboard/production
参数：
  - lineId: 生产线ID
响应：
{
  "code": 200,
  "data": {
    "lineInfo": {
      "lineId": 1,
      "lineName": "挤出线1",
      "status": "RUNNING"
    },
    "currentWorkOrder": {
      "workOrderCode": "WO20260209001",
      "materialName": "PE管",
      "planQuantity": 1000,
      "completedQuantity": 500,
      "completionRate": 50.00
    },
    "shiftOutput": {
      "shiftName": "白班",
      "outputQuantity": 200,
      "outputLength": 1000.0
    },
    "dailyOutput": {
      "date": "2026-02-09",
      "outputQuantity": 500,
      "outputLength": 2500.0
    },
    "processParams": {
      "haulSpeed": 2.5,
      "screwSpeed": 35,
      "meltTemp": 195.0,
      "meltPressure": 18.5
    },
    "currentMold": {
      "moldCode": "MOLD001",
      "moldName": "DN110口模"
    },
    "todayWaste": {
      "totalWeight": 25.5,
      "wasteRate": 1.7
    },
    "equipments": [
      {
        "equipmentCode": "EQ001",
        "equipmentName": "计米器1",
        "status": "NORMAL"
      }
    ],
    "pendingExceptions": 2
  }
}
```

**获取车间总览**
```
GET /api/v1/dashboard/workshop
参数：
  - workshopId: 车间ID
响应：
{
  "code": 200,
  "data": {
    "totalLines": 5,
    "runningLines": 4,
    "stoppedLines": 1,
    "totalWorkOrders": 10,
    "inProgressWorkOrders": 4,
    "completedWorkOrders": 6,
    "todayOutput": {
      "quantity": 5000,
      "length": 25000.0,
      "weight": 7500.5
    },
    "qualifiedRate": 96.5,
    "pendingExceptions": 3
  }
}
```

#### 2.7.2 报表API

**日产量报表**
```
GET /api/v1/reports/daily-output
参数：
  - startDate: 开始日期
  - endDate: 结束日期
  - lineId: 生产线ID
  - materialId: 产品ID
响应：
{
  "code": 200,
  "data": [
    {
      "reportDate": "2026-02-09",
      "lineName": "挤出线1",
      "materialName": "PE管",
      "totalQuantity": 1000,
      "totalLength": 5000.0,
      "totalWeight": 1500.5,
      "qualifiedQuantity": 960,
      "defectiveQuantity": 40,
      "qualifiedRate": 96.0
    }
  ]
}
```

**设备利用率报表**
```
GET /api/v1/reports/equipment-utilization
参数：
  - startDate: 开始日期
  - endDate: 结束日期
  - lineId: 生产线ID
响应：
{
  "code": 200,
  "data": [
    {
      "lineName": "挤出线1",
      "totalMinutes": 14400,
      "actualMinutes": 12000,
      "utilization": 83.33
    }
  ]
}
```

**异常统计报表**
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
        "count": 10,
        "avgHandleTime": 120  // 分钟
      },
      {
        "exceptionType": "QUALITY",
        "count": 5,
        "avgHandleTime": 60
      }
    ],
    "byLevel": [
      {
        "exceptionLevel": "HIGH",
        "count": 8
      }
    ],
    "trend": [
      {
        "date": "2026-02-09",
        "count": 3
      }
    ]
  }
}
```

### 2.8 系统配置API

#### 2.8.1 IOT配置API

**获取IOT配置**
```
GET /api/v1/system/iot-config
响应：
{
  "code": 200,
  "data": {
    "id": 1,
    "configName": "联塑IOT平台",
    "platformType": "LIANSU",
    "apiUrl": "https://iot.liansu.com/api",
    "mqttBroker": "mqtt.liansu.com",
    "mqttPort": 1883,
    "enablePush": 1,
    "enablePull": 0,
    "pullInterval": 5,
    "status": 1
  }
}
```

**更新IOT配置**
```
PUT /api/v1/system/iot-config
请求体：
{
  "apiUrl": "https://iot.liansu.com/api",
  "apiKey": "xxx",
  "mqttBroker": "mqtt.liansu.com",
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
  "msg": "连接成功",
  "data": {
    "success": true,
    "message": "IOT平台连接正常",
    "latency": 50  // ms
  }
}
```

## 3. 状态机设计

### 3.1 生产订单状态机

#### 3.1.1 状态定义

```java
public enum OrderStatus {
    CREATED("已创建"),
    RELEASED("已下发"),
    IN_PROGRESS("生产中"),
    COMPLETED("已完成"),
    CLOSED("已关闭");
}
```

#### 3.1.2 状态流转图

```mermaid
stateDiagram-v2
    [*] --> CREATED: 创建订单
    CREATED --> RELEASED: 下发订单
    CREATED --> CLOSED: 关闭订单
    RELEASED --> IN_PROGRESS: 开始生产
    RELEASED --> CLOSED: 关闭订单
    IN_PROGRESS --> COMPLETED: 生产完成
    IN_PROGRESS --> CLOSED: 关闭订单
    COMPLETED --> CLOSED: 关闭订单
    CLOSED --> [*]
```

#### 3.1.3 状态流转规则

| 当前状态 | 允许流转的目标状态 | 触发条件 |
|---------|------------------|---------|
| CREATED | RELEASED, CLOSED | 下发/关闭操作 |
| RELEASED | IN_PROGRESS, CLOSED | 工单开始生产/关闭操作 |
| IN_PROGRESS | COMPLETED, CLOSED | 所有工单完成/关闭操作 |
| COMPLETED | CLOSED | 关闭操作 |

#### 3.1.4 状态流转代码实现

```java
@Service
public class ProductionOrderStateMachine {
    
    // 定义状态流转规则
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
                String.format("不允许从状态[%s]流转到状态[%s]", 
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
     * 状态流转前的业务逻辑
     */
    private void beforeTransition(ProductionOrder order, OrderStatus targetStatus) {
        switch (targetStatus) {
            case IN_PROGRESS:
                // 检查是否有工单开始生产
                Long inProgressCount = workOrderMapper.countByOrderAndStatus(
                    order.getId(), WorkOrderStatus.IN_PROGRESS);
                if (inProgressCount == 0) {
                    throw new BusinessException("没有生产中的工单");
                }
                break;
            case COMPLETED:
                // 检查是否达到计划数量
                if (order.getCompletedQuantity().compareTo(order.getPlanQuantity()) < 0) {
                    throw new BusinessException("未达到计划数量");
                }
                break;
        }
    }
    
    /**
     * 状态流转后的业务逻辑
     */
    private void afterTransition(ProductionOrder order, OrderStatus from, OrderStatus to) {
        switch (to) {
            case RELEASED:
                // 发送通知
                notificationService.sendOrderReleased(order);
                break;
            case COMPLETED:
                // 记录完成时间
                order.setActualEndDate(LocalDate.now());
                orderMapper.updateById(order);
                // 发送完成通知
                notificationService.sendOrderCompleted(order);
                break;
            case CLOSED:
                // 关闭所有未完成的工单
                workOrderService.closeByOrder(order.getId());
                break;
        }
    }
}
```

### 3.2 生产工单状态机

#### 3.2.1 状态定义

```java
public enum WorkOrderStatus {
    CREATED("已创建"),
    DISPATCHED("已派工"),
    SETUP("调试中"),       // 挤出特有：换模/开机调试阶段
    IN_PROGRESS("生产中"),
    PAUSED("已暂停"),
    COMPLETED("已完成"),
    CLOSED("已关闭");
}
```

#### 3.2.2 状态流转图

```mermaid
stateDiagram-v2
    [*] --> CREATED: 创建工单
    CREATED --> DISPATCHED: 派工
    CREATED --> CLOSED: 关闭
    DISPATCHED --> SETUP: 开始(需换模/调试)
    DISPATCHED --> IN_PROGRESS: 开始(无需换模)
    DISPATCHED --> CLOSED: 关闭
    SETUP --> IN_PROGRESS: 首检合格/调试完成
    SETUP --> CLOSED: 关闭
    IN_PROGRESS --> PAUSED: 暂停(停机)
    IN_PROGRESS --> COMPLETED: 完工
    IN_PROGRESS --> CLOSED: 关闭
    PAUSED --> IN_PROGRESS: 恢复
    PAUSED --> CLOSED: 关闭
    COMPLETED --> CLOSED: 关闭
    CLOSED --> [*]
```

**说明**：SETUP（调试中）是挤出生产特有的状态。当换模/换型后，产线需要经历开机调试阶段，此阶段产出为废料。首检合格后才进入正式生产IN_PROGRESS状态。

#### 3.2.3 状态流转规则

| 当前状态 | 允许流转的目标状态 | 触发条件 |
|---------|------------------|---------|
| CREATED | DISPATCHED, CLOSED | 派工/关闭操作 |
| DISPATCHED | SETUP, IN_PROGRESS, CLOSED | 需换模则进SETUP；无需换模则直接进IN_PROGRESS；可关闭 |
| SETUP | IN_PROGRESS, CLOSED | 首检合格/调试完成后转为正式生产；可关闭 |
| IN_PROGRESS | PAUSED, COMPLETED, CLOSED | 暂停(停机)/完工/关闭操作 |
| PAUSED | IN_PROGRESS, CLOSED | 恢复生产/关闭操作 |
| COMPLETED | CLOSED | 关闭操作 |

### 3.3 挤出产线运行状态机

#### 3.3.1 状态定义

```java
public enum LineRunStatus {
    IDLE("空闲"),        // 无工单，产线未运行
    SETUP("调试中"),     // 换模/开机调试阶段
    RUNNING("生产中"),   // 正常生产运行
    DOWN("停机");        // 停机状态（计划或非计划）
}
```

#### 3.3.2 状态流转图

```mermaid
stateDiagram-v2
    [*] --> IDLE: 初始状态
    IDLE --> SETUP: 开始换模/调试
    IDLE --> RUNNING: 直接开始生产(无需换模)
    SETUP --> RUNNING: 调试完成/首检合格
    SETUP --> DOWN: 调试中故障
    RUNNING --> DOWN: 停机(计划/非计划)
    RUNNING --> IDLE: 工单完成/无后续工单
    DOWN --> SETUP: 故障修复后重新调试
    DOWN --> RUNNING: 故障修复后恢复生产
    DOWN --> IDLE: 长时间停机
```

#### 3.3.3 状态流转规则

| 当前状态 | 允许流转的目标状态 | 触发条件 |
|---------|------------------|---------|
| IDLE | SETUP, RUNNING | 工单开始→需换模则SETUP，不需则直接RUNNING |
| SETUP | RUNNING, DOWN | 首检合格→RUNNING；故障→DOWN |
| RUNNING | DOWN, IDLE | 停机→DOWN；工单完工且无后续→IDLE |
| DOWN | SETUP, RUNNING, IDLE | 修复后按情况恢复 |

#### 3.2.4 状态流转代码实现

```java
@Service
public class WorkOrderStateMachine {
    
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
    
    @Transactional
    public void transition(Long workOrderId, WorkOrderStatus targetStatus, 
                          TransitionContext context) {
        WorkOrder workOrder = workOrderMapper.selectById(workOrderId);
        WorkOrderStatus currentStatus = workOrder.getStatus();
        
        // 校验状态流转
        if (!canTransition(currentStatus, targetStatus)) {
            throw new BusinessException(
                String.format("不允许从状态[%s]流转到状态[%s]", 
                    currentStatus, targetStatus));
        }
        
        // 执行状态流转前的业务逻辑
        beforeTransition(workOrder, targetStatus, context);
        
        // 更新状态和相关字段
        updateWorkOrderStatus(workOrder, targetStatus, context);
        
        // 记录状态变更
        logStateChange(workOrderId, currentStatus, targetStatus, context.getReason());
        
        // 执行状态流转后的业务逻辑
        afterTransition(workOrder, currentStatus, targetStatus, context);
    }
    
    private void beforeTransition(WorkOrder workOrder, WorkOrderStatus targetStatus, 
                                 TransitionContext context) {
        switch (targetStatus) {
            case DISPATCHED:
                // 校验派工信息
                if (context.getLineId() == null || context.getOperatorId() == null) {
                    throw new BusinessException("派工信息不完整");
                }
                break;
            case IN_PROGRESS:
                // 从DISPATCHED到IN_PROGRESS：校验派工信息
                if (WorkOrderStatus.DISPATCHED.equals(workOrder.getStatus())) {
                    if (workOrder.getLineId() == null) {
                        throw new BusinessException("工单未派工");
                    }
                }
                break;
            case COMPLETED:
                // 校验是否有产量
                if (workOrder.getCompletedQuantity().compareTo(BigDecimal.ZERO) <= 0) {
                    throw new BusinessException("未报工，无法完工");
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
                // 通知操作员
                notificationService.sendWorkOrderDispatched(workOrder);
                break;
            case IN_PROGRESS:
                // 更新订单状态为生产中
                updateProductionOrderStatus(workOrder.getProductionOrderId());
                break;
            case PAUSED:
                // 可能需要创建异常记录
                if (context.getCreateException()) {
                    createException(workOrder, context.getPauseReason());
                }
                break;
            case COMPLETED:
                // 更新订单完成情况
                updateProductionOrderProgress(workOrder.getProductionOrderId());
                // 通知相关人员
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
    private Boolean createException;
    private String pauseReason;
}
```

### 3.4 异常状态机

#### 3.3.1 状态定义

```java
public enum ExceptionStatus {
    PENDING("待处理"),
    PROCESSING("处理中"),
    RESOLVED("已解决"),
    CLOSED("已关闭");
}
```

#### 3.3.2 状态流转图

```mermaid
stateDiagram-v2
    [*] --> PENDING: 上报异常
    PENDING --> PROCESSING: 开始处理
    PENDING --> CLOSED: 直接关闭
    PROCESSING --> RESOLVED: 处理完成
    PROCESSING --> CLOSED: 关闭
    RESOLVED --> CLOSED: 确认关闭
    CLOSED --> [*]
```

#### 3.3.3 状态流转规则

| 当前状态 | 允许流转的目标状态 | 触发条件 |
|---------|------------------|---------|
| PENDING | PROCESSING, CLOSED | 分配处理人/直接关闭 |
| PROCESSING | RESOLVED, CLOSED | 处理完成/关闭 |
| RESOLVED | CLOSED | 确认关闭 |

## 4. API安全设计

### 4.1 接口签名验证

#### IOT数据推送签名验证

```java
@Component
public class IotSignatureValidator {
    
    @Value("${iot.api.secret}")
    private String apiSecret;
    
    /**
     * 验证IOT推送数据的签名
     */
    public boolean validateSignature(String body, String timestamp, String sign) {
        // 检查时间戳，防止重放攻击(5分钟内有效)
        long requestTime = Long.parseLong(timestamp);
        long currentTime = System.currentTimeMillis() / 1000;
        if (Math.abs(currentTime - requestTime) > 300) {
            return false;
        }
        
        // 计算签名: MD5(body + timestamp + secret)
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
        // 验证签名
        if (!signatureValidator.validateSignature(body, timestamp, sign)) {
            return Result.error(403, "签名验证失败");
        }
        
        // 处理数据
        // ...
        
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

@Aspect
@Component
public class RateLimitAspect {
    
    @Autowired
    private RedisRateLimiter rateLimiter;
    
    @Around("@annotation(rateLimit)")
    public Object around(ProceedingJoinPoint point, RateLimit rateLimit) throws Throwable {
        String key = rateLimit.key();
        boolean allowed = rateLimiter.tryAcquire(key);
        
        if (!allowed) {
            throw new BusinessException("请求过于频繁，请稍后再试");
        }
        
        return point.proceed();
    }
}

// 使用示例
@PostMapping("/report")
@RateLimit(key = "work-order:report")
public Result<?> report(@RequestBody WorkReportDTO dto) {
    // ...
}
```

## 5. API文档示例

### 5.1 Swagger配置

```java
@Configuration
@EnableSwagger2
public class SwaggerConfig {
    
    @Bean
    public Docket api() {
        return new Docket(DocumentationType.SWAGGER_2)
            .apiInfo(apiInfo())
            .select()
            .apis(RequestHandlerSelectors.basePackage("com.liansu.mes.controller"))
            .paths(PathSelectors.ant("/api/**"))
            .build()
            .securitySchemes(Collections.singletonList(securityScheme()))
            .securityContexts(Collections.singletonList(securityContext()));
    }
    
    private ApiInfo apiInfo() {
        return new ApiInfoBuilder()
            .title("海外挤出MES系统API文档")
            .description("面向海外市场的轻量级MES系统")
            .version("1.0.0")
            .build();
    }
    
    private SecurityScheme securityScheme() {
        return new ApiKey("JWT", "Authorization", "header");
    }
}
```

### 5.2 API注解示例

```java
@Api(tags = "工单管理")
@RestController
@RequestMapping("/api/v1/work-orders")
public class WorkOrderController {
    
    @ApiOperation("创建工单")
    @ApiImplicitParams({
        @ApiImplicitParam(name = "productionOrderId", value = "生产订单ID", required = true),
        @ApiImplicitParam(name = "planQuantity", value = "计划数量", required = true)
    })
    @PostMapping
    public Result<WorkOrderVO> create(@RequestBody @Validated WorkOrderDTO dto) {
        // ...
    }
    
    @ApiOperation("开始生产")
    @ApiParam(name = "id", value = "工单ID", required = true)
    @PostMapping("/{id}/start")
    public Result<?> start(@PathVariable Long id, 
                          @RequestBody WorkOrderStartDTO dto) {
        // ...
    }
}
```

## 6. 总结

本文档详细设计了海外挤出MES系统的API接口和状态机，主要内容包括：

1. **API设计规范**：RESTful风格、统一响应格式、认证鉴权机制
2. **核心API接口**：涵盖基础数据、订单管理、工单管理、数据采集、质量管理、异常管理、数据分析等模块
3. **状态机设计**：生产订单、生产工单、异常记录的状态定义和流转规则
4. **安全设计**：接口签名验证、限流控制
5. **API文档**：Swagger文档配置

该设计遵循简单易用的原则，提供清晰的API接口和严谨的状态流转逻辑，支持与联塑IOT系统的数据对接。
