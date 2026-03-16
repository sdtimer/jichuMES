<template>
   <div class="app-container exec-page">
      <!-- Status Overview Cards -->
      <div class="status-overview">
         <div class="overview-card" v-for="oc in overviewCards" :key="oc.status"
            :class="[oc.cls, { active: queryParams.status === oc.status }]" @click="filterByStatus(oc.status)">
            <div class="oc-icon" :style="{ background: oc.iconBg, color: oc.iconColor }">
               <el-icon :size="24"><component :is="oc.icon" /></el-icon>
            </div>
            <div>
               <div class="oc-count">
                  <span v-if="oc.pulse" class="pulse-dot" :style="{ background: oc.iconColor }"></span>
                  {{ oc.count }}
               </div>
               <div class="oc-label">{{ oc.label }}</div>
            </div>
         </div>
      </div>

      <!-- Filter + View Toggle -->
      <div class="filter-bar">
         <span class="filter-label">筛选：</span>
         <el-input v-model="queryParams.woCode" placeholder="工单编码" clearable style="width: 160px" @keyup.enter="handleQuery" />
         <el-select v-model="queryParams.lineId" placeholder="全部产线" clearable style="width: 140px" @change="handleQuery">
            <el-option v-for="item in lineOptions" :key="item.id" :label="item.lineName" :value="item.id" />
         </el-select>
         <el-select v-model="queryParams.status" placeholder="全部状态" clearable style="width: 130px" @change="handleQuery">
            <el-option v-for="item in statusOptions" :key="item.value" :label="item.label" :value="item.value" />
         </el-select>
         <div style="flex:1"></div>
         <el-button-group class="view-toggle">
            <el-button :type="viewMode === 'card' ? 'primary' : ''" size="small" @click="viewMode = 'card'" icon="Grid" />
            <el-button :type="viewMode === 'table' ? 'primary' : ''" size="small" @click="viewMode = 'table'" icon="List" />
         </el-button-group>
         <el-button icon="Refresh" @click="resetQuery" size="small">重置</el-button>
      </div>

      <!-- Card View -->
      <div v-if="viewMode === 'card'" v-loading="loading" class="wo-cards">
         <div v-for="wo in workOrderList" :key="wo.id" class="wo-card" :class="'status-' + wo.status.toLowerCase()">
            <div class="wo-card-header">
               <span class="wo-card-code">{{ wo.woCode }}</span>
               <div class="status-cell">
                  <span class="status-dot" :class="getStatusDotClass(wo.status)"></span>
                  <el-tag :type="getStatusType(wo.status)" size="small">{{ getStatusLabel(wo.status) }}</el-tag>
               </div>
            </div>
            <div class="wo-card-body">
               <div class="wo-card-meta">
                  <div><div class="meta-label">物料</div><div class="meta-value">{{ wo.materialName }}</div></div>
                  <div><div class="meta-label">产线</div><div class="meta-value">{{ wo.lineName || '—' }}</div></div>
                  <div><div class="meta-label">操作员</div><div class="meta-value">{{ wo.operatorName || '—' }}</div></div>
                  <div>
                     <div class="meta-label">{{ wo.status === 'PAUSED' ? '暂停原因' : '计划量' }}</div>
                     <div class="meta-value" :style="wo.status === 'PAUSED' ? 'color:#EF4444' : ''">{{ wo.status === 'PAUSED' ? (wo.pauseReason || '未填写') : wo.plannedQty }}</div>
                  </div>
               </div>
               <div class="wo-card-progress" v-if="wo.plannedQty > 0 && wo.status !== 'DISPATCHED'">
                  <div class="progress-header">
                     <span class="text-muted">{{ wo.completedQty || 0 }} / {{ wo.plannedQty }}</span>
                     <span class="pct" :style="{ color: getProgressColor(wo) }">{{ getCompletionPct(wo) }}%</span>
                  </div>
                  <el-progress :percentage="getCompletionPct(wo)" :stroke-width="8" :color="getProgressColor(wo)" :show-text="false" />
               </div>
            </div>
            <div class="wo-card-footer">
               <el-button v-if="wo.status === 'DISPATCHED'" type="success" plain size="small" icon="VideoPlay" @click="handleStart(wo)" v-hasPermi="['mes:production:workorder:edit']">开始生产</el-button>
               <el-button v-if="wo.status === 'IN_PROGRESS'" type="warning" plain size="small" icon="VideoPause" @click="openPauseDialog(wo)" v-hasPermi="['mes:production:workorder:edit']">暂停</el-button>
               <el-button v-if="wo.status === 'PAUSED'" type="primary" plain size="small" icon="VideoPlay" @click="handleResume(wo)" v-hasPermi="['mes:production:workorder:edit']">恢复</el-button>
               <el-button v-if="wo.status === 'IN_PROGRESS' || wo.status === 'PAUSED'" type="success" plain size="small" icon="CircleCheck" @click="openCompleteDialog(wo)" v-hasPermi="['mes:production:workorder:edit']">完工</el-button>
               <el-button v-if="wo.status === 'IN_PROGRESS' || wo.status === 'PAUSED'" plain size="small" icon="Tickets" @click="openReportDialog(wo)">报工</el-button>
            </div>
         </div>
         <el-empty v-if="!loading && workOrderList.length === 0" description="暂无待执行工单" />
      </div>

      <!-- Table View -->
      <el-table v-if="viewMode === 'table'" v-loading="loading" :data="workOrderList">
         <el-table-column label="工单编码" align="center" prop="woCode" min-width="140">
            <template #default="scope"><span class="code-text">{{ scope.row.woCode }}</span></template>
         </el-table-column>
         <el-table-column label="物料" align="center" prop="materialName" min-width="120" show-overflow-tooltip />
         <el-table-column label="产线" align="center" prop="lineName" width="100" />
         <el-table-column label="操作员" align="center" prop="operatorName" width="90" />
         <el-table-column label="计划量" align="center" prop="plannedQty" width="80" />
         <el-table-column label="进度" align="center" min-width="130">
            <template #default="scope">
               <div v-if="scope.row.plannedQty > 0">
                  <el-progress :percentage="getCompletionPct(scope.row)" :stroke-width="6" :color="getProgressColor(scope.row)" />
                  <span class="progress-text">{{ getCompletionPct(scope.row) }}%</span>
               </div>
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
         <el-table-column label="实际开始" align="center" prop="actualStart" width="150">
            <template #default="scope"><span>{{ parseTime(scope.row.actualStart) || '—' }}</span></template>
         </el-table-column>
         <el-table-column label="操作" width="280" align="center" class-name="small-padding fixed-width">
            <template #default="scope">
               <el-button link type="success" icon="VideoPlay" @click="handleStart(scope.row)" v-if="scope.row.status === 'DISPATCHED'" v-hasPermi="['mes:production:workorder:edit']">开始</el-button>
               <el-button link type="warning" icon="VideoPause" @click="openPauseDialog(scope.row)" v-if="scope.row.status === 'IN_PROGRESS'" v-hasPermi="['mes:production:workorder:edit']">暂停</el-button>
               <el-button link type="primary" icon="VideoPlay" @click="handleResume(scope.row)" v-if="scope.row.status === 'PAUSED'" v-hasPermi="['mes:production:workorder:edit']">恢复</el-button>
               <el-button link type="success" icon="CircleCheck" @click="openCompleteDialog(scope.row)" v-if="scope.row.status === 'IN_PROGRESS' || scope.row.status === 'PAUSED'" v-hasPermi="['mes:production:workorder:edit']">完工</el-button>
               <el-button link type="primary" icon="Tickets" @click="openReportDialog(scope.row)" v-if="scope.row.status === 'IN_PROGRESS' || scope.row.status === 'PAUSED'">报工</el-button>
            </template>
         </el-table-column>
      </el-table>

      <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

      <!-- Pause Dialog -->
      <el-dialog title="暂停生产" v-model="pauseDialogVisible" width="500px" append-to-body>
         <el-alert type="warning" :closable="false" class="mb16">
            <template #title><strong>{{ currentWo?.woCode }}</strong> · {{ currentWo?.materialName }} · 当前进度: {{ getCompletionPct(currentWo) }}%</template>
         </el-alert>
         <el-form label-width="80px">
            <el-form-item label="暂停原因" required>
               <el-input v-model="pauseReason" type="textarea" :rows="3" placeholder="请输入暂停原因（如：设备故障、物料不足等）" />
            </el-form-item>
         </el-form>
         <template #footer>
            <el-button @click="pauseDialogVisible = false">取消</el-button>
            <el-button type="warning" @click="submitPause" :disabled="!pauseReason">确认暂停</el-button>
         </template>
      </el-dialog>

      <!-- Complete Dialog -->
      <el-dialog title="完工确认" v-model="completeDialogVisible" width="600px" append-to-body>
         <el-alert type="info" :closable="false" class="mb16">
            <template #title><strong>{{ currentWo?.woCode }}</strong> · {{ currentWo?.materialName }} · 已完成: {{ currentWo?.completedQty || 0 }}/{{ currentWo?.plannedQty }} ({{ getCompletionPct(currentWo) }}%)</template>
         </el-alert>
         <p style="font-size:14px;color:#64748B;margin-bottom:16px">可选填最终报工数据：</p>
         <el-form ref="completeFormRef" :model="completeForm" label-width="80px">
            <el-row :gutter="16">
               <el-col :span="8"><el-form-item label="产出数量"><el-input-number v-model="completeForm.outputQty" :min="0" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-col>
               <el-col :span="8"><el-form-item label="良品数"><el-input-number v-model="completeForm.goodQty" :min="0" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-col>
               <el-col :span="8"><el-form-item label="不良数"><el-input-number v-model="completeForm.defectQty" :min="0" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-col>
            </el-row>
            <el-row :gutter="16">
               <el-col :span="12"><el-form-item label="重量(kg)"><el-input-number v-model="completeForm.weight" :min="0" :precision="3" controls-position="right" style="width:100%" /></el-form-item></el-col>
               <el-col :span="12"><el-form-item label="长度(m)"><el-input-number v-model="completeForm.length" :min="0" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-col>
            </el-row>
         </el-form>
         <template #footer>
            <el-button @click="completeDialogVisible = false">取消</el-button>
            <el-button type="success" @click="submitComplete">确认完工</el-button>
         </template>
      </el-dialog>

      <!-- Report Dialog (inline, no page jump) -->
      <el-dialog title="提交报工" v-model="reportDialogVisible" width="640px" append-to-body>
         <el-alert type="info" :closable="false" class="mb16">
            <template #title>
               <strong>{{ currentWo?.woCode }}</strong> · {{ currentWo?.materialName }} · {{ currentWo?.lineName }}
               · 进度: {{ currentWo?.completedQty || 0 }}/{{ currentWo?.plannedQty }}
               · 剩余可报: <strong style="color:#F97316">{{ getRemainingQty(currentWo) }}</strong>
            </template>
         </el-alert>
         <el-form ref="reportFormRef" :model="reportForm" :rules="reportRules" label-width="80px">
            <el-row :gutter="16">
               <el-col :span="8"><el-form-item label="产出数量" prop="outputQty"><el-input-number v-model="reportForm.outputQty" :min="0.01" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-col>
               <el-col :span="8"><el-form-item label="良品数" prop="goodQty"><el-input-number v-model="reportForm.goodQty" :min="0" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-col>
               <el-col :span="8"><el-form-item label="不良数" prop="defectQty"><el-input-number v-model="reportForm.defectQty" :min="0" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-col>
            </el-row>
            <el-row :gutter="16">
               <el-col :span="12"><el-form-item label="重量(kg)"><el-input-number v-model="reportForm.weight" :min="0" :precision="3" controls-position="right" style="width:100%" /></el-form-item></el-col>
               <el-col :span="12"><el-form-item label="长度(m)"><el-input-number v-model="reportForm.length" :min="0" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-col>
            </el-row>
            <el-row :gutter="16">
               <el-col :span="12">
                  <el-form-item label="报工类型">
                     <el-radio-group v-model="reportForm.reportType">
                        <el-radio label="NORMAL">正常报工</el-radio>
                        <el-radio label="SUPPLEMENT">补报</el-radio>
                     </el-radio-group>
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="数据来源">
                     <el-radio-group v-model="reportForm.dataSource">
                        <el-radio label="MANUAL">手动</el-radio>
                        <el-radio label="IOT">IOT</el-radio>
                     </el-radio-group>
                  </el-form-item>
               </el-col>
            </el-row>
            <el-form-item label="备注"><el-input v-model="reportForm.remark" type="textarea" placeholder="请输入内容" /></el-form-item>
         </el-form>
         <!-- Progress Preview -->
         <div class="progress-preview" v-if="currentWo">
            <div class="pp-title">报工后工单进度预览</div>
            <div class="pp-row">
               <div class="pp-bar">
                  <div style="display:flex;justify-content:space-between;font-size:12px;color:#94A3B8;margin-bottom:4px">
                     <span>当前: {{ currentWo.completedQty || 0 }}</span>
                     <span>报工后: <strong>{{ (currentWo.completedQty || 0) + (reportForm.outputQty || 0) }}</strong> / {{ currentWo.plannedQty }}</span>
                  </div>
                  <el-progress :percentage="getPreviewPct()" :stroke-width="8" :color="'#22C55E'" :show-text="false" />
               </div>
               <div class="pp-pct">{{ getPreviewPct() }}%</div>
            </div>
         </div>
         <template #footer>
            <el-button @click="reportDialogVisible = false">取消</el-button>
            <el-button type="primary" @click="submitReport">提交报工</el-button>
         </template>
      </el-dialog>
   </div>
