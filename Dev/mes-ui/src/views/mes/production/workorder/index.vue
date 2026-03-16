<template>
   <div class="app-container wo-page">
      <!-- Status Stats Row -->
      <div class="status-stats">
         <div class="status-stat" v-for="s in statusStats" :key="s.value"
            :class="{ active: queryParams.status === s.value }" @click="filterByStatus(s.value)">
            <span class="ss-dot" :class="s.dotClass"></span>
            <div>
               <div class="ss-count">{{ s.count }}</div>
               <div class="ss-label">{{ s.label }}</div>
            </div>
         </div>
      </div>

      <!-- Order Info Banner -->
      <el-alert v-if="orderInfo" :title="'订单: ' + orderInfo" type="info" :closable="true" class="mb12" @close="clearOrderFilter" />

      <!-- Toolbar -->
      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['mes:production:workorder:add']">新增</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['mes:production:workorder:export']">导出</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <!-- Filter Bar -->
      <div class="filter-bar" v-show="showSearch">
         <span class="filter-label">筛选：</span>
         <el-input v-model="queryParams.woCode" placeholder="工单编码" clearable style="width: 160px" @keyup.enter="handleQuery" />
         <el-input v-model="queryParams.orderCode" placeholder="订单编码" clearable style="width: 160px" @keyup.enter="handleQuery" />
         <el-select v-model="queryParams.lineId" placeholder="全部产线" clearable style="width: 140px" @change="handleQuery">
            <el-option v-for="item in lineOptions" :key="item.id" :label="item.lineName" :value="item.id" />
         </el-select>
         <el-select v-model="queryParams.status" placeholder="全部状态" clearable style="width: 130px" @change="handleQuery">
            <el-option v-for="item in statusOptions" :key="item.value" :label="item.label" :value="item.value" />
         </el-select>
         <el-button icon="Refresh" @click="resetQuery" style="margin-left:auto">重置</el-button>
      </div>

      <!-- Table -->
      <el-table v-loading="loading" :data="workOrderList" @selection-change="handleSelectionChange" @row-click="openDrawer" class="wo-table">
         <el-table-column type="selection" width="50" align="center" />
         <el-table-column label="工单编码" align="center" prop="woCode" min-width="140">
            <template #default="scope"><span class="code-text">{{ scope.row.woCode }}</span></template>
         </el-table-column>
         <el-table-column label="订单编码" align="center" prop="orderCode" min-width="140">
            <template #default="scope"><span class="code-text">{{ scope.row.orderCode }}</span></template>
         </el-table-column>
         <el-table-column label="物料" align="center" prop="materialName" min-width="120" show-overflow-tooltip />
         <el-table-column label="产线" align="center" prop="lineName" width="100" />
         <el-table-column label="操作员" align="center" prop="operatorName" width="90" />
         <el-table-column label="进度" align="center" min-width="130">
            <template #default="scope">
               <div v-if="scope.row.plannedQty > 0">
                  <el-progress :percentage="getCompletionPct(scope.row)" :stroke-width="6" :color="getProgressColor(scope.row)" />
                  <span class="progress-text">{{ scope.row.completedQty || 0 }}/{{ scope.row.plannedQty }}</span>
               </div>
               <span v-else class="text-muted">—</span>
            </template>
         </el-table-column>
         <el-table-column label="良品率" align="center" width="80">
            <template #default="scope">
               <span v-if="scope.row.completedQty > 0" :class="getGoodRateClass(scope.row)">{{ getGoodRate(scope.row) }}%</span>
               <span v-else class="text-muted">—</span>
            </template>
         </el-table-column>
         <el-table-column label="状态" align="center" prop="status" width="110">
            <template #default="scope">
               <div class="status-cell">
                  <span class="status-dot" :class="getStatusDotClass(scope.row.status)"></span>
                  <el-tag :type="getStatusType(scope.row.status)" size="small">{{ getStatusLabel(scope.row.status) }}</el-tag>
               </div>
            </template>
         </el-table-column>
         <el-table-column label="操作" width="200" align="center" class-name="small-padding fixed-width">
            <template #default="scope">
               <el-button link type="primary" icon="Promotion" @click.stop="handleDispatch(scope.row)" v-if="scope.row.status === 'CREATED'" v-hasPermi="['mes:production:workorder:edit']">派工</el-button>
               <el-button link type="warning" icon="RefreshLeft" @click.stop="handleRecall(scope.row)" v-if="scope.row.status === 'DISPATCHED'" v-hasPermi="['mes:production:workorder:edit']">撤回</el-button>
               <el-button link type="danger" icon="CircleClose" @click.stop="handleClose(scope.row)" v-if="scope.row.status === 'COMPLETED'" v-hasPermi="['mes:production:workorder:edit']">关闭</el-button>
               <el-button link type="danger" icon="Delete" @click.stop="handleDelete(scope.row)" v-if="scope.row.status === 'CREATED'" v-hasPermi="['mes:production:workorder:remove']">删除</el-button>
            </template>
         </el-table-column>
      </el-table>

      <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

      <!-- Detail Drawer -->
      <el-drawer v-model="drawerVisible" title="工单详情" size="540px" :with-header="true">
         <template v-if="detailRow">
            <!-- Basic Info -->
            <div class="detail-section">
               <div class="detail-title"><el-icon><InfoFilled /></el-icon> 基本信息</div>
               <el-descriptions :column="2" border size="small">
                  <el-descriptions-item label="工单编码"><span class="code-text">{{ detailRow.woCode }}</span></el-descriptions-item>
                  <el-descriptions-item label="订单编码"><span class="code-text">{{ detailRow.orderCode }}</span></el-descriptions-item>
                  <el-descriptions-item label="物料">{{ detailRow.materialName }}</el-descriptions-item>
                  <el-descriptions-item label="产线">{{ detailRow.lineName || '—' }}</el-descriptions-item>
                  <el-descriptions-item label="操作员">{{ detailRow.operatorName || '—' }}</el-descriptions-item>
                  <el-descriptions-item label="班次">{{ detailRow.shiftName || '—' }}</el-descriptions-item>
                  <el-descriptions-item label="状态">
                     <el-tag :type="getStatusType(detailRow.status)" size="small">{{ getStatusLabel(detailRow.status) }}</el-tag>
                  </el-descriptions-item>
                  <el-descriptions-item label="良品率">
                     <span v-if="detailRow.completedQty > 0" :class="getGoodRateClass(detailRow)">{{ getGoodRate(detailRow) }}%</span>
                     <span v-else class="text-muted">—</span>
                  </el-descriptions-item>
               </el-descriptions>
            </div>

            <!-- Progress Gauge -->
            <div class="detail-section" style="text-align:center">
               <div class="detail-title" style="justify-content:center"><el-icon><DataLine /></el-icon> 完成进度</div>
               <el-progress type="dashboard" :percentage="getCompletionPct(detailRow)" :width="130" :stroke-width="12" :color="getProgressColor(detailRow)" />
               <el-descriptions :column="2" border size="small" class="mt12">
                  <el-descriptions-item label="计划数量">{{ detailRow.plannedQty }}</el-descriptions-item>
                  <el-descriptions-item label="完成数量">{{ detailRow.completedQty || 0 }}</el-descriptions-item>
                  <el-descriptions-item label="良品数"><span style="color:#22C55E;font-weight:600">{{ detailRow.goodQty || 0 }}</span></el-descriptions-item>
                  <el-descriptions-item label="不良数"><span style="color:#EF4444;font-weight:600">{{ detailRow.defectQty || 0 }}</span></el-descriptions-item>
               </el-descriptions>
            </div>

            <!-- Status Timeline -->
            <div class="detail-section">
               <div class="detail-title"><el-icon><Clock /></el-icon> 状态流转</div>
               <el-timeline>
                  <el-timeline-item v-for="(step, idx) in getTimelineSteps(detailRow)" :key="idx"
                     :type="step.type" :hollow="step.hollow" :timestamp="step.time" placement="top">
                     {{ step.text }}
                  </el-timeline-item>
               </el-timeline>
            </div>

            <!-- Report Records -->
            <div class="detail-section">
               <div class="detail-title"><el-icon><List /></el-icon> 报工记录 ({{ detailReports.length }})</div>
               <el-table :data="detailReports" size="small" v-loading="detailLoading" max-height="200">
                  <el-table-column label="编码" prop="reportCode" min-width="120"><template #default="s"><span class="code-text">{{ s.row.reportCode }}</span></template></el-table-column>
                  <el-table-column label="产出" prop="outputQty" width="60" align="center" />
                  <el-table-column label="良品" prop="goodQty" width="60" align="center" />
                  <el-table-column label="不良" prop="defectQty" width="60" align="center" />
                  <el-table-column label="时间" prop="createTime" width="100" align="center">
                     <template #default="s">{{ parseTime(s.row.createTime, '{m}-{d} {h}:{i}') }}</template>
                  </el-table-column>
               </el-table>
            </div>
         </template>
      </el-drawer>

      <!-- 新增工单对话框 -->
      <el-dialog :title="addTitle" v-model="addOpen" width="760px" append-to-body class="wo-add-dialog">
         <el-form ref="addRef" :model="addForm" :rules="addRules" label-width="100px">
            <!-- Section 1: 关联订单 -->
            <div class="form-section">
               <div class="section-title"><el-icon><Document /></el-icon> 关联订单</div>
               <el-form-item label="选择订单" prop="orderId">
                  <el-select v-model="addForm.orderId" placeholder="请选择已下发的订单" filterable clearable style="width: 100%" @change="handleOrderChange" :filter-method="filterOrder">
                     <el-option v-for="item in filteredOrderOptions" :key="item.id" :label="item.orderCode + ' - ' + item.orderName" :value="item.id">
                        <div class="select-option-row">
                           <span class="opt-name">{{ item.orderCode }}</span>
                           <span class="opt-code">{{ item.orderName }}</span>
                           <span class="opt-extra" v-if="item.customerName">{{ item.customerName }}</span>
                        </div>
                     </el-option>
                  </el-select>
               </el-form-item>

               <!-- 订单摘要卡片 -->
               <transition name="card-fade">
                  <div class="info-card" v-if="selectedOrder">
                     <div class="info-card-header">
                        <el-icon><Document /></el-icon>
                        <span>{{ selectedOrder.orderName }}</span>
                        <el-tag size="small" effect="plain">{{ selectedOrder.orderCode }}</el-tag>
                        <el-tag v-if="selectedOrder.status" :type="selectedOrder.status === 'IN_PROGRESS' ? 'warning' : 'success'" size="small" style="margin-left:auto">{{ selectedOrder.status === 'IN_PROGRESS' ? '生产中' : '已下发' }}</el-tag>
                     </div>
                     <div class="info-card-body">
                        <div class="info-card-item" v-if="selectedOrder.customerName">
                           <span class="info-label">客户</span>
                           <span class="info-value">{{ selectedOrder.customerName }}</span>
                        </div>
                        <div class="info-card-item">
                           <span class="info-label">物料</span>
                           <span class="info-value">{{ selectedOrder.materialName }}</span>
                        </div>
                        <div class="info-card-item">
                           <span class="info-label">计划量</span>
                           <span class="info-value">{{ selectedOrder.plannedQty }} {{ selectedOrder.unit }}</span>
                        </div>
                        <div class="info-card-item">
                           <span class="info-label">优先级</span>
                           <span class="info-value">
                              <el-tag :type="selectedOrder.priority >= 8 ? 'danger' : selectedOrder.priority >= 5 ? 'warning' : 'info'" size="small" effect="dark" round>{{ selectedOrder.priority }}</el-tag>
                           </span>
                        </div>
                     </div>
                     <!-- 分配进度 -->
                     <div class="alloc-progress">
                        <div class="alloc-row">
                           <span class="alloc-label">已分配</span>
                           <span class="alloc-value">{{ allocatedQty }} / {{ selectedOrder.plannedQty }} {{ selectedOrder.unit }}</span>
                           <span class="alloc-remain" :class="{ 'alloc-warn': remainingQty <= 0 }">剩余: {{ remainingQty }} {{ selectedOrder.unit }}</span>
                        </div>
                        <el-progress :percentage="allocPct" :stroke-width="8" :color="allocPct >= 100 ? '#EF4444' : allocPct >= 80 ? '#F97316' : '#3B82F6'" />
                     </div>
                  </div>
               </transition>
            </div>

            <el-divider />

            <!-- Section 2: 工单信息 -->
            <div class="form-section">
               <div class="section-title"><el-icon><Goods /></el-icon> 工单信息</div>
               <el-row :gutter="20">
                  <el-col :span="12">
                     <el-form-item label="计划数量" prop="plannedQty">
                        <el-input-number v-model="addForm.plannedQty" :min="0.01" :max="remainingQty > 0 ? remainingQty : 99999" :precision="2" controls-position="right" style="width: 100%" />
                        <div class="remaining-hint" v-if="selectedOrder">
                           <span v-if="remainingQty > 0">剩余可分配: <strong>{{ remainingQty }}</strong> {{ selectedOrder.unit }}</span>
                           <span v-else class="remaining-warn">订单数量已全部分配</span>
                        </div>
                     </el-form-item>
                  </el-col>
                  <el-col :span="12">
                     <el-form-item label="优先级" prop="priority">
                        <el-input-number v-model="addForm.priority" :min="1" :max="10" controls-position="right" style="width: 100%" />
                     </el-form-item>
                  </el-col>
               </el-row>
            </div>

            <el-divider />

            <!-- Section 3: 计划排期 -->
            <div class="form-section">
               <div class="section-title"><el-icon><Calendar /></el-icon> 计划排期</div>
               <el-row :gutter="20">
                  <el-col :span="12">
                     <el-form-item label="计划开始" prop="plannedStart">
                        <el-date-picker v-model="addForm.plannedStart" type="datetime" placeholder="选择日期" value-format="YYYY-MM-DD HH:mm:ss" style="width: 100%" />
                     </el-form-item>
                  </el-col>
                  <el-col :span="12">
                     <el-form-item label="计划结束" prop="plannedEnd">
                        <el-date-picker v-model="addForm.plannedEnd" type="datetime" placeholder="选择日期" value-format="YYYY-MM-DD HH:mm:ss" style="width: 100%" />
                     </el-form-item>
                  </el-col>
               </el-row>
               <el-form-item label="备注" prop="remark">
                  <el-input v-model="addForm.remark" type="textarea" :rows="3" placeholder="请输入内容" />
               </el-form-item>
            </div>
         </el-form>
         <template #footer>
            <div class="dialog-footer">
               <el-button type="primary" @click="submitAddForm">确 定</el-button>
               <el-button @click="addOpen = false">取 消</el-button>
            </div>
         </template>
      </el-dialog>

      <!-- 派工对话框 (Enhanced) -->
      <el-dialog title="派工" v-model="dispatchOpen" width="640px" append-to-body>
         <!-- Context Banner -->
         <el-alert type="info" :closable="false" class="mb16">
            <template #title>
               <strong>{{ dispatchForm.woCode }}</strong> · {{ dispatchForm.materialName || '' }} · 计划量: {{ dispatchForm.plannedQty || '' }}
            </template>
         </el-alert>
         <el-form ref="dispatchRef" :model="dispatchForm" :rules="dispatchRules" label-width="80px">
            <el-form-item label="产线" prop="lineId">
               <el-select v-model="dispatchForm.lineId" placeholder="请选择产线" filterable style="width: 100%">
                  <el-option v-for="item in lineOptions" :key="item.id" :label="item.lineName" :value="item.id" />
               </el-select>
            </el-form-item>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="班次" prop="shiftId">
                     <el-select v-model="dispatchForm.shiftId" placeholder="请选择班次" clearable style="width: 100%">
                        <el-option v-for="item in shiftOptions" :key="item.id" :label="item.shiftName" :value="item.id" />
                     </el-select>
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="操作员" prop="operatorName">
                     <el-select v-model="dispatchForm.operatorName" placeholder="请选择操作员" filterable allow-create style="width: 100%">
                        <el-option v-for="item in employeeOptions" :key="item.id" :label="item.employeeName" :value="item.employeeName" />
                     </el-select>
                  </el-form-item>
               </el-col>
            </el-row>
         </el-form>
         <template #footer>
            <div class="dialog-footer">
               <el-button @click="dispatchOpen = false">取 消</el-button>
               <el-button type="primary" @click="submitDispatch">确认派工</el-button>
            </div>
         </template>
      </el-dialog>
   </div>
