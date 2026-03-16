<template>
   <div class="app-container emp-page">
      <!-- Toolbar -->
      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['mes:basedata:employee:add']">新增员工</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['mes:basedata:employee:export']">导出</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <!-- Stats Row -->
      <div class="stats-row">
         <div class="stat-mini">
            <div class="sm-icon" style="background:#DBEAFE;color:#2563EB"><el-icon :size="18"><User /></el-icon></div>
            <div class="sm-info">
               <div class="sm-label">员工总数</div>
               <div class="sm-value">{{ total }}</div>
               <div class="sm-sub">在职 {{ employeeList.filter(e => e.status === 1).length }} · 停用 {{ employeeList.filter(e => e.status === 0).length }}</div>
            </div>
         </div>
         <div class="stat-mini">
            <div class="sm-icon" style="background:#DBEAFE;color:#2563EB"><el-icon :size="18"><SetUp /></el-icon></div>
            <div class="sm-info">
               <div class="sm-label">操作员</div>
               <div class="sm-value">{{ employeeList.filter(e => e.position === 'OPERATOR').length }}</div>
               <div class="sm-sub">OPERATOR</div>
            </div>
         </div>
         <div class="stat-mini">
            <div class="sm-icon" style="background:#FEF3C7;color:#D97706"><el-icon :size="18"><Document /></el-icon></div>
            <div class="sm-info">
               <div class="sm-label">质检员</div>
               <div class="sm-value">{{ employeeList.filter(e => e.position === 'INSPECTOR').length }}</div>
               <div class="sm-sub">INSPECTOR</div>
            </div>
         </div>
         <div class="stat-mini">
            <div class="sm-icon" style="background:#F3E8FF;color:#9333EA"><el-icon :size="18"><Avatar /></el-icon></div>
            <div class="sm-info">
               <div class="sm-label">主管</div>
               <div class="sm-value">{{ employeeList.filter(e => e.position === 'SUPERVISOR').length }}</div>
               <div class="sm-sub">SUPERVISOR</div>
            </div>
         </div>
      </div>

      <!-- Filter Bar -->
      <div class="filter-bar">
         <span class="filter-label">筛选：</span>
         <el-input v-model="queryParams.empCode" placeholder="搜索员工编号/姓名" clearable style="width: 200px" @keyup.enter="handleQuery" />
         <el-select v-model="queryParams.workshopId" placeholder="全部车间" clearable style="width: 160px" @change="handleQuery">
            <el-option v-for="item in workshopOptions" :key="item.id" :label="item.workshopName" :value="item.id" />
         </el-select>
         <el-select v-model="queryParams.shiftId" placeholder="全部班次" clearable style="width: 140px" @change="handleQuery">
            <el-option v-for="item in shiftOptions" :key="item.id" :label="item.shiftName" :value="item.id" />
         </el-select>
         <el-select v-model="queryParams.position" placeholder="全部岗位" clearable style="width: 140px" @change="handleQuery">
            <el-option label="操作员" value="OPERATOR" />
            <el-option label="质检员" value="INSPECTOR" />
            <el-option label="主管" value="SUPERVISOR" />
         </el-select>
         <el-select v-model="queryParams.status" placeholder="全部状态" clearable style="width: 120px" @change="handleQuery">
            <el-option :key="1" label="正常" :value="1" />
            <el-option :key="0" label="停用" :value="0" />
         </el-select>
         <el-button icon="Refresh" @click="resetQuery" style="margin-left:auto">重置</el-button>
      </div>

      <!-- Employee Table -->
      <div class="table-card">
         <div class="table-header">
            <span class="table-title">员工列表 <span class="table-count">共 {{ total }} 条记录</span></span>
         </div>
         <el-table v-loading="loading" :data="employeeList" @selection-change="handleSelectionChange">
            <el-table-column type="selection" width="55" align="center" />
            <el-table-column label="员工编号" align="center" prop="empCode">
               <template #default="scope"><span class="mono-text">{{ scope.row.empCode }}</span></template>
            </el-table-column>
            <el-table-column label="姓名" align="center" prop="empName" />
            <el-table-column label="岗位" align="center" prop="position">
               <template #default="scope">
                  <span class="pos-badge" :class="getPosBadgeClass(scope.row.position)">{{ getPositionName(scope.row.position) }}</span>
               </template>
            </el-table-column>
            <el-table-column label="所属车间" align="center" prop="workshopName" />
            <el-table-column label="默认产线" align="center" prop="lineName">
               <template #default="scope">{{ scope.row.lineName || '—' }}</template>
            </el-table-column>
            <el-table-column label="默认班次" align="center" prop="shiftName">
               <template #default="scope">
                  <span v-if="scope.row.shiftName" class="shift-badge" :class="isNightShiftName(scope.row.shiftName) ? 'night' : 'day'">
                     {{ isNightShiftName(scope.row.shiftName) ? '🌙' : '☀' }} {{ scope.row.shiftName }}
                  </span>
                  <span v-else>—</span>
               </template>
            </el-table-column>
            <el-table-column label="联系电话" align="center" prop="phone">
               <template #default="scope"><span class="mono-text">{{ scope.row.phone || '—' }}</span></template>
            </el-table-column>
            <el-table-column label="状态" align="center" prop="status">
               <template #default="scope">
                  <el-tag :type="scope.row.status === 1 ? 'success' : 'info'" size="small">{{ scope.row.status === 1 ? '正常' : '停用' }}</el-tag>
               </template>
            </el-table-column>
            <el-table-column label="操作" width="150" align="center" class-name="small-padding fixed-width">
               <template #default="scope">
                  <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['mes:basedata:employee:edit']">修改</el-button>
                  <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['mes:basedata:employee:remove']">删除</el-button>
               </template>
            </el-table-column>
         </el-table>
      </div>

      <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

      <!-- Charts Row -->
      <el-row :gutter="16" class="charts-row">
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-title">岗位分布</div>
               <div ref="posChartRef" class="chart-area"></div>
            </div>
         </el-col>
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-title">各车间人员分布</div>
               <div ref="wsChartRef" class="chart-area"></div>
            </div>
         </el-col>
      </el-row>

      <!-- 添加或修改员工对话框 -->
      <el-dialog :title="title" v-model="open" width="700px" append-to-body>
         <el-form ref="employeeRef" :model="form" :rules="rules" label-width="100px">
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="员工编号" prop="empCode">
                     <el-input v-model="form.empCode" placeholder="请输入员工编号" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="员工姓名" prop="empName">
                     <el-input v-model="form.empName" placeholder="请输入员工姓名" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="联系电话" prop="phone">
                     <el-input v-model="form.phone" placeholder="请输入联系电话" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="电子邮箱" prop="email">
                     <el-input v-model="form.email" placeholder="请输入电子邮箱" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="所属车间" prop="workshopId">
                     <el-select v-model="form.workshopId" placeholder="请选择车间" clearable style="width: 100%">
                        <el-option v-for="item in workshopOptions" :key="item.id" :label="item.workshopName" :value="item.id" />
                     </el-select>
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="默认产线" prop="lineId">
                     <el-select v-model="form.lineId" placeholder="请选择产线" clearable style="width: 100%">
                        <el-option v-for="item in lineOptions" :key="item.id" :label="item.lineName" :value="item.id" />
                     </el-select>
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="默认班次" prop="shiftId">
                     <el-select v-model="form.shiftId" placeholder="请选择班次" clearable style="width: 100%">
                        <el-option v-for="item in shiftOptions" :key="item.id" :label="item.shiftName" :value="item.id" />
                     </el-select>
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="岗位" prop="position">
                     <el-select v-model="form.position" placeholder="请选择岗位" style="width: 100%">
                        <el-option label="操作员(OPERATOR)" value="OPERATOR" />
                        <el-option label="质检员(INSPECTOR)" value="INSPECTOR" />
                        <el-option label="主管(SUPERVISOR)" value="SUPERVISOR" />
                     </el-select>
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="排序" prop="sortOrder">
                     <el-input-number v-model="form.sortOrder" controls-position="right" :min="0" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="状态" prop="status">
                     <el-radio-group v-model="form.status">
                        <el-radio :value="1">正常</el-radio>
                        <el-radio :value="0">停用</el-radio>
                     </el-radio-group>
                  </el-form-item>
               </el-col>
            </el-row>
            <el-form-item label="备注" prop="remark">
               <el-input v-model="form.remark" type="textarea" placeholder="请输入内容" />
            </el-form-item>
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

