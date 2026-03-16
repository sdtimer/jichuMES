<template>
   <div class="app-container report-page">
      <!-- KPI Cards -->
      <el-row :gutter="16" class="mb16">
         <el-col :span="8">
            <div class="kpi-card">
               <div class="kpi-icon" style="background:#EFF6FF;color:#3B82F6"><el-icon :size="20"><Tickets /></el-icon></div>
               <div class="kpi-info"><div class="kpi-label">今日报工次数</div><div class="kpi-value">{{ todayStats.count }}</div></div>
            </div>
         </el-col>
         <el-col :span="8">
            <div class="kpi-card">
               <div class="kpi-icon" style="background:#FFF7ED;color:#F97316"><el-icon :size="20"><Box /></el-icon></div>
               <div class="kpi-info"><div class="kpi-label">今日总产出</div><div class="kpi-value">{{ todayStats.output }} <span class="kpi-unit">m</span></div></div>
            </div>
         </el-col>
         <el-col :span="8">
            <div class="kpi-card">
               <div class="kpi-icon" style="background:#F0FDF4;color:#22C55E"><el-icon :size="20"><CircleCheck /></el-icon></div>
               <div class="kpi-info"><div class="kpi-label">今日良品率</div><div class="kpi-value">{{ todayStats.goodRate }}<span class="kpi-unit">%</span></div></div>
            </div>
         </el-col>
      </el-row>

      <!-- Toolbar -->
      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['mes:production:report:add']">报工</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['mes:production:report:export']">导出</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <!-- Filter Bar -->
      <div class="filter-bar" v-show="showSearch">
         <span class="filter-label">筛选：</span>
         <el-input v-model="queryParams.reportCode" placeholder="报工编码" clearable style="width: 160px" @keyup.enter="handleQuery" />
         <el-input v-model="queryParams.woCode" placeholder="工单编码" clearable style="width: 160px" @keyup.enter="handleQuery" />
         <el-select v-model="queryParams.reportType" placeholder="全部类型" clearable style="width: 120px" @change="handleQuery">
            <el-option label="正常报工" value="NORMAL" />
            <el-option label="补报" value="SUPPLEMENT" />
         </el-select>
         <el-select v-model="queryParams.dataSource" placeholder="全部来源" clearable style="width: 120px" @change="handleQuery">
            <el-option label="手动" value="MANUAL" />
            <el-option label="IOT" value="IOT" />
         </el-select>
         <el-date-picker v-model="queryDateRange" type="daterange" range-separator="~" start-placeholder="开始" end-placeholder="结束" style="width: 260px" value-format="YYYY-MM-DD" @change="handleQuery" />
         <el-button icon="Refresh" @click="resetQuery" style="margin-left:auto">重置</el-button>
      </div>

      <!-- Work Order Info Banner -->
      <el-alert v-if="woInfo" :title="'工单: ' + woInfo" type="info" :closable="true" class="mb12" @close="clearWoFilter" />

      <el-table v-loading="loading" :data="reportList">
         <el-table-column label="报工编码" align="center" prop="reportCode" min-width="140">
            <template #default="scope"><span class="code-text">{{ scope.row.reportCode }}</span></template>
         </el-table-column>
         <el-table-column label="工单编码" align="center" prop="woCode" min-width="140">
            <template #default="scope"><span class="code-text">{{ scope.row.woCode }}</span></template>
         </el-table-column>
         <el-table-column label="操作员" align="center" prop="operatorName" width="90" />
         <el-table-column label="报工类型" align="center" prop="reportType" width="90">
            <template #default="scope">
               <el-tag :type="scope.row.reportType === 'NORMAL' ? '' : 'warning'" size="small">
                  {{ scope.row.reportType === 'NORMAL' ? '正常' : '补报' }}
               </el-tag>
            </template>
         </el-table-column>
         <el-table-column label="产出" align="center" prop="outputQty" width="80" />
         <el-table-column label="良品" align="center" prop="goodQty" width="70">
            <template #default="scope"><span style="color:#22C55E;font-weight:600">{{ scope.row.goodQty }}</span></template>
         </el-table-column>
         <el-table-column label="不良" align="center" prop="defectQty" width="70">
            <template #default="scope"><span style="color:#EF4444;font-weight:600">{{ scope.row.defectQty }}</span></template>
         </el-table-column>
         <el-table-column label="单位" align="center" prop="unit" width="60" />
         <el-table-column label="重量(kg)" align="center" prop="weight" width="90" />
         <el-table-column label="长度(m)" align="center" prop="length" width="90" />
         <el-table-column label="数据来源" align="center" prop="dataSource" width="90">
            <template #default="scope">
               <el-tag :type="scope.row.dataSource === 'MANUAL' ? 'info' : 'success'" size="small">
                  {{ scope.row.dataSource === 'MANUAL' ? '手动' : '自动' }}
               </el-tag>
            </template>
         </el-table-column>
         <el-table-column label="报工时间" align="center" prop="reportTime" width="160">
            <template #default="scope">
               <span>{{ parseTime(scope.row.reportTime) }}</span>
            </template>
         </el-table-column>
         <el-table-column label="备注" align="center" prop="remark" min-width="120" show-overflow-tooltip />
      </el-table>

      <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

      <!-- 报工对话框 (Enhanced) -->
      <el-dialog title="提交报工" v-model="open" width="640px" append-to-body>
         <el-form ref="reportRef" :model="form" :rules="rules" label-width="80px">
            <el-form-item label="工单" prop="woId">
               <el-select v-model="form.woId" placeholder="请选择工单" filterable style="width: 100%" @change="onWoChange">
                  <el-option v-for="item in woOptions" :key="item.id" :label="item.woCode + ' - ' + item.materialName" :value="item.id" />
               </el-select>
            </el-form-item>
         </el-form>
         <!-- Context Banner -->
         <el-alert v-if="selectedWo" type="info" :closable="false" class="mb16">
            <template #title>
               <strong>{{ selectedWo.woCode }}</strong> · {{ selectedWo.materialName }} · {{ selectedWo.lineName }}
               · 进度: {{ selectedWo.completedQty || 0 }}/{{ selectedWo.plannedQty }}
               · 剩余可报: <strong style="color:#F97316">{{ Math.max(0, selectedWo.plannedQty - (selectedWo.completedQty || 0)) }}</strong>
            </template>
         </el-alert>
         <el-form ref="reportRef2" :model="form" :rules="rules" label-width="80px">
            <el-row :gutter="16">
               <el-col :span="8"><el-form-item label="产出数量" prop="outputQty"><el-input-number v-model="form.outputQty" :min="0.01" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-col>
               <el-col :span="8"><el-form-item label="良品数"><el-input-number v-model="form.goodQty" :min="0" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-col>
               <el-col :span="8"><el-form-item label="不良数"><el-input-number v-model="form.defectQty" :min="0" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-col>
            </el-row>
            <el-row :gutter="16">
               <el-col :span="12"><el-form-item label="重量(kg)"><el-input-number v-model="form.weight" :min="0" :precision="3" controls-position="right" style="width:100%" /></el-form-item></el-col>
               <el-col :span="12"><el-form-item label="长度(m)"><el-input-number v-model="form.length" :min="0" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-col>
            </el-row>
            <el-row :gutter="16">
               <el-col :span="12">
                  <el-form-item label="报工类型">
                     <el-radio-group v-model="form.reportType">
                        <el-radio label="NORMAL">正常报工</el-radio>
                        <el-radio label="SUPPLEMENT">补报</el-radio>
                     </el-radio-group>
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="数据来源">
                     <el-radio-group v-model="form.dataSource">
                        <el-radio label="MANUAL">手动</el-radio>
                        <el-radio label="IOT">IOT</el-radio>
                     </el-radio-group>
                  </el-form-item>
               </el-col>
            </el-row>
            <el-form-item label="备注"><el-input v-model="form.remark" type="textarea" placeholder="请输入内容" /></el-form-item>
         </el-form>
         <!-- Progress Preview -->
         <div class="progress-preview" v-if="selectedWo">
            <div class="pp-title">报工后工单进度预览</div>
            <div class="pp-row">
               <div class="pp-bar">
                  <div style="display:flex;justify-content:space-between;font-size:12px;color:#94A3B8;margin-bottom:4px">
                     <span>当前: {{ selectedWo.completedQty || 0 }}</span>
                     <span>报工后: <strong>{{ (selectedWo.completedQty || 0) + (form.outputQty || 0) }}</strong> / {{ selectedWo.plannedQty }}</span>
                  </div>
                  <el-progress :percentage="getPreviewPct()" :stroke-width="8" color="#22C55E" :show-text="false" />
               </div>
               <div class="pp-pct">{{ getPreviewPct() }}%</div>
            </div>
         </div>
         <template #footer>
            <el-button @click="open = false">取消</el-button>
            <el-button type="primary" @click="submitForm">提交报工</el-button>
         </template>
      </el-dialog>
   </div>