</template>

<script setup name="WorkOrder">
import { listWorkOrder, listByOrder, addWorkOrder, delWorkOrder, dispatchWorkOrder, recallWorkOrder, closeWorkOrder } from "@/api/mes/production/workorder"
import { listReport } from "@/api/mes/production/report"
import { listOrder } from "@/api/mes/production/order"
import { InfoFilled, DataLine, Clock, List, Document, Goods, Calendar } from '@element-plus/icons-vue'

const { proxy } = getCurrentInstance()
const route = useRoute()
const router = useRouter()

const workOrderList = ref([])
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const orderInfo = ref("")
const orderOptions = ref([])
const orderFilterText = ref('')
const orderExistingWos = ref([])
const lineOptions = ref([])
const shiftOptions = ref([])
const employeeOptions = ref([])

const addOpen = ref(false)
const addTitle = ref("新增工单")
const dispatchOpen = ref(false)

const drawerVisible = ref(false)
const detailRow = ref(null)
const detailReports = ref([])
const detailLoading = ref(false)

const statusOptions = [
   { value: 'CREATED', label: '新建' },
   { value: 'DISPATCHED', label: '已派工' },
   { value: 'IN_PROGRESS', label: '生产中' },
   { value: 'PAUSED', label: '已暂停' },
   { value: 'COMPLETED', label: '已完工' },
   { value: 'CLOSED', label: '已关闭' }
]

