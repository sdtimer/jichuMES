<template>
   <div class="app-container exception-page">
      <el-row :gutter="16" class="mb16">
         <el-col :span="6" v-for="item in kpiCards" :key="item.label">
            <div class="kpi-card" :class="{ active: queryParams.status === item.key }" @click="filterByStatus(item.key)">
               <div class="kpi-icon" :style="{ background: item.bg, color: item.color }">
                  <el-icon :size="20"><component :is="item.icon" /></el-icon>
               </div>
               <div class="kpi-info">
                  <div class="kpi-label">{{ item.label }}</div>
                  <div class="kpi-value">{{ item.count }}</div>
               </div>
            </div>
         </el-col>
      </el-row>
      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['mes:quality:exception:add']">上报异常</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['mes:quality:exception:export']">导出</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>
      <div class="filter-bar" v-show="showSearch">
         <span class="filter-label">筛选：</span>
         <el-input v-model="queryParams.exceptionCode" placeholder="异常编码" clearable style="width: 160px" @keyup.enter="handleQuery" />
         <el-input v-model="queryParams.title" placeholder="标题" clearable style="width: 160px" @keyup.enter="handleQuery" />
         <el-select v-model="queryParams.exceptionType" placeholder="异常类型" clearable style="width: 130px" @change="handleQuery">
            <el-option v-for="item in typeOptions" :key="item.value" :label="item.label" :value="item.value" />
         </el-select>
         <el-select v-model="queryParams.severity" placeholder="严重程度" clearable style="width: 120px" @change="handleQuery">
            <el-option v-for="item in severityOptions" :key="item.value" :label="item.label" :value="item.value" />
         </el-select>
         <el-select v-model="queryParams.status" placeholder="状态" clearable style="width: 110px" @change="handleQuery">
            <el-option v-for="item in statusOptions" :key="item.value" :label="item.label" :value="item.value" />
         </el-select>
         <el-button icon="Refresh" @click="resetQuery" style="margin-left:auto">重置</el-button>
      </div>
      <el-table v-loading="loading" :data="exceptionList" @row-click="handleRowClick">
         <el-table-column type="selection" width="50" align="center" />
         <el-table-column label="异常编码" align="center" prop="exceptionCode" min-width="140">
            <template #default="scope"><span class="code-text">{{ scope.row.exceptionCode }}</span></template>
         </el-table-column>
         <el-table-column label="标题" align="center" prop="title" min-width="180" show-overflow-tooltip />
         <el-table-column label="类型" align="center" prop="exceptionType" width="100">
            <template #default="scope">
               <el-tag :type="getTypeTag(scope.row.exceptionType)" size="small">{{ getTypeLabel(scope.row.exceptionType) }}</el-tag>
            </template>
         </el-table-column>
         <el-table-column label="严重程度" align="center" prop="severity" width="90">
            <template #default="scope">
               <el-tag :type="getSeverityTag(scope.row.severity)" size="small" effect="dark">{{ getSeverityLabel(scope.row.severity) }}</el-tag>
            </template>
         </el-table-column>
         <el-table-column label="工单编码" align="center" prop="woCode" min-width="130" />
         <el-table-column label="上报人" align="center" prop="reporterName" width="100" />
         <el-table-column label="状态" align="center" prop="status" width="100">
            <template #default="scope">
               <el-tag :type="getStatusTag(scope.row.status)" size="small" effect="dark">{{ getStatusText(scope.row.status) }}</el-tag>
            </template>
         </el-table-column>
         <el-table-column label="上报时间" align="center" prop="reportTime" width="160">
            <template #default="scope"><span>{{ parseTime(scope.row.reportTime) }}</span></template>
         </el-table-column>
         <el-table-column label="操作" width="220" align="center">
            <template #default="scope">
               <el-button link type="success" @click.stop="handleAssign(scope.row)" v-if="scope.row.status === 'REPORTED'" v-hasPermi="['mes:quality:exception:edit']">分配</el-button>
               <el-button link type="primary" @click.stop="handleHandle(scope.row)" v-if="scope.row.status === 'ASSIGNED' || scope.row.status === 'HANDLING'" v-hasPermi="['mes:quality:exception:edit']">处理</el-button>
               <el-button link type="success" @click.stop="handleClose(scope.row)" v-if="scope.row.status === 'HANDLING'" v-hasPermi="['mes:quality:exception:edit']">关闭</el-button>
               <el-button link type="danger" @click.stop="handleDelete(scope.row)" v-if="scope.row.status === 'REPORTED'" v-hasPermi="['mes:quality:exception:remove']">删除</el-button>
               <el-button link type="primary" icon="View" @click.stop="handleDetail(scope.row)">详情</el-button>
            </template>
         </el-table-column>
      </el-table>
      <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

      <el-drawer v-model="drawerVisible" title="异常详情" size="520px">
         <template v-if="detailData">
            <div class="detail-section">
               <div class="detail-title">基本信息</div>
               <el-descriptions :column="2" border size="small">
                  <el-descriptions-item label="异常编码">{{ detailData.exceptionCode }}</el-descriptions-item>
                  <el-descriptions-item label="标题">{{ detailData.title }}</el-descriptions-item>
                  <el-descriptions-item label="类型"><el-tag :type="getTypeTag(detailData.exceptionType)" size="small">{{ getTypeLabel(detailData.exceptionType) }}</el-tag></el-descriptions-item>
                  <el-descriptions-item label="严重程度"><el-tag :type="getSeverityTag(detailData.severity)" size="small" effect="dark">{{ getSeverityLabel(detailData.severity) }}</el-tag></el-descriptions-item>
                  <el-descriptions-item label="工单编码">{{ detailData.woCode || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="产线">{{ detailData.lineName || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="上报人">{{ detailData.reporterName }}</el-descriptions-item>
                  <el-descriptions-item label="状态"><el-tag :type="getStatusTag(detailData.status)" size="small" effect="dark">{{ getStatusText(detailData.status) }}</el-tag></el-descriptions-item>
               </el-descriptions>
            </div>
            <div class="detail-section">
               <div class="detail-title">处理流程</div>
               <el-timeline>
                  <el-timeline-item type="primary" timestamp="上报">{{ detailData.reporterName }} 于 {{ parseTime(detailData.reportTime) }} 上报</el-timeline-item>
                  <el-timeline-item :type="detailData.assigneeName ? 'primary' : 'info'" timestamp="分配">
                     <span v-if="detailData.assigneeName">{{ detailData.assigneeName }} 于 {{ parseTime(detailData.assignTime) }} 被分配</span>
                     <span v-else style="color:#94A3B8">待分配</span>
                  </el-timeline-item>
                  <el-timeline-item :type="detailData.handleResult ? 'warning' : 'info'" timestamp="处理">
                     <span v-if="detailData.handleResult">{{ detailData.handleResult }}</span>
                     <span v-else style="color:#94A3B8">待处理</span>
                  </el-timeline-item>
                  <el-timeline-item :type="detailData.status === 'CLOSED' ? 'success' : 'info'" timestamp="关闭">
                     <span v-if="detailData.status === 'CLOSED'">已于 {{ parseTime(detailData.closeTime) }} 关闭</span>
                     <span v-else style="color:#94A3B8">未关闭</span>
                  </el-timeline-item>
               </el-timeline>
            </div>
            <div class="detail-section" v-if="detailData.description">
               <div class="detail-title">描述</div>
               <div class="remark-text">{{ detailData.description }}</div>
            </div>
         </template>
      </el-drawer>

      <el-dialog title="上报异常" v-model="open" width="680px" append-to-body>
         <el-form ref="exceptionRef" :model="form" :rules="rules" label-width="100px">
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="异常类型" prop="exceptionType">
                     <el-select v-model="form.exceptionType" placeholder="选择类型" style="width: 100%">
                        <el-option v-for="item in typeOptions" :key="item.value" :label="item.label" :value="item.value" />
                     </el-select>
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="严重程度" prop="severity">
                     <el-select v-model="form.severity" placeholder="选择级别" style="width: 100%">
                        <el-option v-for="item in severityOptions" :key="item.value" :label="item.label" :value="item.value" />
                     </el-select>
                  </el-form-item>
               </el-col>
            </el-row>
            <el-form-item label="异常标题" prop="title">
               <el-input v-model="form.title" placeholder="请输入异常标题" />
            </el-form-item>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="关联工单">
                     <el-select v-model="form.woId" placeholder="选择工单" filterable clearable style="width: 100%">
                        <el-option v-for="item in woOptions" :key="item.id" :label="item.woCode" :value="item.id" />
                     </el-select>
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="产线">
                     <el-select v-model="form.lineId" placeholder="选择产线" filterable clearable style="width: 100%">
                        <el-option v-for="item in lineOptions" :key="item.id" :label="item.lineName" :value="item.id" />
                     </el-select>
                  </el-form-item>
               </el-col>
            </el-row>
            <el-form-item label="描述">
               <el-input v-model="form.description" type="textarea" :rows="4" placeholder="请输入异常详细描述" />
            </el-form-item>
         </el-form>
         <template #footer>
            <el-button type="primary" @click="submitForm">提 交</el-button>
            <el-button @click="open = false">取 消</el-button>
         </template>
      </el-dialog>

      <el-dialog title="分配处理人" v-model="assignOpen" width="400px" append-to-body>
         <el-form ref="assignRef" :model="assignForm" :rules="assignRules" label-width="100px">
            <el-form-item label="处理人" prop="assigneeId">
               <el-select v-model="assignForm.assigneeId" placeholder="选择处理人" filterable style="width: 100%" @change="onAssigneeChange">
                  <el-option v-for="item in userOptions" :key="item.userId" :label="item.nickName || item.userName" :value="item.userId" />
               </el-select>
            </el-form-item>
         </el-form>
         <template #footer>
            <el-button type="primary" @click="submitAssign">确 定</el-button>
            <el-button @click="assignOpen = false">取 消</el-button>
         </template>
      </el-dialog>

      <el-dialog title="处理异常" v-model="handleOpen" width="500px" append-to-body>
         <el-form ref="handleRef" :model="handleForm" :rules="handleRules" label-width="100px">
            <el-form-item label="处理结果" prop="handleResult">
               <el-input v-model="handleForm.handleResult" type="textarea" :rows="4" placeholder="请输入处理结果描述" />
            </el-form-item>
         </el-form>
         <template #footer>
            <el-button type="primary" @click="submitHandle">提 交</el-button>
            <el-button @click="handleOpen = false">取 消</el-button>
         </template>
      </el-dialog>
   </div>
</template>

<script setup name="QualityException">
import { listException, getException, addException, delException, assignException, handleException, closeException } from "@/api/mes/quality/exception"
import { listWorkOrder } from "@/api/mes/production/workorder"
import { listLine } from "@/api/mes/basedata/line"
import { listUser } from "@/api/system/user"

const { proxy } = getCurrentInstance()
const exceptionList = ref([])
const open = ref(false)
const assignOpen = ref(false)
const handleOpen = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const total = ref(0)
const woOptions = ref([])
const lineOptions = ref([])
const userOptions = ref([])
const drawerVisible = ref(false)
const detailData = ref(null)

const typeOptions = [
   { value: 'QUALITY', label: '质量问题' },
   { value: 'EQUIPMENT', label: '设备故障' },
   { value: 'MATERIAL', label: '物料问题' },
   { value: 'SAFETY', label: '安全隐患' },
   { value: 'OTHER', label: '其他' }
]
const severityOptions = [
   { value: 'LOW', label: '低' },
   { value: 'MEDIUM', label: '中' },
   { value: 'HIGH', label: '高' },
   { value: 'CRITICAL', label: '紧急' }
]
const statusOptions = [
   { value: 'REPORTED', label: '已上报' },
   { value: 'ASSIGNED', label: '已分配' },
   { value: 'HANDLING', label: '处理中' },
   { value: 'CLOSED', label: '已关闭' }
]

const kpiCards = computed(() => {
   const c = { REPORTED: 0, ASSIGNED: 0, HANDLING: 0, CLOSED: 0 }
   exceptionList.value.forEach(e => { if (c[e.status] !== undefined) c[e.status]++ })
   return [
      { key: undefined, label: '异常总数', count: total.value, icon: 'Warning', bg: '#F1F5F9', color: '#64748B' },
      { key: 'REPORTED', label: '已上报', count: c.REPORTED, icon: 'Bell', bg: '#FEF3C7', color: '#F59E0B' },
      { key: 'HANDLING', label: '处理中', count: c.HANDLING, icon: 'Loading', bg: '#FFF7ED', color: '#F97316' },
      { key: 'CLOSED', label: '已关闭', count: c.CLOSED, icon: 'CircleCheck', bg: '#F0FDF4', color: '#22C55E' },
   ]
})

const data = reactive({
   form: {},
   queryParams: { pageNum: 1, pageSize: 10, exceptionCode: undefined, title: undefined, exceptionType: undefined, severity: undefined, status: undefined },
   rules: {
      exceptionType: [{ required: true, message: "请选择异常类型", trigger: "change" }],
      severity: [{ required: true, message: "请选择严重程度", trigger: "change" }],
      title: [{ required: true, message: "请输入异常标题", trigger: "blur" }],
   },
   assignForm: { id: null, assigneeId: null, assigneeName: null },
   assignRules: { assigneeId: [{ required: true, message: "请选择处理人", trigger: "change" }] },
   handleForm: { id: null, handleResult: null },
   handleRules: { handleResult: [{ required: true, message: "请输入处理结果", trigger: "blur" }] }
})
const { queryParams, form, rules, assignForm, assignRules, handleForm, handleRules } = toRefs(data)

function getTypeTag(t) { return { 'QUALITY': 'danger', 'EQUIPMENT': 'warning', 'MATERIAL': 'info', 'SAFETY': 'danger', 'OTHER': '' }[t] || 'info' }
function getTypeLabel(t) { const i = typeOptions.find(x => x.value === t); return i ? i.label : t }
function getSeverityTag(s) { return { 'LOW': 'info', 'MEDIUM': 'warning', 'HIGH': 'danger', 'CRITICAL': 'danger' }[s] || 'info' }
function getSeverityLabel(s) { const i = severityOptions.find(x => x.value === s); return i ? i.label : s }
function getStatusTag(s) { return { 'REPORTED': 'warning', 'ASSIGNED': 'primary', 'HANDLING': 'danger', 'CLOSED': 'success' }[s] || 'info' }
function getStatusText(s) { const i = statusOptions.find(x => x.value === s); return i ? i.label : s }

function getList() {
   loading.value = true
   listException(queryParams.value).then(res => {
      exceptionList.value = res.rows
      total.value = res.total
   }).catch(() => {}).finally(() => { loading.value = false })
}

function filterByStatus(key) { queryParams.value.status = key; handleQuery() }
function handleQuery() { queryParams.value.pageNum = 1; getList() }
function resetQuery() { data.queryParams = { pageNum: 1, pageSize: 10 }; getList() }
function handleRowClick(row) { detailData.value = row; drawerVisible.value = true }

function handleDetail(row) {
   getException(row.id).then(res => { detailData.value = res.data; drawerVisible.value = true }).catch(() => {})
}

function handleAdd() {
   data.form = {}
   open.value = true
   listWorkOrder({ pageNum: 1, pageSize: 1000 }).then(res => { woOptions.value = res.rows }).catch(() => {})
   listLine({ pageNum: 1, pageSize: 1000, status: 1 }).then(res => { lineOptions.value = res.rows }).catch(() => {})
}

function handleDelete(row) {
   proxy.$modal.confirm('确认删除异常记录 "' + row.exceptionCode + '" 吗？').then(() => delException(row.id)).then(() => { getList(); proxy.$modal.msgSuccess("删除成功") }).catch(() => {})
}

function handleAssign(row) {
   data.assignForm = { id: row.id, assigneeId: null, assigneeName: null }
   assignOpen.value = true
   listUser({ pageNum: 1, pageSize: 1000 }).then(res => { userOptions.value = res.rows }).catch(() => {})
}

function handleHandle(row) {
   data.handleForm = { id: row.id, handleResult: '' }
   handleOpen.value = true
}

function handleClose(row) {
   proxy.$modal.confirm('确认关闭该异常吗？').then(() => closeException(row.id)).then(() => { getList(); proxy.$modal.msgSuccess("关闭成功") }).catch(() => {})
}

function submitForm() {
   proxy.$refs["exceptionRef"].validate(valid => {
      if (!valid) return
      addException(form.value).then(() => { proxy.$modal.msgSuccess("上报成功"); open.value = false; getList() }).catch(() => {})
   })
}

function submitAssign() {
   proxy.$refs["assignRef"].validate(valid => {
      if (!valid) return
      assignException(assignForm.value).then(() => { proxy.$modal.msgSuccess("分配成功"); assignOpen.value = false; getList() }).catch(() => {})
   })
}

function submitHandle() {
   proxy.$refs["handleRef"].validate(valid => {
      if (!valid) return
      handleException(handleForm.value).then(() => { proxy.$modal.msgSuccess("处理成功"); handleOpen.value = false; getList() }).catch(() => {})
   })
}

function onAssigneeChange(userId) {
   const u = userOptions.value.find(x => x.userId === userId)
   if (u) assignForm.value.assigneeName = u.nickName || u.userName
}

function handleExport() {
   proxy.download("/mes/quality/exception/export", queryParams.value, "异常记录_" + new Date().getTime() + ".xlsx")
}

getList()
</script>

<style scoped lang="scss">
/* Design System: Liansu MES - Exception Management Page */
/* Primary: #2563EB | CTA: #F97316 | Background: #EFF6FF | Text: #1E40AF */

.exception-page {
   background: #EFF6FF;
   min-height: 100vh;
   padding: 16px;

   /* KPI Cards - Design System Compliant */
   .kpi-card {
      display: flex;
      align-items: center;
      gap: 12px;
      padding: 20px;
      border-radius: 12px;
      background: white;
      border: 2px solid #E2E8F0;
      cursor: pointer;
      transition: all 200ms ease;
      box-shadow: 0 1px 2px rgba(0,0,0,0.05);
   }
   
   .kpi-card:hover {
      border-color: #2563EB;
      box-shadow: 0 4px 6px rgba(37,99,235,0.1);
      transform: translateY(-2px);
   }
   
   .kpi-card.active {
      border-color: #2563EB;
      background: #EFF6FF;
      box-shadow: 0 4px 6px rgba(37,99,235,0.15);
   }
   
   .kpi-icon {
      width: 48px;
      height: 48px;
      border-radius: 12px;
      display: flex;
      align-items: center;
      justify-content: center;
      transition: transform 200ms ease;
   }
   
   .kpi-card:hover .kpi-icon {
      transform: scale(1.05);
   }
   
   .kpi-label {
      font-size: 13px;
      color: #64748B;
      margin-bottom: 4px;
      font-weight: 500;
   }
   
   .kpi-value {
      font-size: 24px;
      font-weight: 700;
      color: #1E40AF;
      letter-spacing: -0.02em;
   }

   /* Filter Bar - Enhanced */
   .filter-bar {
      display: flex;
      align-items: center;
      gap: 12px;
      padding: 16px 20px;
      background: white;
      border-radius: 12px;
      margin-bottom: 16px;
      box-shadow: 0 1px 2px rgba(0,0,0,0.05);
      border: 1px solid #E2E8F0;
   }
   
   .filter-label {
      font-size: 14px;
      color: #1E40AF;
      font-weight: 600;
   }

   /* Code Text - Primary Blue */
   .code-text {
      font-family: 'JetBrains Mono', 'Fira Code', monospace;
      font-weight: 600;
      color: #2563EB;
      font-size: 13px;
   }

   /* Detail Sections */
   .detail-section {
      margin-bottom: 24px;
   }
   
   .detail-title {
      font-weight: 700;
      font-size: 15px;
      color: #1E40AF;
      margin-bottom: 16px;
      padding-bottom: 10px;
      border-bottom: 2px solid #2563EB;
   }
   
   .remark-text {
      padding: 16px;
      background: #EFF6FF;
      border-radius: 8px;
      font-size: 14px;
      color: #1E40AF;
      line-height: 1.6;
      border-left: 4px solid #2563EB;
   }

   /* Timeline Enhancements */
   :deep(.el-timeline-item__timestamp) {
      color: #64748B;
      font-weight: 600;
   }
   
   :deep(.el-timeline-item__content) {
      color: #1E40AF;
   }

   /* Table Enhancements */
   :deep(.el-table) {
      border-radius: 12px;
      overflow: hidden;
      box-shadow: 0 1px 2px rgba(0,0,0,0.05);
   }
   
   :deep(.el-table__row) {
      cursor: pointer;
      transition: background-color 150ms ease;
   }
   
   :deep(.el-table__row:hover) {
      background-color: #EFF6FF !important;
   }

   /* Button Overrides - CTA Orange */
   :deep(.el-button--primary) {
      background: #F97316;
      border-color: #F97316;
      transition: all 200ms ease;
   }
   
   :deep(.el-button--primary:hover) {
      background: #EA580C;
      border-color: #EA580C;
      transform: translateY(-1px);
   }
   
   /* Status-specific button colors */
   :deep(.el-button--success) {
      transition: all 200ms ease;
   }
   
   :deep(.el-button--success:hover) {
      transform: translateY(-1px);
   }
}
</style>
