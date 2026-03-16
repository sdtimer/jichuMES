<template>
   <div class="app-container line-page">
      <!-- Toolbar -->
      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['mes:basedata:line:add']">新增</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['mes:basedata:line:export']">导出</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <div class="line-layout">
         <!-- Left: Workshop Tree -->
         <div class="line-sidebar">
            <div class="sidebar-title">车间筛选</div>
            <div class="tree-list">
               <div
                  class="tree-item"
                  :class="{ active: !queryParams.workshopId }"
                  @click="selectWorkshop(undefined)"
               >
                  <el-icon><OfficeBuilding /></el-icon>
                  <span>全部车间</span>
               </div>
               <div
                  class="tree-item"
                  :class="{ active: queryParams.workshopId === ws.id }"
                  v-for="ws in workshopOptions"
                  :key="ws.id"
                  @click="selectWorkshop(ws.id)"
               >
                  <el-icon><OfficeBuilding /></el-icon>
                  <span>{{ ws.workshopName }}</span>
                  <span class="tree-count">{{ getWorkshopLineCount(ws.id) }}</span>
               </div>
            </div>
         </div>

         <!-- Right: Main Content -->
         <div class="line-main">
            <!-- Search Form -->
            <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" class="search-form-compact">
               <el-form-item label="产线编码" prop="lineCode">
                  <el-input v-model="queryParams.lineCode" placeholder="请输入产线编码" clearable style="width: 160px" @keyup.enter="handleQuery" />
               </el-form-item>
               <el-form-item label="产线名称" prop="lineName">
                  <el-input v-model="queryParams.lineName" placeholder="请输入产线名称" clearable style="width: 160px" @keyup.enter="handleQuery" />
               </el-form-item>
               <el-form-item label="状态" prop="status">
                  <el-select v-model="queryParams.status" placeholder="状态" clearable style="width: 100px">
                     <el-option :key="1" label="正常" :value="1" />
                     <el-option :key="0" label="停用" :value="0" />
                  </el-select>
               </el-form-item>
               <el-form-item>
                  <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
                  <el-button icon="Refresh" @click="resetQuery">重置</el-button>
               </el-form-item>
            </el-form>

            <!-- Capacity Chart -->
            <div class="capacity-chart-card" v-if="lineList.length > 0">
               <div class="chart-title">产能对比 (kg/h)</div>
               <div ref="capacityChartRef" class="capacity-chart"></div>
            </div>

            <!-- Line Table -->
            <el-table v-loading="loading" :data="lineList" @selection-change="handleSelectionChange" @row-click="selectLine" highlight-current-row>
               <el-table-column type="selection" width="55" align="center" />
               <el-table-column label="产线编码" align="center" prop="lineCode" />
               <el-table-column label="产线名称" align="center" prop="lineName" />
               <el-table-column label="所属车间" align="center" prop="workshopName" />
               <el-table-column label="产线类型" align="center" prop="lineType" />
               <el-table-column label="额定产能(m/h)" align="center" prop="capacity" />
               <el-table-column label="IOT启用" align="center" prop="iotEnable">
                  <template #default="scope">
                     <el-tag :type="scope.row.iotEnable === 1 ? 'success' : 'info'" size="small">{{ scope.row.iotEnable === 1 ? '是' : '否' }}</el-tag>
                  </template>
               </el-table-column>
               <el-table-column label="状态" align="center" prop="status">
                  <template #default="scope">
                     <el-tag :type="scope.row.status === 1 ? 'success' : 'danger'" size="small">{{ scope.row.status === 1 ? '正常' : '停用' }}</el-tag>
                  </template>
               </el-table-column>
               <el-table-column label="操作" width="180" align="center" class-name="small-padding fixed-width">
                  <template #default="scope">
                     <el-button link type="primary" icon="Edit" @click.stop="handleUpdate(scope.row)" v-hasPermi="['mes:basedata:line:edit']">修改</el-button>
                     <el-button link type="primary" icon="Delete" @click.stop="handleDelete(scope.row)" v-hasPermi="['mes:basedata:line:remove']">删除</el-button>
                  </template>
               </el-table-column>
            </el-table>

            <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

            <!-- Detail Panel -->
            <div class="detail-panel" v-if="selectedLine">
               <div class="detail-header">
                  <div>
                     <div class="detail-name">{{ selectedLine.lineName }}</div>
                     <div class="detail-code">{{ selectedLine.lineCode }}</div>
                  </div>
                  <el-tag :type="selectedLine.status === 1 ? 'success' : 'danger'" size="small">{{ selectedLine.status === 1 ? '正常' : '停用' }}</el-tag>
               </div>
               <div class="detail-grid">
                  <div class="detail-item">
                     <div class="detail-label">额定产能</div>
                     <div class="detail-value">{{ selectedLine.capacity || 0 }} m/h</div>
                  </div>
                  <div class="detail-item">
                     <div class="detail-label">IOT状态</div>
                     <div class="detail-value">{{ selectedLine.iotEnable === 1 ? '已启用' : '未启用' }}</div>
                  </div>
                  <div class="detail-item">
                     <div class="detail-label">产线类型</div>
                     <div class="detail-value">{{ selectedLine.lineType || '—' }}</div>
                  </div>
                  <div class="detail-item">
                     <div class="detail-label">所属车间</div>
                     <div class="detail-value">{{ selectedLine.workshopName || '—' }}</div>
                  </div>
               </div>
            </div>
         </div>
      </div>

      <!-- 添加或修改生产线对话框 -->
      <el-dialog :title="title" v-model="open" width="600px" append-to-body>
         <el-form ref="lineRef" :model="form" :rules="rules" label-width="100px">
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="产线编码" prop="lineCode">
                     <el-input v-model="form.lineCode" placeholder="请输入产线编码" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="产线名称" prop="lineName">
                     <el-input v-model="form.lineName" placeholder="请输入产线名称" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="所属车间" prop="workshopId">
                     <el-select v-model="form.workshopId" placeholder="请选择车间" style="width: 100%">
                        <el-option v-for="item in workshopOptions" :key="item.id" :label="item.workshopName" :value="item.id" />
                     </el-select>
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="产线类型" prop="lineType">
                     <el-select v-model="form.lineType" placeholder="请选择产线类型" style="width: 100%">
                        <el-option label="管材(PIPE)" value="PIPE" />
                        <el-option label="型材(PROFILE)" value="PROFILE" />
                        <el-option label="板材(SHEET)" value="SHEET" />
                     </el-select>
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="额定产能" prop="capacity">
                     <el-input-number v-model="form.capacity" :precision="2" :min="0" controls-position="right" style="width: 100%" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="IOT设备ID" prop="iotDeviceId">
                     <el-input v-model="form.iotDeviceId" placeholder="请输入IOT设备标识" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="IOT启用" prop="iotEnable">
                     <el-radio-group v-model="form.iotEnable">
                        <el-radio :value="1">是</el-radio>
                        <el-radio :value="0">否</el-radio>
                     </el-radio-group>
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
            <el-form-item label="排序" prop="sortOrder">
               <el-input-number v-model="form.sortOrder" controls-position="right" :min="0" />
            </el-form-item>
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