const statusStats = computed(() => {
   const counts = {}
   statusOptions.forEach(s => { counts[s.value] = 0 })
   workOrderList.value.forEach(wo => { if (counts[wo.status] !== undefined) counts[wo.status]++ })
   const dotMap = { 'CREATED': 'dot-gray', 'DISPATCHED': 'dot-yellow', 'IN_PROGRESS': 'dot-blue pulse', 'PAUSED': 'dot-orange', 'COMPLETED': 'dot-green', 'CLOSED': 'dot-slate' }
   return statusOptions.map(s => ({ ...s, count: counts[s.value], dotClass: dotMap[s.value] || 'dot-gray' }))
})

const data = reactive({
   queryParams: {
      pageNum: 1, pageSize: 10,
      woCode: undefined, orderCode: undefined, orderId: undefined, status: undefined, lineId: undefined
   },
   addForm: { orderId: undefined, plannedQty: undefined, priority: 5, plannedStart: undefined, plannedEnd: undefined, remark: undefined },
   addRules: {
      orderId: [{ required: true, message: "请选择订单", trigger: "change" }],
      plannedQty: [{ required: true, message: "计划数量不能为空", trigger: "blur" }],
   },
   dispatchForm: { id: undefined, woCode: undefined, lineId: undefined, operatorName: undefined, shiftId: undefined, materialName: undefined, plannedQty: undefined },
   dispatchRules: {
      lineId: [{ required: true, message: "请选择产线", trigger: "change" }],
   }
})