<script setup name="Employee">
import { listEmployee, addEmployee, delEmployee, getEmployee, updateEmployee } from "@/api/mes/basedata/employee"
import { optionsWorkshop } from "@/api/mes/basedata/workshop"
import { optionsLine } from "@/api/mes/basedata/line"
import { optionsShift } from "@/api/mes/basedata/shift"
import { User, SetUp, Document, Avatar } from '@element-plus/icons-vue'
import * as echarts from 'echarts'

const { proxy } = getCurrentInstance()

const employeeList = ref([])
const workshopOptions = ref([])
const lineOptions = ref([])
const shiftOptions = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref("")
const posChartRef = ref(null)
const wsChartRef = ref(null)
let posChart = null
let wsChart = null

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1, pageSize: 10,
    empCode: undefined, empName: undefined, workshopId: undefined,
    position: undefined, status: undefined, shiftId: undefined
  },
  rules: {
    empCode: [{ required: true, message: "员工编号不能为空", trigger: "blur" }],
    empName: [{ required: true, message: "员工姓名不能为空", trigger: "blur" }],
  }
})

const { queryParams, form, rules } = toRefs(data)

const posNameMap = { OPERATOR: '操作员', INSPECTOR: '质检员', SUPERVISOR: '主管' }
function getPositionName(pos) { return posNameMap[pos] || pos || '—' }
function getPosBadgeClass(pos) {
  if (pos === 'OPERATOR') return 'operator'
  if (pos === 'INSPECTOR') return 'inspector'
  if (pos === 'SUPERVISOR') return 'supervisor'
  return ''
}
function isNightShiftName(name) {
  return (name || '').includes('夜')
}