</template>

<script setup name="Execution">
import { listWorkOrder, startWorkOrder, pauseWorkOrder, resumeWorkOrder, completeWorkOrder } from "@/api/mes/production/workorder"
import { addReport } from "@/api/mes/production/report"

const { proxy } = getCurrentInstance()
const router = useRouter()

const workOrderList = ref([])
const loading = ref(true)
const total = ref(0)
const viewMode = ref('card')
const lineOptions = ref([])

const currentWo = ref(null)
const pauseDialogVisible = ref(false)
const pauseReason = ref('')
const completeDialogVisible = ref(false)
const completeForm = ref({ outputQty: 0, goodQty: 0, defectQty: 0, weight: 0, length: 0 })
const reportDialogVisible = ref(false)
const reportForm = ref({ outputQty: undefined, goodQty: undefined, defectQty: undefined, weight: undefined, length: undefined, reportType: 'NORMAL', dataSource: 'MANUAL', remark: '' })
const reportRules = { outputQty: [{ required: true, message: "产出数量不能为空", trigger: "blur" }] }

const statusOptions = [
   { value: 'DISPATCHED', label: '已派工' },
   { value: 'IN_PROGRESS', label: '生产中' },
   { value: 'PAUSED', label: '已暂停' }
]

const overviewCards = computed(() => {
   const counts = { DISPATCHED: 0, IN_PROGRESS: 0, PAUSED: 0 }
   workOrderList.value.forEach(wo => { if (counts[wo.status] !== undefined) counts[wo.status]++ })
   return [
      { status: 'DISPATCHED', label: '待开始', count: counts.DISPATCHED, cls: 'dispatched', icon: 'Clock', iconBg: '#EFF6FF', iconColor: '#3B82F6', pulse: false },
      { status: 'IN_PROGRESS', label: '生产中', count: counts.IN_PROGRESS, cls: 'running', icon: 'VideoPlay', iconBg: '#F0FDF4', iconColor: '#22C55E', pulse: true },
      { status: 'PAUSED', label: '已暂停', count: counts.PAUSED, cls: 'paused', icon: 'VideoPause', iconBg: '#FFF7ED', iconColor: '#F97316', pulse: false },
   ]
})