</template>

<script setup name="WorkReport">
import { listReport, addReport } from "@/api/mes/production/report"
import { listWorkOrder } from "@/api/mes/production/workorder"
import { Tickets, Box, CircleCheck } from '@element-plus/icons-vue'

const { proxy } = getCurrentInstance()
const route = useRoute()

const reportList = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const total = ref(0)
const woInfo = ref("")
const woOptions = ref([])
const selectedWo = ref(null)
const queryDateRange = ref(null)

const todayStats = computed(() => {
   let count = 0, output = 0, good = 0, total = 0
   reportList.value.forEach(r => {
      count++
      output += (r.outputQty || 0)
      good += (r.goodQty || 0)
      total += (r.outputQty || 0)
   })
   return {
      count,
      output: output.toFixed(0),
      goodRate: total > 0 ? (good / total * 100).toFixed(1) : '0.0'
   }
})

const data = reactive({
   form: {},
   queryParams: {
      pageNum: 1, pageSize: 10,
      reportCode: undefined, woCode: undefined, woId: undefined, reportType: undefined, dataSource: undefined
   },
   rules: {
      woId: [{ required: true, message: "请选择工单", trigger: "change" }],
      outputQty: [{ required: true, message: "产出数量不能为空", trigger: "blur" }],
   }
})