function initCharts() {
  if (employeeList.value.length === 0) return
  // Position distribution
  if (posChartRef.value) {
    if (!posChart) posChart = echarts.init(posChartRef.value)
    const posCount = {}
    employeeList.value.forEach(e => {
      const p = getPositionName(e.position)
      posCount[p] = (posCount[p] || 0) + 1
    })
    const posColors = { '操作员': '#3B82F6', '质检员': '#F59E0B', '主管': '#A855F7' }
    posChart.setOption({
      tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
      legend: { orient: 'vertical', right: 20, top: 'center', textStyle: { fontSize: 12 } },
      series: [{
        type: 'pie', radius: ['45%', '70%'], center: ['35%', '50%'],
        label: { show: false },
        emphasis: { label: { show: true, fontSize: 14, fontWeight: 'bold' } },
        data: Object.entries(posCount).map(([name, value]) => ({
          name, value, itemStyle: { color: posColors[name] || '#94A3B8' }
        }))
      }]
    })
  }
  // Workshop distribution
  if (wsChartRef.value) {
    if (!wsChart) wsChart = echarts.init(wsChartRef.value)
    const wsCount = {}
    employeeList.value.forEach(e => {
      const ws = e.workshopName || '未分配'
      wsCount[ws] = (wsCount[ws] || 0) + 1
    })
    wsChart.setOption({
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      grid: { left: 20, right: 30, top: 10, bottom: 30, containLabel: true },
      xAxis: { type: 'category', data: Object.keys(wsCount), axisLabel: { fontSize: 11 }, axisTick: { show: false } },
      yAxis: { type: 'value', minInterval: 1, splitLine: { lineStyle: { color: '#F1F5F9' } } },
      series: [{
        type: 'bar', data: Object.values(wsCount), barWidth: 36,
        itemStyle: { borderRadius: [6, 6, 0, 0], color: '#F97316' }
      }]
    })
  }
}

function getOptions() {
  optionsWorkshop().then(response => { workshopOptions.value = response.data })
  optionsLine().then(response => { lineOptions.value = response.data })
  optionsShift().then(response => { shiftOptions.value = response.data })
}

function getList() {
  loading.value = true
  listEmployee(queryParams.value).then(response => {
    employeeList.value = response.rows
    total.value = response.total
    loading.value = false
    nextTick(() => initCharts())
  })
}

function cancel() { open.value = false; reset() }