const data = reactive({
   queryParams: {
      pageNum: 1, pageSize: 20,
      woCode: undefined, lineId: undefined, status: undefined
   }
})

const { queryParams } = toRefs(data)

function getStatusType(status) {
   const map = { 'CREATED': 'info', 'DISPATCHED': 'warning', 'IN_PROGRESS': 'primary', 'PAUSED': '', 'COMPLETED': 'success', 'CLOSED': 'danger' }
   return map[status] || 'info'
}

function getStatusLabel(status) {
   const map = { 'CREATED': '新建', 'DISPATCHED': '已派工', 'IN_PROGRESS': '生产中', 'PAUSED': '已暂停', 'COMPLETED': '已完工', 'CLOSED': '已关闭' }
   return map[status] || status
}

function getStatusDotClass(status) {
   const map = { 'DISPATCHED': 'dot-blue', 'IN_PROGRESS': 'dot-green pulse', 'PAUSED': 'dot-orange' }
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

function getRemainingQty(wo) {
   if (!wo || !wo.plannedQty) return 0
   return Math.max(0, wo.plannedQty - (wo.completedQty || 0))
}

function getPreviewPct() {
   if (!currentWo.value || !currentWo.value.plannedQty) return 0
   const after = (currentWo.value.completedQty || 0) + (reportForm.value.outputQty || 0)
   return Math.min(100, Math.round(after / currentWo.value.plannedQty * 100))
}

function getList() {
   loading.value = true
   listWorkOrder(queryParams.value).then(response => {
      workOrderList.value = response.rows
      total.value = response.total
      loading.value = false
   })
}

function getLineOptions() {
   import("@/api/mes/basedata/line").then(module => {
      module.listLine({ pageNum: 1, pageSize: 1000, status: 1 }).then(response => {
         lineOptions.value = response.rows
      })
   })
}

function handleQuery() { queryParams.value.pageNum = 1; getList() }
function resetQuery() { queryParams.value = { pageNum: 1, pageSize: 20, woCode: undefined, lineId: undefined, status: undefined }; getList() }

function filterByStatus(status) {
   queryParams.value.status = queryParams.value.status === status ? undefined : status
   handleQuery()
}

function handleStart(row) {
   proxy.$modal.confirm('确认开始生产工单【' + row.woCode + '】？开始后订单状态将自动变更为"生产中"。').then(() => startWorkOrder(row.id)).then(() => { getList(); proxy.$modal.msgSuccess("已开始生产") }).catch(() => {})
}

function openPauseDialog(row) {
   currentWo.value = row
   pauseReason.value = ''
   pauseDialogVisible.value = true
}

function submitPause() {
   pauseWorkOrder(currentWo.value.id).then(() => {
      pauseDialogVisible.value = false
      getList()
      proxy.$modal.msgSuccess("已暂停")
   })
}

function handleResume(row) {
   proxy.$modal.confirm('是否确认恢复工单【' + row.woCode + '】？').then(() => resumeWorkOrder(row.id)).then(() => { getList(); proxy.$modal.msgSuccess("已恢复生产") }).catch(() => {})
}

function openCompleteDialog(row) {
   currentWo.value = row
   completeForm.value = { outputQty: 0, goodQty: 0, defectQty: 0, weight: 0, length: 0 }
   completeDialogVisible.value = true
}

function submitComplete() {
   completeWorkOrder(currentWo.value.id).then(() => {
      completeDialogVisible.value = false
      getList()
      proxy.$modal.msgSuccess("完工成功")
   })
}

function openReportDialog(row) {
   currentWo.value = row
   reportForm.value = { woId: row.id, outputQty: undefined, goodQty: undefined, defectQty: undefined, weight: undefined, length: undefined, reportType: 'NORMAL', dataSource: 'MANUAL', remark: '' }
   reportDialogVisible.value = true
}

function submitReport() {
   proxy.$refs["reportFormRef"].validate(valid => {
      if (valid) {
         addReport(reportForm.value).then(() => {
            reportDialogVisible.value = false
            getList()
            proxy.$modal.msgSuccess("报工成功")
         })
      }
   })
}

onMounted(() => {
   getList()
   getLineOptions()
})

</script>

<style scoped>
/* Design System: Liansu MES - Production Execution Page */
/* Primary: #2563EB | CTA: #F97316 | Background: #EFF6FF | Text: #1E40AF */

.exec-page {
   min-height: 0;
   background: #EFF6FF;
   padding: 16px;
}
.mb16 { margin-bottom: 16px; }

/* Status Overview - Design System Compliant */
.status-overview {
   display: flex;
   gap: 16px;
   margin-bottom: 16px;
   flex-wrap: wrap;
}
.overview-card {
   display: flex;
   align-items: center;
   gap: 14px;
   padding: 20px;
   background: white;
   border: 2px solid #E2E8F0;
   border-radius: 12px;
   cursor: pointer;
   transition: all 200ms ease;
   flex: 1;
   min-width: 200px;
   box-shadow: 0 1px 2px rgba(0,0,0,0.05);
}
.overview-card:hover {
   box-shadow: 0 4px 6px rgba(37,99,235,0.1);
   border-color: #2563EB;
   transform: translateY(-2px);
}
.overview-card.active {
   border-color: #2563EB;
   background: #EFF6FF;
   box-shadow: 0 4px 6px rgba(37,99,235,0.15);
}
.oc-icon {
   width: 52px;
   height: 52px;
   border-radius: 12px;
   display: flex;
   align-items: center;
   justify-content: center;
   transition: transform 200ms ease;
}
.overview-card:hover .oc-icon {
   transform: scale(1.05);
}
.oc-count {
   font-size: 28px;
   font-weight: 700;
   color: #1E40AF;
   display: flex;
   align-items: center;
   letter-spacing: -0.02em;
}
.oc-label {
   font-size: 13px;
   color: #64748B;
   font-weight: 500;
}

.pulse-dot {
   display: inline-block;
   width: 8px;
   height: 8px;
   border-radius: 50%;
   margin-right: 6px;
   animation: pulse 2s infinite;
}
@keyframes pulse { 0%,100% { opacity:1; } 50% { opacity:0.4; } }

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
}