const { queryParams, addForm, addRules, dispatchForm, dispatchRules } = toRefs(data)

function getStatusType(status) {
   const map = { 'CREATED': 'info', 'DISPATCHED': 'warning', 'IN_PROGRESS': 'primary', 'PAUSED': '', 'COMPLETED': 'success', 'CLOSED': 'danger' }
   return map[status] || 'info'
}

function getStatusLabel(status) {
   const item = statusOptions.find(s => s.value === status)
   return item ? item.label : status
}

function getStatusDotClass(status) {
   const map = { 'CREATED': 'dot-gray', 'DISPATCHED': 'dot-yellow', 'IN_PROGRESS': 'dot-blue pulse', 'PAUSED': 'dot-orange', 'COMPLETED': 'dot-green', 'CLOSED': 'dot-slate' }
   return map[status] || 'dot-gray'
}

function getCompletionPct(row) {
   if (!row || !row.plannedQty || row.plannedQty <= 0) return 0
   return Math.min(100, Math.round((row.completedQty || 0) / row.plannedQty * 100))
}

function getProgressColor(row) {
   const pct = getCompletionPct(row)
   if (pct >= 100) return '#22C55E'
   if (pct >= 60) return '#3B82F6'
   if (pct >= 30) return '#F97316'
   return '#94A3B8'
}