function reset() {
  form.value = {
    id: undefined, empCode: undefined, empName: undefined, phone: undefined, email: undefined,
    workshopId: undefined, lineId: undefined, shiftId: undefined, position: undefined,
    userId: undefined, sortOrder: 0, status: 1, remark: undefined
  }
  proxy.resetForm("employeeRef")
}

function handleQuery() { queryParams.value.pageNum = 1; getList() }
function resetQuery() {
  proxy.resetForm("queryRef")
  queryParams.value.shiftId = undefined
  handleQuery()
}

function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

function handleAdd() { reset(); open.value = true; title.value = "添加员工" }

function handleUpdate(row) {
  reset()
  const id = row.id || ids.value
  getEmployee(id).then(response => { form.value = response.data; open.value = true; title.value = "修改员工" })
}

function submitForm() {
  proxy.$refs["employeeRef"].validate(valid => {
    if (valid) {
      if (form.value.id != undefined) {
        updateEmployee(form.value).then(() => { proxy.$modal.msgSuccess("修改成功"); open.value = false; getList() })
      } else {
        addEmployee(form.value).then(() => { proxy.$modal.msgSuccess("新增成功"); open.value = false; getList() })
      }
    }
  })
}

function handleDelete(row) {
  const empIds = row.id || ids.value
  proxy.$modal.confirm('是否确认删除所选员工数据？').then(() => delEmployee(empIds)).then(() => { getList(); proxy.$modal.msgSuccess("删除成功") }).catch(() => {})
}

function handleExport() {
  proxy.download("mes/basedata/employee/export", { ...queryParams.value }, `employee_${new Date().getTime()}.xlsx`)
}

onMounted(() => {
  window.addEventListener('resize', () => {
    posChart && posChart.resize()
    wsChart && wsChart.resize()
  })
})
onBeforeUnmount(() => {
  posChart && posChart.dispose()
  wsChart && wsChart.dispose()
})

getOptions()
getList()
</script>

<style scoped lang="scss">
.stats-row {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 12px;
  margin-bottom: 16px;
}
.stat-mini {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 10px;
  padding: 14px 16px;
  display: flex;
  align-items: center;
  gap: 12px;
}
.sm-icon {
  width: 38px; height: 38px;
  border-radius: 8px;
  display: flex; align-items: center; justify-content: center;
}
.sm-label { font-size: 11px; color: #94A3B8; margin-bottom: 2px; }
.sm-value { font-size: 20px; font-weight: 700; color: #1E293B; }
.sm-sub { font-size: 11px; color: #64748B; margin-top: 1px; }

.filter-bar {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  align-items: center;
  padding: 14px 18px;
  background: #F8FAFC;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  margin-bottom: 16px;
  .filter-label { font-size: 12px; color: #64748B; font-weight: 500; }
}

.table-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  overflow: hidden;
  margin-bottom: 4px;
}
.table-header {
  padding: 14px 20px;
  border-bottom: 1px solid #E2E8F0;
}
.table-title {
  font-size: 14px;
  font-weight: 600;
  color: #1E293B;
  .table-count { font-size: 12px; color: #94A3B8; font-weight: 400; }
}

.mono-text { font-family: 'Courier New', monospace; color: #475569; }

.pos-badge {
  display: inline-flex;
  align-items: center;
  padding: 2px 10px;
  border-radius: 99px;
  font-size: 11px;
  font-weight: 500;
  &.operator { background: #DBEAFE; color: #2563EB; }
  &.inspector { background: #FEF3C7; color: #D97706; }
  &.supervisor { background: #F3E8FF; color: #9333EA; }
}

.shift-badge {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 2px 8px;
  border-radius: 4px;
  font-size: 11px;
  font-weight: 500;
  &.day { background: #FFF7ED; color: #EA580C; }
  &.night { background: #F1F5F9; color: #475569; }
}

.charts-row { margin-top: 20px; }
.chart-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 16px 20px;
}
.chart-title {
  font-size: 14px;
  font-weight: 600;
  color: #1E293B;
  margin-bottom: 8px;
}
.chart-area {
  width: 100%;
  height: 240px;
}

@media (max-width: 1024px) {
  .stats-row { grid-template-columns: repeat(2, 1fr); }
  .filter-bar { flex-direction: column; align-items: stretch; }
}
@media (max-width: 768px) {
  .stats-row { grid-template-columns: 1fr; }
}
</style>