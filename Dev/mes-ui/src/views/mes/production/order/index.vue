<template>
   <div class="app-container order-page">
      <!-- KPI Cards -->
      <el-row :gutter="16" class="mb16">
         <el-col :span="4" v-for="item in kpiCards" :key="item.key">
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

      <!-- Toolbar -->
      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['mes:production:order:add']">新增</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['mes:production:order:export']">导出</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <!-- Filter Bar -->
      <div class="filter-bar" v-show="showSearch">
         <span class="filter-label">筛选：</span>
         <el-input v-model="queryParams.orderCode" placeholder="搜索订单编码/名称" clearable style="width: 200px" @keyup.enter="handleQuery" />
         <el-input v-model="queryParams.customerName" placeholder="客户名称" clearable style="width: 150px" @keyup.enter="handleQuery" />
         <el-select v-model="queryParams.status" placeholder="全部状态" clearable style="width: 140px" @change="handleQuery">
            <el-option v-for="item in statusOptions" :key="item.value" :label="item.label" :value="item.value" />
         </el-select>
         <el-date-picker v-model="queryDateRange" type="daterange" range-separator="~" start-placeholder="开始日期" end-placeholder="结束日期" style="width: 280px" value-format="YYYY-MM-DD" @change="handleQuery" />
         <el-button icon="Refresh" @click="resetQuery" style="margin-left:auto">重置</el-button>
      </div>

      <!-- Table -->
      <el-table v-loading="loading" :data="orderList" @selection-change="handleSelectionChange" @row-click="handleRowClick" class="order-table">
         <el-table-column type="selection" width="50" align="center" />
         <el-table-column label="订单编码" align="center" prop="orderCode" min-width="140">
            <template #default="scope">
               <span class="code-text">{{ scope.row.orderCode }}</span>
            </template>
         </el-table-column>
         <el-table-column label="订单名称" align="center" prop="orderName" min-width="150" show-overflow-tooltip />
         <el-table-column label="客户" align="center" prop="customerName" min-width="100" show-overflow-tooltip />
         <el-table-column label="物料" align="center" prop="materialName" min-width="120" show-overflow-tooltip />
         <el-table-column label="进度" align="center" min-width="150">
            <template #default="scope">
               <div v-if="scope.row.plannedQty > 0">
                  <el-progress :percentage="Math.min(100, Math.round((scope.row.completedQty || 0) / scope.row.plannedQty * 100))" :stroke-width="6" :color="getProgressColor(scope.row)" />
                  <span class="progress-text">{{ scope.row.completedQty || 0 }}/{{ scope.row.plannedQty }} {{ scope.row.unit }}</span>
               </div>
               <span v-else class="text-muted">—</span>
            </template>
         </el-table-column>
         <el-table-column label="优先级" align="center" prop="priority" width="80">
            <template #default="scope">
               <el-tag :type="scope.row.priority >= 8 ? 'danger' : scope.row.priority >= 5 ? 'warning' : 'info'" size="small" effect="dark" round>
                  {{ scope.row.priority }}
               </el-tag>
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
         <el-table-column label="计划开始" align="center" prop="plannedStart" width="160">
            <template #default="scope">
               <span>{{ parseTime(scope.row.plannedStart) }}</span>
            </template>
         </el-table-column>
         <el-table-column label="操作" width="200" align="center" class-name="small-padding fixed-width">
            <template #default="scope">
               <el-button link type="primary" icon="Edit" @click.stop="handleUpdate(scope.row)" v-hasPermi="['mes:production:order:edit']" v-if="scope.row.status === 'DRAFT'">修改</el-button>
               <el-button link type="success" icon="Promotion" @click.stop="handleRelease(scope.row)" v-hasPermi="['mes:production:order:edit']" v-if="scope.row.status === 'DRAFT'">下发</el-button>
               <el-button link type="danger" icon="Delete" @click.stop="handleDelete(scope.row)" v-hasPermi="['mes:production:order:remove']" v-if="scope.row.status === 'DRAFT'">删除</el-button>
               <el-button link type="danger" icon="CircleClose" @click.stop="handleClose(scope.row)" v-hasPermi="['mes:production:order:edit']" v-if="scope.row.status !== 'CLOSED' && scope.row.status !== 'DRAFT' && scope.row.status !== 'COMPLETED'">关闭</el-button>
               <el-button link type="primary" icon="View" @click.stop="handleDetail(scope.row)">详情</el-button>
            </template>
         </el-table-column>
      </el-table>

      <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

      <!-- Detail Drawer -->
      <el-drawer v-model="drawerVisible" title="订单详情" size="520px" :with-header="true">
         <template v-if="detailData">
            <!-- Basic Info -->
            <div class="detail-section">
               <div class="detail-title"><el-icon><InfoFilled /></el-icon> 基本信息</div>
               <el-descriptions :column="2" border size="small">
                  <el-descriptions-item label="订单编码"><span class="code-text">{{ detailData.orderCode }}</span></el-descriptions-item>
                  <el-descriptions-item label="订单名称">{{ detailData.orderName }}</el-descriptions-item>
                  <el-descriptions-item label="客户名称">{{ detailData.customerName || '—' }}</el-descriptions-item>
                  <el-descriptions-item label="客户编码">{{ detailData.customerCode || '—' }}</el-descriptions-item>
                  <el-descriptions-item label="物料">{{ detailData.materialName }}</el-descriptions-item>
                  <el-descriptions-item label="单位">{{ detailData.unit }}</el-descriptions-item>
                  <el-descriptions-item label="优先级">
                     <el-tag :type="detailData.priority >= 8 ? 'danger' : detailData.priority >= 5 ? 'warning' : 'info'" size="small">{{ detailData.priority }}</el-tag>
                  </el-descriptions-item>
                  <el-descriptions-item label="状态">
                     <el-tag :type="getStatusType(detailData.status)" size="small">{{ getStatusLabel(detailData.status) }}</el-tag>
                  </el-descriptions-item>
               </el-descriptions>
            </div>

            <!-- Progress -->
            <div class="detail-section">
               <div class="detail-title"><el-icon><DataLine /></el-icon> 生产进度</div>
               <div class="progress-block">
                  <el-progress type="dashboard" :percentage="getCompletionPct(detailData)" :width="120" :stroke-width="10" :color="getProgressColor(detailData)" />
                  <el-descriptions :column="2" border size="small" class="mt12">
                     <el-descriptions-item label="计划数量">{{ detailData.plannedQty }} {{ detailData.unit }}</el-descriptions-item>
                     <el-descriptions-item label="完成数量">{{ detailData.completedQty || 0 }} {{ detailData.unit }}</el-descriptions-item>
                     <el-descriptions-item label="计划开始">{{ parseTime(detailData.plannedStart) || '—' }}</el-descriptions-item>
                     <el-descriptions-item label="计划结束">{{ parseTime(detailData.plannedEnd) || '—' }}</el-descriptions-item>
                  </el-descriptions>
               </div>
            </div>

            <!-- Related Work Orders -->
            <div class="detail-section">
               <div class="detail-title"><el-icon><List /></el-icon> 关联工单 ({{ detailWorkOrders.length }})</div>
               <el-table :data="detailWorkOrders" size="small" v-loading="detailLoading" max-height="240">
                  <el-table-column label="工单编码" prop="woCode" min-width="130"><template #default="s"><span class="code-text">{{ s.row.woCode }}</span></template></el-table-column>
                  <el-table-column label="产线" prop="lineName" width="90" />
                  <el-table-column label="计划量" prop="plannedQty" width="70" align="center" />
                  <el-table-column label="完成量" prop="completedQty" width="70" align="center" />
                  <el-table-column label="状态" width="90" align="center">
                     <template #default="s"><el-tag :type="getWoStatusType(s.row.status)" size="small">{{ getWoStatusLabel(s.row.status) }}</el-tag></template>
                  </el-table-column>
               </el-table>
            </div>

            <!-- Remark -->
            <div class="detail-section" v-if="detailData.remark">
               <div class="detail-title"><el-icon><ChatDotSquare /></el-icon> 备注</div>
               <div class="remark-text">{{ detailData.remark }}</div>
            </div>
         </template>
      </el-drawer>

      <!-- 添加或修改生产订单对话框 -->
      <el-dialog :title="title" v-model="open" width="860px" append-to-body class="order-dialog">
         <el-form ref="orderRef" :model="form" :rules="rules" label-width="100px">
            <!-- Section 1: 订单信息 -->
            <div class="form-section">
               <div class="section-title"><el-icon><Document /></el-icon> 订单信息</div>
               <el-row :gutter="20">
                  <el-col :span="12">
                     <el-form-item label="订单名称" prop="orderName">
                        <el-input v-model="form.orderName" placeholder="请输入订单名称" />
                     </el-form-item>
                  </el-col>
                  <el-col :span="12">
                     <el-form-item label="优先级" prop="priority">
                        <el-input-number v-model="form.priority" :min="1" :max="10" controls-position="right" style="width: 100%" />
                     </el-form-item>
                  </el-col>
               </el-row>
            </div>

            <el-divider />

            <!-- Section 2: 客户与物料 -->
            <div class="form-section">
               <div class="section-title"><el-icon><OfficeBuilding /></el-icon> 客户与物料</div>
               <!-- 客户选择 -->
               <el-row :gutter="20">
                  <el-col :span="12">
                     <el-form-item label="客户" prop="customerId">
                        <el-select v-model="form.customerId" placeholder="请选择客户" filterable clearable style="width: 100%" @change="handleCustomerChange" :filter-method="filterCustomer">
                           <el-option v-for="item in filteredCustomerOptions" :key="item.id" :label="item.customerName" :value="item.id">
                              <div class="select-option-row">
                                 <span class="opt-name">{{ item.customerName }}</span>
                                 <span class="opt-code">{{ item.customerCode }}</span>
                                 <span class="opt-extra" v-if="item.country">{{ item.country }}</span>
                              </div>
                           </el-option>
                        </el-select>
                     </el-form-item>
                  </el-col>
                  <el-col :span="12">
                     <el-form-item label="物料" prop="materialId">
                        <el-select v-model="form.materialId" placeholder="请选择物料" filterable style="width: 100%" @change="handleMaterialChange" :filter-method="filterMaterial">
                           <el-option v-for="item in filteredMaterialOptions" :key="item.id" :label="item.materialName" :value="item.id">
                              <div class="select-option-row">
                                 <span class="opt-name">{{ item.materialName }}</span>
                                 <span class="opt-code">{{ item.materialCode }}</span>
                                 <span class="opt-extra" v-if="item.spec">{{ item.spec }}</span>
                              </div>
                           </el-option>
                        </el-select>
                     </el-form-item>
                  </el-col>
               </el-row>

               <!-- 客户摘要卡片 -->
               <transition name="card-fade">
                  <div class="info-card" v-if="selectedCustomer">
                     <div class="info-card-header">
                        <el-icon><OfficeBuilding /></el-icon>
                        <span>{{ selectedCustomer.customerName }}</span>
                        <el-tag size="small" effect="plain">{{ selectedCustomer.customerCode }}</el-tag>
                     </div>
                     <div class="info-card-body">
                        <div class="info-card-item" v-if="selectedCustomer.contactPerson">
                           <span class="info-label">联系人</span>
                           <span class="info-value">{{ selectedCustomer.contactPerson }}</span>
                        </div>
                        <div class="info-card-item" v-if="selectedCustomer.contactPhone">
                           <span class="info-label">电话</span>
                           <span class="info-value">{{ selectedCustomer.contactPhone }}</span>
                        </div>
                        <div class="info-card-item" v-if="selectedCustomer.country">
                           <span class="info-label">国家</span>
                           <span class="info-value">{{ selectedCustomer.country }}</span>
                        </div>
                        <div class="info-card-item" v-if="selectedCustomer.address">
                           <span class="info-label">地址</span>
                           <span class="info-value">{{ selectedCustomer.address }}</span>
                        </div>
                     </div>
                  </div>
               </transition>

               <!-- 物料摘要卡片 -->
               <transition name="card-fade">
                  <div class="info-card" v-if="selectedMaterial">
                     <div class="info-card-header">
                        <el-icon><Goods /></el-icon>
                        <span>{{ selectedMaterial.materialName }}</span>
                        <el-tag size="small" effect="plain">{{ selectedMaterial.materialCode }}</el-tag>
                     </div>
                     <div class="info-card-body">
                        <div class="info-card-item" v-if="selectedMaterial.spec">
                           <span class="info-label">规格</span>
                           <span class="info-value">{{ selectedMaterial.spec }}</span>
                        </div>
                        <div class="info-card-item" v-if="selectedMaterial.materialType">
                           <span class="info-label">类型</span>
                           <span class="info-value">{{ selectedMaterial.materialType }}</span>
                        </div>
                        <div class="info-card-item" v-if="selectedMaterial.unit">
                           <span class="info-label">单位</span>
                           <span class="info-value">{{ selectedMaterial.unit }}</span>
                        </div>
                        <div class="info-card-item" v-if="selectedMaterial.standardMeterWeight">
                           <span class="info-label">标准米重</span>
                           <span class="info-value">{{ selectedMaterial.standardMeterWeight }} kg/m</span>
                        </div>
                     </div>
                  </div>
               </transition>

               <!-- 数量与单位 -->
               <el-row :gutter="20">
                  <el-col :span="12">
                     <el-form-item label="计划数量" prop="plannedQty">
                        <el-input-number v-model="form.plannedQty" :min="0.01" :precision="2" controls-position="right" style="width: 100%" />
                     </el-form-item>
                  </el-col>
                  <el-col :span="12">
                     <el-form-item label="单位" prop="unit">
                        <el-select v-model="form.unit" placeholder="单位" style="width: 100%">
                           <el-option label="米(m)" value="m" />
                           <el-option label="千克(kg)" value="kg" />
                           <el-option label="件(pcs)" value="pcs" />
                        </el-select>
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
                        <el-date-picker v-model="form.plannedStart" type="datetime" placeholder="选择日期" value-format="YYYY-MM-DD HH:mm:ss" style="width: 100%" />
                     </el-form-item>
                  </el-col>
                  <el-col :span="12">
                     <el-form-item label="计划结束" prop="plannedEnd">
                        <el-date-picker v-model="form.plannedEnd" type="datetime" placeholder="选择日期" value-format="YYYY-MM-DD HH:mm:ss" style="width: 100%" />
                     </el-form-item>
                  </el-col>
               </el-row>
               <el-form-item label="备注" prop="remark">
                  <el-input v-model="form.remark" type="textarea" :rows="3" placeholder="请输入内容" />
               </el-form-item>
            </div>
         </el-form>
         <template #footer>
            <div class="dialog-footer">
               <el-button type="primary" @click="submitForm">确 定</el-button>
               <el-button @click="cancel">取 消</el-button>
            </div>
         </template>
      </el-dialog>
   </div>