function getGoodRate(row) {
   if (!row.completedQty || row.completedQty <= 0) return 0
   return ((row.goodQty || 0) / row.completedQty * 100).toFixed(1)
}

function getGoodRateClass(row) {
   const rate = parseFloat(getGoodRate(row))
   if (rate >= 95) return 'rate-good'
   if (rate >= 90) return 'rate-warn'
   return 'rate-bad'
}

function getTimelineSteps(row) {
   if (!row) return []
   const steps = []
   const statusFlow = ['CREATED', 'DISPATCHED', 'IN_PROGRESS', 'COMPLETED', 'CLOSED']
   const statusIdx = statusFlow.indexOf(row.status)
   const labels = { 'CREATED': '创建工单', 'DISPATCHED': '派工', 'IN_PROGRESS': '开始生产', 'COMPLETED': '完工', 'CLOSED': '关闭' }
   statusFlow.forEach((s, i) => {
      const isPast = i <= statusIdx
      const isCurrent = i === statusIdx
      steps.push({
         text: labels[s] + (s === 'DISPATCHED' && row.lineName ? ' → ' + row.lineName + (row.operatorName ? ' / ' + row.operatorName : '') : ''),
         time: isPast ? (row[s === 'DISPATCHED' ? 'dispatchTime' : 'createTime'] ? proxy.parseTime(row[s === 'DISPATCHED' ? 'dispatchTime' : 'createTime']) : '') : '—',
         type: isCurrent ? 'primary' : (isPast ? 'success' : 'info'),
         hollow: !isPast
      })
   })
   return steps
}