<script setup name="Line">
import { listLine, addLine, delLine, getLine, updateLine } from "@/api/mes/basedata/line"
import { optionsWorkshop } from "@/api/mes/basedata/workshop"
import { OfficeBuilding } from '@element-plus/icons-vue'
import * as echarts from 'echarts'

const { proxy } = getCurrentInstance()

const lineList = ref([])
const workshopOptions = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref("")
const selectedLine = ref(null)
const capacityChartRef = ref(null)
let capacityChart = null

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    lineCode: undefined,
    lineName: undefined,
    workshopId: undefined,
    status: undefined
  },
  rules: {
    lineCode: [{ required: true, message: "产线编码不能为空", trigger: "blur" }],
    lineName: [{ required: true, message: "产线名称不能为空", trigger: "blur" }],
    workshopId: [{ required: true, message: "所属车间不能为空", trigger: "change" }],
  }
})

const { queryParams, form, rules } = toRefs(data)

function selectWorkshop(wsId) {
  queryParams.value.workshopId = wsId
  queryParams.value.pageNum = 1
  selectedLine.value = null
  getList()
}

function selectLine(row) {
  selectedLine.value = row
}

function getWorkshopLineCount(wsId) {
  return lineList.value.filter(l => l.workshopId === wsId).length
}

function initCapacityChart() {
  if (!capacityChartRef.value || lineList.value.length === 0) return
  if (!capacityChart) {
    capacityChart = echarts.init(capacityChartRef.value)
  }
  const names = lineList.value.map(l => l.lineName || l.lineCode)
  const values = lineList.value.map(l => l.capacity || 0)
  capacityChart.setOption({
    tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
    grid: { left: 120, right: 30, top: 10, bottom: 20 },
    xAxis: { type: 'value', axisLine: { show: false }, splitLine: { lineStyle: { color: '#F1F5F9' } } },
    yAxis: { type: 'category', data: names, axisLine: { show: false }, axisTick: { show: false }, axisLabel: { color: '#64748B', fontSize: 12 } },
    series: [{
      type: 'bar',
      data: values,
      barWidth: 16,
      itemStyle: { borderRadius: [0, 4, 4, 0], color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [{ offset: 0, color: '#F97316' }, { offset: 1, color: '#FB923C' }]) }
    }]
  })
}