const { queryParams, form, rules } = toRefs(data)

function getList() {
   loading.value = true
   if (queryDateRange.value && queryDateRange.value.length === 2) {
      queryParams.value.params = {
         beginTime: queryDateRange.value[0] + " 00:00:00",
         endTime: queryDateRange.value[1] + " 23:59:59"
      }
   } else {
      queryParams.value.params = {}
   }
   listReport(queryParams.value).then(response => {
      reportList.value = response.rows
      total.value = response.total
      loading.value = false
   })
}

function getWoOptions() {
   listWorkOrder({ pageNum: 1, pageSize: 1000, status: 'IN_PROGRESS' }).then(response => {
      woOptions.value = response.rows || []
   })
}

function onWoChange(woId) {
   selectedWo.value = woOptions.value.find(w => w.id === woId) || null
}

function getPreviewPct() {
   if (!selectedWo.value || !selectedWo.value.plannedQty) return 0
   const after = (selectedWo.value.completedQty || 0) + (form.value.outputQty || 0)
   return Math.min(100, Math.round(after / selectedWo.value.plannedQty * 100))
}

function reset() {
   form.value = {
      woId: queryParams.value.woId || undefined,
      outputQty: undefined, goodQty: undefined, defectQty: undefined,
      weight: undefined, length: undefined,
      reportType: 'NORMAL', dataSource: 'MANUAL', remark: undefined
   }
   selectedWo.value = null
   proxy.resetForm("reportRef")
}

function handleQuery() { queryParams.value.pageNum = 1; getList() }
function resetQuery() { queryParams.value = { pageNum: 1, pageSize: 10, reportCode: undefined, woCode: undefined, woId: undefined, reportType: undefined, dataSource: undefined }; queryDateRange.value = null; woInfo.value = ""; getList() }

function clearWoFilter() {
   queryParams.value.woId = undefined
   woInfo.value = ""
   handleQuery()
}

function handleAdd() {
   reset()
   getWoOptions()
   if (queryParams.value.woId) {
      form.value.woId = queryParams.value.woId
      onWoChange(queryParams.value.woId)
   }
   open.value = true
}

function submitForm() {
   proxy.$refs["reportRef"].validate(valid => {
      if (valid) {
         addReport(form.value).then(() => {
            proxy.$modal.msgSuccess("报工成功")
            open.value = false
            getList()
         })
      }
   })
}

function handleExport() {
   proxy.download("mes/production/report/export", { ...queryParams.value }, `report_${new Date().getTime()}.xlsx`)
}

if (route.query.woId) {
   queryParams.value.woId = route.query.woId
   woInfo.value = route.query.woCode || ''
}

getList()
</script>

<style scoped>
/* Design System: Liansu MES - Work Report Page */
/* Primary: #2563EB | CTA: #F97316 | Background: #EFF6FF | Text: #1E40AF */

.report-page {
   background: #EFF6FF;
   padding: 16px;
}
.mb8 { margin-bottom: 8px; }
.mb12 { margin-bottom: 12px; }
.mb16 { margin-bottom: 16px; }

/* KPI Cards - Design System Compliant */
.kpi-card {
   background: white;
   border: 2px solid #E2E8F0;
   border-radius: 12px;
   padding: 20px;
   display: flex;
   align-items: center;
   gap: 14px;
   transition: all 200ms ease;
   box-shadow: 0 1px 2px rgba(0,0,0,0.05);
}
.kpi-card:hover {
   box-shadow: 0 4px 6px rgba(37,99,235,0.1);
   border-color: #2563EB;
   transform: translateY(-2px);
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
.kpi-unit {
   font-size: 14px;
   font-weight: 400;
   color: #64748B;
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

/* Table Enhancements */
:deep(.el-table) {
   border-radius: 12px;
   overflow: hidden;
   box-shadow: 0 1px 2px rgba(0,0,0,0.05);
}
:deep(.el-table__row) {
   transition: background-color 150ms ease;
}
:deep(.el-table__row:hover) {
   background-color: #EFF6FF !important;
}

/* Progress Preview */
.progress-preview {
   background: #EFF6FF;
   border: 1px solid #E2E8F0;
   border-radius: 8px;
   padding: 16px;
   margin-top: 16px;
   border-left: 4px solid #2563EB;
}
.pp-title {
   font-size: 12px;
   color: #64748B;
   margin-bottom: 8px;
   font-weight: 600;
}
.pp-row {
   display: flex;
   align-items: center;
   gap: 12px;
}
.pp-bar { flex: 1; }
.pp-pct {
   font-size: 18px;
   font-weight: 700;
   color: #22C55E;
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
</style>