function getList() {
   loading.value = true
   listWorkOrder(queryParams.value).then(response => {
      workOrderList.value = response.rows
      total.value = response.total
      loading.value = false
   })
}

function getOrderOptions() {
   // 获取已下发和生产中的订单（后端允许这两种状态创建工单）
   listOrder({ pageNum: 1, pageSize: 1000 }).then(response => {
      orderOptions.value = (response.rows || []).filter(o => o.status === 'RELEASED' || o.status === 'IN_PROGRESS')
   })
}

const filteredOrderOptions = computed(() => {
   if (!orderFilterText.value) return orderOptions.value
   const kw = orderFilterText.value.toLowerCase()
   return orderOptions.value.filter(o =>
      (o.orderCode && o.orderCode.toLowerCase().includes(kw)) ||
      (o.orderName && o.orderName.toLowerCase().includes(kw)) ||
      (o.customerName && o.customerName.toLowerCase().includes(kw))
   )
})

function filterOrder(val) {
   orderFilterText.value = val
}

const selectedOrder = computed(() => {
   if (!addForm.value.orderId) return null
   return orderOptions.value.find(o => o.id === addForm.value.orderId) || null
})

const allocatedQty = computed(() => {
   if (!orderExistingWos.value.length) return 0
   return orderExistingWos.value.reduce((sum, wo) => sum + (parseFloat(wo.plannedQty) || 0), 0)
})

const remainingQty = computed(() => {
   if (!selectedOrder.value) return 0
   const total = parseFloat(selectedOrder.value.plannedQty) || 0
   return Math.max(0, parseFloat((total - allocatedQty.value).toFixed(2)))
})

const allocPct = computed(() => {
   if (!selectedOrder.value || !selectedOrder.value.plannedQty) return 0
   return Math.min(100, Math.round(allocatedQty.value / selectedOrder.value.plannedQty * 100))
})

function handleOrderChange(orderId) {
   orderFilterText.value = ''
   orderExistingWos.value = []
   if (!orderId) return
   // 获取该订单下已有工单，计算已分配数量
   listByOrder(orderId).then(response => {
      orderExistingWos.value = response.rows || response.data || []
   }).catch(() => { orderExistingWos.value = [] })
}

function getLineOptions() {
   import("@/api/mes/basedata/line").then(module => {
      module.listLine({ pageNum: 1, pageSize: 1000, status: 1 }).then(response => {
         lineOptions.value = response.rows
      })
   })
}

function getShiftOptions() {
   import("@/api/mes/basedata/shift").then(module => {
      module.listShift({ pageNum: 1, pageSize: 100, status: 1 }).then(response => {
         shiftOptions.value = response.rows
      })
   })
}

function getEmployeeOptions() {
   import("@/api/mes/basedata/employee").then(module => {
      module.listEmployee({ pageNum: 1, pageSize: 1000, status: 1 }).then(response => {
         employeeOptions.value = response.rows
      })
   })
}

function handleQuery() { queryParams.value.pageNum = 1; getList() }
function resetQuery() { queryParams.value = { pageNum: 1, pageSize: 10, woCode: undefined, orderCode: undefined, orderId: undefined, status: undefined, lineId: undefined }; orderInfo.value = ""; getList() }

function filterByStatus(status) {
   queryParams.value.status = queryParams.value.status === status ? undefined : status
   handleQuery()
}

function clearOrderFilter() {
   queryParams.value.orderId = undefined
   orderInfo.value = ""
   handleQuery()
}

function handleSelectionChange(selection) {
   ids.value = selection.map(item => item.id)
   single.value = selection.length != 1
   multiple.value = !selection.length
}

function openDrawer(row) {
   detailRow.value = row
   drawerVisible.value = true
   detailLoading.value = true
   detailReports.value = []
   listReport({ woId: row.id, pageNum: 1, pageSize: 100 }).then(response => {
      detailReports.value = response.rows || []
      detailLoading.value = false
   }).catch(() => { detailLoading.value = false })
}