/* Card View */
.wo-cards { display: grid; grid-template-columns: repeat(auto-fill, minmax(380px, 1fr)); gap: 16px; }
.wo-card {
   background: #fff; border: 1px solid #E2E8F0; border-radius: 12px; overflow: hidden;
   transition: all 0.2s ease; border-left: 4px solid transparent;
}
.wo-card:hover { box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1); }
.wo-card.status-dispatched { border-left-color: #3B82F6; }
.wo-card.status-in_progress { border-left-color: #22C55E; }
.wo-card.status-paused { border-left-color: #F97316; }

.wo-card-header { padding: 16px 20px; display: flex; align-items: center; justify-content: space-between; }
.wo-card-code { font-family: 'Courier New', monospace; font-size: 14px; font-weight: 600; }
.wo-card-body { padding: 0 20px 16px; }
.wo-card-meta { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; font-size: 13px; margin-bottom: 12px; }
.meta-label { color: #94A3B8; font-size: 11px; }
.meta-value { font-weight: 500; color: #334155; }
.wo-card-progress { margin-bottom: 4px; }
.progress-header { display: flex; justify-content: space-between; font-size: 12px; margin-bottom: 4px; }
.pct { font-weight: 700; }
.wo-card-footer { padding: 12px 20px; border-top: 1px solid #E2E8F0; display: flex; gap: 8px; flex-wrap: wrap; }

/* Status */
.status-cell { display: flex; align-items: center; gap: 6px; }
.status-dot { width: 8px; height: 8px; border-radius: 50%; flex-shrink: 0; }
.dot-gray { background: #94A3B8; }
.dot-blue { background: #3B82F6; }
.dot-green { background: #22C55E; }
.dot-orange { background: #F97316; }
.pulse { animation: pulse 2s infinite; }

.code-text { font-family: 'Courier New', monospace; font-size: 13px; }
.progress-text { font-size: 12px; color: #94A3B8; margin-top: 2px; }
.text-muted { color: #94A3B8; }

/* Progress Preview */
.progress-preview {
   background: #F8FAFC; border: 1px solid #E2E8F0; border-radius: 8px;
   padding: 12px 16px; margin-top: 16px;
}
.pp-title { font-size: 12px; color: #94A3B8; margin-bottom: 8px; }
.pp-row { display: flex; align-items: center; gap: 12px; }
.pp-bar { flex: 1; }
.pp-pct { font-size: 18px; font-weight: 700; color: #22C55E; }
</style>