</template>

<script setup name="ProductionOrder">
import { listOrder, addOrder, delOrder, getOrder, updateOrder, releaseOrder, closeOrder } from "@/api/mes/production/order"
import { listWorkOrder } from "@/api/mes/production/workorder"
import { listMaterial } from "@/api/mes/basedata/material"
import { listCustomer } from "@/api/mes/basedata/customer"
import { InfoFilled, DataLine, List, ChatDotSquare, Document, Edit, Clock, CircleCheck, CircleClose, OfficeBuilding, Goods, Calendar } from '@element-plus/icons-vue'

const { proxy } = getCurrentInstance()
const router = useRouter()

const orderList = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref("")
const materialOptions = ref([])
const customerOptions = ref([])
const filteredCustomerList = ref([])
const filteredMaterialList = ref([])
const customerFilterText = ref('')
const materialFilterText = ref('')
const queryDateRange = ref(null)

const drawerVisible = ref(false)
const detailData = ref(null)
const detailWorkOrders = ref([])
const detailLoading = ref(false)

const statusOptions = [
   { value: 'DRAFT', label: '草稿' },
   { value: 'RELEASED', label: '已下发' },
   { value: 'IN_PROGRESS', label: '生产中' },
   { value: 'COMPLETED', label: '已完成' },
   { value: 'CLOSED', label: '已关闭' }
]