function handleAdd() {
   addForm.value = { orderId: queryParams.value.orderId || undefined, plannedQty: undefined, priority: 5, plannedStart: undefined, plannedEnd: undefined, remark: undefined }
   orderFilterText.value = ''
   orderExistingWos.value = []
   getOrderOptions()
   // 如果有预设的 orderId，加载其已有工单
   if (addForm.value.orderId) {
      handleOrderChange(addForm.value.orderId)
   }
   addOpen.value = true
}

function submitAddForm() {
   proxy.$refs["addRef"].validate(valid => {
      if (valid) {
         addWorkOrder(addForm.value).then(() => {
            proxy.$modal.msgSuccess("新增成功")
            addOpen.value = false
            getList()
         })
      }
   })
}

function handleDelete(row) {
   const woIds = row.id || ids.value
   proxy.$modal.confirm('是否确认删除所选工单数据？').then(() => delWorkOrder(woIds)).then(() => { getList(); proxy.$modal.msgSuccess("删除成功") }).catch(() => {})
}

function handleDispatch(row) {
   dispatchForm.value = { id: row.id, woCode: row.woCode, lineId: undefined, operatorName: undefined, shiftId: undefined, materialName: row.materialName, plannedQty: row.plannedQty }
   getLineOptions()
   getShiftOptions()
   getEmployeeOptions()
   dispatchOpen.value = true
}

function submitDispatch() {
   proxy.$refs["dispatchRef"].validate(valid => {
      if (valid) {
         dispatchWorkOrder(dispatchForm.value).then(() => {
            proxy.$modal.msgSuccess("派工成功")
            dispatchOpen.value = false
            getList()
         })
      }
   })
}

function handleRecall(row) {
   proxy.$modal.confirm('是否确认撤回工单【' + row.woCode + '】的派工？').then(() => recallWorkOrder(row.id)).then(() => { getList(); proxy.$modal.msgSuccess("撤回成功") }).catch(() => {})
}

function handleClose(row) {
   proxy.$modal.confirm('是否确认关闭工单【' + row.woCode + '】？').then(() => closeWorkOrder(row.id)).then(() => { getList(); proxy.$modal.msgSuccess("关闭成功") }).catch(() => {})
}

function handleExport() {
   proxy.download("mes/production/workorder/export", { ...queryParams.value }, `workorder_${new Date().getTime()}.xlsx`)
}

// Init: load line options for filter, check route params
getLineOptions()
if (route.query.orderId) {
   queryParams.value.orderId = route.query.orderId
   orderInfo.value = route.query.orderCode || ''
}

getList()
</script>

<style scoped>
/* Design System: Liansu MES - Work Order Page */
/* Primary: #2563EB | CTA: #F97316 | Background: #EFF6FF | Text: #1E40AF */

.wo-page {
   min-height: 0;
   background: #EFF6FF;
   padding: 16px;
}
.mb8 { margin-bottom: 8px; }
.mb12 { margin-bottom: 12px; }
.mb16 { margin-bottom: 16px; }
.mt12 { margin-top: 12px; }

/* Status Stats - Design System Compliant */
.status-stats {
   display: flex;
   gap: 12px;
   margin-bottom: 16px;
   flex-wrap: wrap;
}
.status-stat {
   display: flex;
   align-items: center;
   gap: 10px;
   padding: 16px 20px;
   background: white;
   border: 2px solid #E2E8F0;
   border-radius: 12px;
   cursor: pointer;
   transition: all 200ms ease;
   min-width: 120px;
   box-shadow: 0 1px 2px rgba(0,0,0,0.05);
}
.status-stat:hover {
   box-shadow: 0 4px 6px rgba(37,99,235,0.1);
   border-color: #2563EB;
   transform: translateY(-2px);
}
.status-stat.active {
   border-color: #2563EB;
   background: #EFF6FF;
   box-shadow: 0 4px 6px rgba(37,99,235,0.15);
}
.ss-dot {
   width: 10px;
   height: 10px;
   border-radius: 50%;
   flex-shrink: 0;
}
.ss-count {
   font-size: 24px;
   font-weight: 700;
   color: #1E40AF;
   letter-spacing: -0.02em;
}
.ss-label {
   font-size: 12px;
   color: #64748B;
   font-weight: 500;
}