/** 查询车间下拉列表 */
function getWorkshopOptions() {
  optionsWorkshop().then(response => {
    workshopOptions.value = response.data
  })
}

/** 查询生产线列表 */
function getList() {
  loading.value = true
  listLine(queryParams.value).then(response => {
    lineList.value = response.rows
    total.value = response.total
    loading.value = false
    nextTick(() => initCapacityChart())
  })
}

function cancel() {
  open.value = false
  reset()
}

function reset() {
  form.value = {
    id: undefined, lineCode: undefined, lineName: undefined,
    workshopId: undefined, lineType: undefined, capacity: undefined,
    iotDeviceId: undefined, iotEnable: 0, sortOrder: 0, status: 1, remark: undefined
  }
  proxy.resetForm("lineRef")
}

function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

function resetQuery() {
  proxy.resetForm("queryRef")
  queryParams.value.workshopId = undefined
  handleQuery()
}

function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

function handleAdd() {
  reset()
  open.value = true
  title.value = "添加生产线"
}

function handleUpdate(row) {
  reset()
  const id = row.id || ids.value
  getLine(id).then(response => {
    form.value = response.data
    open.value = true
    title.value = "修改生产线"
  })
}

function submitForm() {
  proxy.$refs["lineRef"].validate(valid => {
    if (valid) {
      if (form.value.id != undefined) {
        updateLine(form.value).then(() => {
          proxy.$modal.msgSuccess("修改成功")
          open.value = false
          getList()
        })
      } else {
        addLine(form.value).then(() => {
          proxy.$modal.msgSuccess("新增成功")
          open.value = false
          getList()
        })
      }
    }
  })
}

function handleDelete(row) {
  const lineIds = row.id || ids.value
  proxy.$modal.confirm('是否确认删除所选生产线数据？').then(function() {
    return delLine(lineIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("删除成功")
  }).catch(() => {})
}

function handleExport() {
  proxy.download("mes/basedata/line/export", {
    ...queryParams.value
  }, `line_${new Date().getTime()}.xlsx`)
}

onMounted(() => {
  window.addEventListener('resize', () => { capacityChart && capacityChart.resize() })
})

onBeforeUnmount(() => {
  capacityChart && capacityChart.dispose()
})

getWorkshopOptions()
getList()
</script>

<style scoped lang="scss">
.line-layout {
  display: flex;
  gap: 16px;
}

.line-sidebar {
  width: 220px;
  min-width: 220px;
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 16px;
  align-self: flex-start;
  position: sticky;
  top: 16px;
}
.sidebar-title {
  font-size: 14px;
  font-weight: 600;
  color: #1E293B;
  margin-bottom: 12px;
}
.tree-list {
  display: flex;
  flex-direction: column;
  gap: 2px;
}
.tree-item {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 8px 12px;
  border-radius: 8px;
  cursor: pointer;
  font-size: 13px;
  color: #475569;
  transition: all 0.15s;
  &:hover { background: #F8FAFC; }
  &.active {
    background: #FFF7ED;
    color: #F97316;
    font-weight: 500;
  }
  .tree-count {
    margin-left: auto;
    font-size: 11px;
    color: #94A3B8;
    background: #F1F5F9;
    padding: 1px 6px;
    border-radius: 4px;
  }
}

.line-main {
  flex: 1;
  min-width: 0;
}

.search-form-compact {
  margin-bottom: 12px;
}

.capacity-chart-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 16px 20px;
  margin-bottom: 16px;
}
.chart-title {
  font-size: 14px;
  font-weight: 600;
  color: #1E293B;
  margin-bottom: 8px;
}
.capacity-chart {
  width: 100%;
  height: 200px;
}

.detail-panel {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 20px;
  margin-top: 16px;
}
.detail-header {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  margin-bottom: 16px;
}
.detail-name {
  font-size: 16px;
  font-weight: 600;
  color: #1E293B;
}
.detail-code {
  font-size: 12px;
  color: #94A3B8;
  font-family: 'Courier New', monospace;
  margin-top: 2px;
}
.detail-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 16px;
}
.detail-item {
  .detail-label {
    font-size: 11px;
    color: #94A3B8;
    text-transform: uppercase;
    letter-spacing: 0.5px;
    margin-bottom: 4px;
  }
  .detail-value {
    font-size: 14px;
    font-weight: 500;
    color: #334155;
  }
}

@media (max-width: 1024px) {
  .line-layout { flex-direction: column; }
  .line-sidebar { width: 100%; position: static; }
  .detail-grid { grid-template-columns: repeat(2, 1fr); }
}
</style>