const kpiCards = computed(() => {
   const counts = { total: 0, DRAFT: 0, IN_PROGRESS: 0, COMPLETED: 0, CLOSED: 0 }
   counts.total = total.value
   orderList.value.forEach(o => { if (counts[o.status] !== undefined) counts[o.status]++ })
   return [
      { key: undefined, label: '订单总数', count: counts.total, icon: 'Document', bg: '#F1F5F9', color: '#64748B' },
      { key: 'DRAFT', label: '草稿', count: counts.DRAFT, icon: 'Edit', bg: '#EFF6FF', color: '#3B82F6' },
      { key: 'IN_PROGRESS', label: '生产中', count: counts.IN_PROGRESS, icon: 'Clock', bg: '#FFF7ED', color: '#F97316' },
      { key: 'COMPLETED', label: '已完成', count: counts.COMPLETED, icon: 'CircleCheck', bg: '#F0FDF4', color: '#22C55E' },
      { key: 'CLOSED', label: '已关闭', count: counts.CLOSED, icon: 'CircleClose', bg: '#FAF5FF', color: '#A855F7' },
   ]
})

const data = reactive({
   form: {},
   queryParams: {
      pageNum: 1, pageSize: 10,
      orderCode: undefined, orderName: undefined, customerName: undefined, status: undefined
   },
   rules: {
      orderName: [{ required: true, message: "订单名称不能为空", trigger: "blur" }],
      materialId: [{ required: true, message: "请选择物料", trigger: "change" }],
      plannedQty: [{ required: true, message: "计划数量不能为空", trigger: "blur" }],
   }
})