.dot-gray { background: #94A3B8; }
.dot-yellow { background: #EAB308; }
.dot-blue { background: #2563EB; }
.dot-orange { background: #F97316; }
.dot-green { background: #22C55E; }
.dot-slate { background: #64748B; }
.pulse { animation: pulse 2s infinite; }
@keyframes pulse { 0%, 100% { opacity: 1; } 50% { opacity: 0.4; } }

/* Filter Bar - Enhanced */
.filter-bar {
   display: flex;
   align-items: center;
   gap: 12px;
   padding: 16px 20px;
   background: white;
   border: 1px solid #E2E8F0;
   border-radius: 12px;
   margin-bottom: 16px;
   flex-wrap: wrap;
   box-shadow: 0 1px 2px rgba(0,0,0,0.05);
}
.filter-label {
   font-size: 14px;
   font-weight: 600;
   color: #1E40AF;
   white-space: nowrap;
}

/* Code text - Primary Blue */
.code-text {
   font-family: 'JetBrains Mono', 'Fira Code', monospace;
   font-size: 13px;
   font-weight: 600;
   color: #2563EB;
}

/* Progress */
.progress-text {
   font-size: 12px;
   color: #64748B;
   margin-top: 2px;
}
.text-muted { color: #64748B; }

/* Good rate */
.rate-good { color: #22C55E; font-weight: 600; }
.rate-warn { color: #EAB308; font-weight: 600; }
.rate-bad { color: #EF4444; font-weight: 600; }

/* Status cell */
.status-cell {
   display: flex;
   align-items: center;
   justify-content: center;
   gap: 6px;
}
.status-dot {
   width: 8px;
   height: 8px;
   border-radius: 50%;
   flex-shrink: 0;
}

/* Table Enhancements */
.wo-table { cursor: pointer; }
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

/* Detail Drawer */
.detail-section { margin-bottom: 24px; }
.detail-title {
   font-size: 15px;
   font-weight: 700;
   color: #1E40AF;
   margin-bottom: 16px;
   display: flex;
   align-items: center;
   gap: 6px;
   padding-bottom: 10px;
   border-bottom: 2px solid #2563EB;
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

/* Dialog Form Sections */
.form-section { margin-bottom: 0; }
.section-title {
   font-size: 14px; font-weight: 600; color: #334155;
   display: flex; align-items: center; gap: 6px; margin-bottom: 16px;
}
.wo-add-dialog :deep(.el-divider) { margin: 16px 0; }

/* Select Option Row */
.select-option-row {
   display: flex; align-items: center; gap: 8px; width: 100%;
}
.opt-name { flex-shrink: 0; font-family: 'Courier New', monospace; font-size: 13px; }
.opt-code { flex: 1; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; color: #64748B; }
.opt-extra { font-size: 12px; color: #64748B; background: #F1F5F9; padding: 1px 6px; border-radius: 4px; flex-shrink: 0; }

/* Info Summary Card */
.info-card {
   background: #F8FAFC; border: 1px solid #E2E8F0; border-radius: 8px;
   padding: 12px 16px; margin-bottom: 16px;
   transition: all 0.2s ease;
}
.info-card-header {
   display: flex; align-items: center; gap: 8px;
   font-size: 14px; font-weight: 600; color: #334155; margin-bottom: 8px;
}
.info-card-header .el-icon { color: #64748B; }
.info-card-body {
   display: grid; grid-template-columns: 1fr 1fr; gap: 6px 24px;
}
.info-card-item {
   display: flex; align-items: center; gap: 8px; font-size: 13px;
}
.info-label { color: #94A3B8; min-width: 48px; flex-shrink: 0; }
.info-value { color: #334155; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }

/* Allocation Progress */
.alloc-progress { margin-top: 10px; padding-top: 10px; border-top: 1px dashed #E2E8F0; }
.alloc-row { display: flex; align-items: center; gap: 8px; font-size: 13px; margin-bottom: 6px; }
.alloc-label { color: #64748B; }
.alloc-value { color: #334155; font-weight: 500; }
.alloc-remain { margin-left: auto; color: #3B82F6; font-weight: 600; }
.alloc-warn { color: #EF4444; }

/* Remaining Hint */
.remaining-hint { font-size: 12px; color: #64748B; margin-top: 4px; }
.remaining-hint strong { color: #3B82F6; }
.remaining-warn { color: #EF4444; font-weight: 500; }

/* Card Fade Transition */
.card-fade-enter-active, .card-fade-leave-active { transition: all 0.25s ease; }
.card-fade-enter-from, .card-fade-leave-to { opacity: 0; transform: translateY(-8px); max-height: 0; margin-bottom: 0; padding: 0 16px; overflow: hidden; }
.card-fade-enter-to, .card-fade-leave-from { opacity: 1; transform: translateY(0); max-height: 300px; }
</style>