const { queryParams, form, rules } = toRefs(data)

function getStatusType(status) {
   const map = { 'DRAFT': 'info', 'RELEASED': 'warning', 'IN_PROGRESS': 'primary', 'COMPLETED': 'success', 'CLOSED': 'danger' }
   return map[status] || 'info'
}

function getStatusLabel(status) {
   const item = statusOptions.find(s => s.value === status)
   return item ? item.label : status
}

function getStatusDotClass(status) {
   const map = { 'DRAFT': 'dot-gray', 'RELEASED': 'dot-blue', 'IN_PROGRESS': 'dot-green pulse', 'COMPLETED': 'dot-green', 'CLOSED': 'dot-gray' }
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

const woStatusMap = { 'CREATED': { type: 'info', label: '新建' }, 'DISPATCHED': { type: 'warning', label: '已派工' }, 'IN_PROGRESS': { type: 'primary', label: '生产中' }, 'PAUSED': { type: '', label: '已暂停' }, 'COMPLETED': { type: 'success', label: '已完工' }, 'CLOSED': { type: 'danger', label: '已关闭' } }
function getWoStatusType(s) { return woStatusMap[s]?.type || 'info' }
function getWoStatusLabel(s) { return woStatusMap[s]?.label || s }

function getList() {
   loading.value = true
   listOrder(queryParams.value).then(response => {
      orderList.value = response.rows
      total.value = response.total
      loading.value = false
   })
}

function getMaterialOptions() {
   listMaterial({ pageNum: 1, pageSize: 1000, status: 1 }).then(response => {
      materialOptions.value = response.rows
      filteredMaterialList.value = response.rows
   })
}

function getCustomerOptions() {
   listCustomer({ pageNum: 1, pageSize: 1000, status: 1 }).then(response => {
      customerOptions.value = response.rows
      filteredCustomerList.value = response.rows
   })
}

const filteredCustomerOptions = computed(() => {
   if (!customerFilterText.value) return customerOptions.value
   const kw = customerFilterText.value.toLowerCase()
   return customerOptions.value.filter(c =>
      (c.customerName && c.customerName.toLowerCase().includes(kw)) ||
      (c.customerCode && c.customerCode.toLowerCase().includes(kw)) ||
      (c.shortName && c.shortName.toLowerCase().includes(kw))
   )
})

const filteredMaterialOptions = computed(() => {
   if (!materialFilterText.value) return materialOptions.value
   const kw = materialFilterText.value.toLowerCase()
   return materialOptions.value.filter(m =>
      (m.materialName && m.materialName.toLowerCase().includes(kw)) ||
      (m.materialCode && m.materialCode.toLowerCase().includes(kw)) ||
      (m.spec && m.spec.toLowerCase().includes(kw))
   )
})

function filterCustomer(val) {
   customerFilterText.value = val
}

function filterMaterial(val) {
   materialFilterText.value = val
}

const selectedCustomer = computed(() => {
   if (!form.value.customerId) return null
   return customerOptions.value.find(c => c.id === form.value.customerId) || null
})

const selectedMaterial = computed(() => {
   if (!form.value.materialId) return null
   return materialOptions.value.find(m => m.id === form.value.materialId) || null
})

function handleCustomerChange(customerId) {
   customerFilterText.value = ''
   if (!customerId) {
      form.value.customerName = undefined
      form.value.customerCode = undefined
      return
   }
   const customer = customerOptions.value.find(c => c.id === customerId)
   if (customer) {
      form.value.customerName = customer.customerName
      form.value.customerCode = customer.customerCode
   }
}

function handleMaterialChange(materialId) {
   materialFilterText.value = ''
   const material = materialOptions.value.find(m => m.id === materialId)
   if (material) {
      form.value.unit = material.unit || 'm'
   }
}

function cancel() { open.value = false; reset() }

function reset() {
   form.value = {
      id: undefined, orderName: undefined, materialId: undefined,
      customerId: undefined, customerName: undefined, customerCode: undefined,
      plannedQty: undefined, unit: 'm', priority: 5,
      plannedStart: undefined, plannedEnd: undefined, remark: undefined
   }
   customerFilterText.value = ''
   materialFilterText.value = ''
   proxy.resetForm("orderRef")
}

function handleQuery() { queryParams.value.pageNum = 1; getList() }
function resetQuery() { proxy.resetForm("queryRef"); queryDateRange.value = null; queryParams.value.status = undefined; handleQuery() }

function filterByStatus(status) {
   queryParams.value.status = queryParams.value.status === status ? undefined : status
   handleQuery()
}

function handleSelectionChange(selection) {
   ids.value = selection.map(item => item.id)
   single.value = selection.length != 1
   multiple.value = !selection.length
}

function handleRowClick(row) {
   openDrawer(row)
}

function openDrawer(row) {
   detailData.value = row
   drawerVisible.value = true
   detailLoading.value = true
   detailWorkOrders.value = []
   listWorkOrder({ orderId: row.id, pageNum: 1, pageSize: 100 }).then(response => {
      detailWorkOrders.value = response.rows || []
      detailLoading.value = false
   }).catch(() => { detailLoading.value = false })
}

function handleAdd() { reset(); getMaterialOptions(); getCustomerOptions(); open.value = true; title.value = "添加生产订单" }

function handleUpdate(row) {
   reset()
   getMaterialOptions()
   getCustomerOptions()
   const id = row.id || ids.value
   getOrder(id).then(response => {
      form.value = response.data
      // 回填客户选择：根据 customerCode 匹配 customerId
      if (form.value.customerCode && customerOptions.value.length > 0) {
         const matched = customerOptions.value.find(c => c.customerCode === form.value.customerCode)
         if (matched) form.value.customerId = matched.id
      }
      open.value = true
      title.value = "修改生产订单"
   })
}

function submitForm() {
   proxy.$refs["orderRef"].validate(valid => {
      if (valid) {
         // 提交前确保客户信息已填充（从选择器同步）
         const submitData = { ...form.value }
         delete submitData.customerId  // 后端不需要 customerId
         if (submitData.id != undefined) {
            updateOrder(submitData).then(() => { proxy.$modal.msgSuccess("修改成功"); open.value = false; getList() })
         } else {
            addOrder(submitData).then(() => { proxy.$modal.msgSuccess("新增成功"); open.value = false; getList() })
         }
      }
   })
}

function handleDelete(row) {
   const orderIds = row.id || ids.value
   proxy.$modal.confirm('是否确认删除所选订单数据？').then(() => delOrder(orderIds)).then(() => { getList(); proxy.$modal.msgSuccess("删除成功") }).catch(() => {})
}

function handleRelease(row) {
   proxy.$modal.confirm('是否确认下发订单【' + row.orderCode + '】？').then(() => releaseOrder(row.id)).then(() => { getList(); proxy.$modal.msgSuccess("下发成功") }).catch(() => {})
}

function handleClose(row) {
   proxy.$modal.confirm('关闭订单将同时关闭未完成的工单，是否确认关闭订单【' + row.orderCode + '】？').then(() => closeOrder(row.id)).then(() => { getList(); proxy.$modal.msgSuccess("关闭成功") }).catch(() => {})
}

function handleDetail(row) {
   openDrawer(row)
}

function handleExport() {
   proxy.download("mes/production/order/export", { ...queryParams.value }, `order_${new Date().getTime()}.xlsx`)
}

getList()
</script>

<style scoped>
/* Design System: Liansu MES - Production Order Page */
/* Primary: #2563EB | CTA: #F97316 | Background: #EFF6FF | Text: #1E40AF */

.order-page { 
   min-height: 0; 
   background: #EFF6FF;
   padding: 16px;
}
.mb16 { margin-bottom: 16px; }
.mb8 { margin-bottom: 8px; }
.mt12 { margin-top: 12px; }

/* KPI Cards - Design System Compliant */
.kpi-card {
   background: white;
   border: 2px solid #E2E8F0;
   border-radius: 12px;
   padding: 20px;
   display: flex;
   align-items: center;
   gap: 14px;
   cursor: pointer;
   transition: all 200ms ease;
   box-shadow: 0 1px 2px rgba(0,0,0,0.05);
}
.kpi-card:hover {
   box-shadow: 0 4px 6px rgba(37,99,235,0.1);
   border-color: #2563EB;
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
   flex-shrink: 0;
   transition: transform 200ms ease;
}
.kpi-card:hover .kpi-icon {
   transform: scale(1.05);
}
.kpi-info { flex: 1; }
.kpi-label {
   font-size: 13px;
   color: #64748B;
   font-weight: 500;
}
.kpi-value {
   font-size: 24px;
   font-weight: 700;
   color: #1E40AF;
   line-height: 1.2;
   letter-spacing: -0.02em;
}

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

/* Progress text */
.progress-text {
   font-size: 12px;
   color: #64748B;
   margin-top: 2px;
}
.text-muted { color: #64748B; }

/* Status dot */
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
.dot-gray { background: #94A3B8; }
.dot-blue { background: #2563EB; }
.dot-green { background: #22C55E; }
.pulse { animation: pulse 2s infinite; }
@keyframes pulse { 0%, 100% { opacity: 1; } 50% { opacity: 0.4; } }

/* Table Enhancements */
.order-table { cursor: pointer; }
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
.progress-block { text-align: center; }
.remark-text {
   font-size: 14px;
   color: #1E40AF;
   line-height: 1.6;
   padding: 16px;
   background: #EFF6FF;
   border-radius: 8px;
   border-left: 4px solid #2563EB;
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
.order-dialog :deep(.el-divider) { margin: 16px 0; }

/* Select Option Row */
.select-option-row {
   display: flex; align-items: center; gap: 8px; width: 100%;
}
.opt-name { flex: 1; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.opt-code { font-size: 12px; color: #94A3B8; font-family: 'Courier New', monospace; flex-shrink: 0; }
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

/* Card Fade Transition */
.card-fade-enter-active, .card-fade-leave-active { transition: all 0.25s ease; }
.card-fade-enter-from, .card-fade-leave-to { opacity: 0; transform: translateY(-8px); max-height: 0; margin-bottom: 0; padding: 0 16px; overflow: hidden; }
.card-fade-enter-to, .card-fade-leave-from { opacity: 1; transform: translateY(0); max-height: 200px; }
</style>
