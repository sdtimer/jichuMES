<template>
   <div class="app-container overview-page">
      <!-- KPI Cards -->
      <div class="kpi-grid">
         <div class="kpi-card">
            <div class="kpi-icon" style="background:#DBEAFE;color:#2563EB"><el-icon :size="22"><OfficeBuilding /></el-icon></div>
            <div class="kpi-info">
               <div class="kpi-label">车间总数</div>
               <div class="kpi-value">{{ stats.workshopCount }}</div>
               <div class="kpi-sub">{{ stats.workshopSub }}</div>
            </div>
         </div>
         <div class="kpi-card">
            <div class="kpi-icon" style="background:#DCFCE7;color:#16A34A"><el-icon :size="22"><Connection /></el-icon></div>
            <div class="kpi-info">
               <div class="kpi-label">生产线总数</div>
               <div class="kpi-value">{{ stats.lineCount }}</div>
               <div class="kpi-sub">{{ stats.lineSub }}</div>
            </div>
         </div>
         <div class="kpi-card">
            <div class="kpi-icon" style="background:#FFF7ED;color:#F97316"><el-icon :size="22"><SetUp /></el-icon></div>
            <div class="kpi-info">
               <div class="kpi-label">设备总数</div>
               <div class="kpi-value">{{ stats.equipCount }}</div>
               <div class="kpi-sub">{{ stats.equipSub }}</div>
            </div>
         </div>
         <div class="kpi-card">
            <div class="kpi-icon" style="background:#FEF3C7;color:#D97706"><el-icon :size="22"><Clock /></el-icon></div>
            <div class="kpi-info">
               <div class="kpi-label">班次数</div>
               <div class="kpi-value">{{ stats.shiftCount }}</div>
               <div class="kpi-sub">{{ stats.shiftSub }}</div>
            </div>
         </div>
         <div class="kpi-card">
            <div class="kpi-icon" style="background:#EFF6FF;color:#3B82F6"><el-icon :size="22"><User /></el-icon></div>
            <div class="kpi-info">
               <div class="kpi-label">员工总数</div>
               <div class="kpi-value">{{ stats.empCount }}</div>
               <div class="kpi-sub">{{ stats.empSub }}</div>
            </div>
         </div>
         <div class="kpi-card">
            <div class="kpi-icon" style="background:#F3E8FF;color:#9333EA"><el-icon :size="22"><Box /></el-icon></div>
            <div class="kpi-info">
               <div class="kpi-label">物料总数</div>
               <div class="kpi-value">{{ stats.materialCount }}</div>
               <div class="kpi-sub">{{ stats.materialSub }}</div>
            </div>
         </div>
         <div class="kpi-card">
            <div class="kpi-icon" style="background:#F0FDF4;color:#22C55E"><el-icon :size="22"><Promotion /></el-icon></div>
            <div class="kpi-info">
               <div class="kpi-label">IOT 在线率</div>
               <div class="kpi-value">{{ stats.iotRate }}</div>
               <div class="kpi-sub">{{ stats.iotSub }}</div>
            </div>
         </div>
      </div>

      <!-- Charts Row 1 -->
      <el-row :gutter="16" class="mb16">
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-title"><el-icon><Histogram /></el-icon> 各车间设备分布</div>
               <div ref="wsEquipChartRef" class="chart-body"></div>
            </div>
         </el-col>
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-title"><el-icon><PieChart /></el-icon> 设备类型分布</div>
               <div ref="equipTypeChartRef" class="chart-body"></div>
            </div>
         </el-col>
      </el-row>

      <!-- Charts Row 2 -->
      <el-row :gutter="16" class="mb16">
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-title"><el-icon><User /></el-icon> 员工岗位分布</div>
               <div ref="empPosChartRef" class="chart-body"></div>
            </div>
         </el-col>
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-title"><el-icon><Histogram /></el-icon> 各车间人员 · 班次分布</div>
               <div ref="wsShiftChartRef" class="chart-body"></div>
            </div>
         </el-col>
      </el-row>

      <!-- Production Line Table -->
      <div class="table-card mb16">
         <div class="table-header">
            <span class="table-title"><el-icon><List /></el-icon> 产线概览</span>
         </div>
         <el-table :data="lineList" stripe size="small">
            <el-table-column label="产线编码" align="center" prop="lineCode" />
            <el-table-column label="产线名称" align="center" prop="lineName" />
            <el-table-column label="所属车间" align="center" prop="workshopName" />
            <el-table-column label="产能 (kg/h)" align="center" prop="capacity" />
            <el-table-column label="设备数" align="center">
               <template #default="scope">{{ getLineEquipCount(scope.row.id) }}</template>
            </el-table-column>
            <el-table-column label="IOT" align="center">
               <template #default="scope">
                  <el-tag :type="scope.row.iotEnabled === 1 ? 'success' : 'info'" size="small">{{ scope.row.iotEnabled === 1 ? '已启用' : '未启用' }}</el-tag>
               </template>
            </el-table-column>
            <el-table-column label="状态" align="center">
               <template #default="scope">
                  <el-tag :type="scope.row.status === 1 ? 'success' : 'danger'" size="small">{{ scope.row.status === 1 ? '正常' : '停用' }}</el-tag>
               </template>
            </el-table-column>
         </el-table>
      </div>

      <!-- Material Table -->
      <div class="table-card">
         <div class="table-header">
            <span class="table-title"><el-icon><Box /></el-icon> 物料概览</span>
            <el-button link type="primary" @click="$router.push('/mes/basedata/material')">查看全部 →</el-button>
         </div>
         <el-table :data="materialList.slice(0, 8)" stripe size="small">
            <el-table-column label="物料编码" align="center" prop="materialCode" />
            <el-table-column label="物料名称" align="center" prop="materialName" />
            <el-table-column label="类型" align="center" prop="materialType">
               <template #default="scope">
                  <el-tag :type="scope.row.materialType === 'RAW' ? '' : scope.row.materialType === 'FINISHED' ? 'success' : 'warning'" size="small">
                     {{ materialTypeMap[scope.row.materialType] || scope.row.materialType || '—' }}
                  </el-tag>
               </template>
            </el-table-column>
            <el-table-column label="大类" align="center" prop="broadCategory" />
            <el-table-column label="规格型号" align="center" prop="spec" />
            <el-table-column label="单位" align="center" prop="unit" width="80" />
            <el-table-column label="状态" align="center">
               <template #default="scope">
                  <el-tag :type="scope.row.status === 1 ? 'success' : 'danger'" size="small">{{ scope.row.status === 1 ? '正常' : '停用' }}</el-tag>
               </template>
            </el-table-column>
         </el-table>
      </div>
   </div>
</template>

<script setup name="BasedataOverview">
import { listWorkshop } from "@/api/mes/basedata/workshop"
import { listLine } from "@/api/mes/basedata/line"
import { listEquipment } from "@/api/mes/basedata/equipment"
import { listShift } from "@/api/mes/basedata/shift"
import { listEmployee } from "@/api/mes/basedata/employee"
import { listMaterial } from "@/api/mes/basedata/material"
import { OfficeBuilding, Connection, SetUp, Clock, User, Box, Promotion, Histogram, PieChart, List } from '@element-plus/icons-vue'
import * as echarts from 'echarts'

const workshopList = ref([])
const lineList = ref([])
const equipList = ref([])
const shiftList = ref([])
const empList = ref([])
const materialList = ref([])

const wsEquipChartRef = ref(null)
const equipTypeChartRef = ref(null)
const empPosChartRef = ref(null)
const wsShiftChartRef = ref(null)

let charts = []

const materialTypeMap = { RAW: '原材料', FINISHED: '成品', SEMI: '半成品' }

const typeNameMap = {
  EXTRUDER: '挤出机', CALIBRATOR: '定径机', COOLER: '冷却槽',
  HAULER: '牵引机', CUTTER: '切割机', METER: '计米器', SCALE: '电子秤'
}

const positionNameMap = { OPERATOR: '操作员', QC: '质检员', SUPERVISOR: '主管' }

const stats = computed(() => {
  const ws = workshopList.value
  const ln = lineList.value
  const eq = equipList.value
  const sh = shiftList.value
  const em = empList.value
  const mt = materialList.value

  const typeSet = new Set(eq.map(e => e.equipType).filter(Boolean))
  const posSet = new Set(em.map(e => e.position).filter(Boolean))
  const mtTypeSet = new Set(mt.map(m => m.broadCategory).filter(Boolean))

  const iotEnabled = ln.filter(l => l.iotEnabled === 1).length
  const iotTotal = ln.length
  const iotRate = iotTotal > 0 ? ((iotEnabled / iotTotal) * 100).toFixed(1) + '%' : '0%'

  return {
    workshopCount: ws.length,
    workshopSub: ws.length > 0 ? ws.map(w => w.workshopName).slice(0, 3).join(' · ') : '暂无数据',
    lineCount: ln.length,
    lineSub: ln.length > 0 ? `${ln.filter(l => l.status === 1).length} 条正常运行` : '暂无数据',
    equipCount: eq.length,
    equipSub: typeSet.size > 0 ? `${typeSet.size} 种设备类型` : '暂无数据',
    shiftCount: sh.length,
    shiftSub: sh.length > 0 ? sh.map(s => s.shiftName).join(' · ') : '暂无数据',
    empCount: em.length,
    empSub: posSet.size > 0 ? `${posSet.size} 种岗位` : '暂无数据',
    materialCount: mt.length,
    materialSub: mtTypeSet.size > 0 ? `${mtTypeSet.size} 大类` : '暂无数据',
    iotRate,
    iotSub: `${iotEnabled}/${iotTotal} 产线已启用`
  }
})

function getLineEquipCount(lineId) {
  return equipList.value.filter(e => e.lineId === lineId).length
}

const chartColors = ['#3B82F6', '#F97316', '#10B981', '#8B5CF6', '#EF4444', '#06B6D4', '#F59E0B', '#64748B']

function initWsEquipChart() {
  if (!wsEquipChartRef.value) return
  const chart = echarts.init(wsEquipChartRef.value)
  charts.push(chart)

  const wsNames = workshopList.value.map(w => w.workshopName)
  const equipCounts = workshopList.value.map(w => equipList.value.filter(e => e.workshopId === w.id).length)
  const lineCounts = workshopList.value.map(w => lineList.value.filter(l => l.workshopId === w.id).length)

  chart.setOption({
    tooltip: { trigger: 'axis' },
    legend: { bottom: 0, textStyle: { fontSize: 12 } },
    grid: { top: 10, right: 20, bottom: 40, left: 50 },
    xAxis: { type: 'category', data: wsNames, axisLine: { lineStyle: { color: '#E2E8F0' } }, axisLabel: { color: '#64748B', fontSize: 11 } },
    yAxis: { type: 'value', splitLine: { lineStyle: { color: '#F1F5F9' } }, axisLabel: { color: '#94A3B8' } },
    series: [
      { name: '设备数量', type: 'bar', data: equipCounts, barWidth: 36, itemStyle: { borderRadius: [4, 4, 0, 0], color: '#64748B' } },
      { name: '产线数量', type: 'bar', data: lineCounts, barWidth: 36, itemStyle: { borderRadius: [4, 4, 0, 0], color: '#3B82F6' } }
    ]
  })
}

function initEquipTypeChart() {
  if (!equipTypeChartRef.value) return
  const chart = echarts.init(equipTypeChartRef.value)
  charts.push(chart)

  const countMap = {}
  equipList.value.forEach(e => {
    const t = typeNameMap[e.equipType] || e.equipType || '其他'
    countMap[t] = (countMap[t] || 0) + 1
  })
  const data = Object.entries(countMap).map(([name, value], i) => ({
    name, value, itemStyle: { color: chartColors[i % chartColors.length] }
  }))

  chart.setOption({
    tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
    legend: { orient: 'vertical', right: 10, top: 'center', textStyle: { fontSize: 12 } },
    series: [{
      type: 'pie', radius: ['42%', '68%'], center: ['35%', '50%'],
      label: { show: false },
      emphasis: { label: { show: true, fontSize: 14, fontWeight: 'bold' } },
      data
    }]
  })
}

function initEmpPosChart() {
  if (!empPosChartRef.value) return
  const chart = echarts.init(empPosChartRef.value)
  charts.push(chart)

  const countMap = {}
  empList.value.forEach(e => {
    const p = positionNameMap[e.position] || e.position || '其他'
    countMap[p] = (countMap[p] || 0) + 1
  })
  const posColors = ['#3B82F6', '#F59E0B', '#A855F7', '#10B981', '#EF4444']
  const data = Object.entries(countMap).map(([name, value], i) => ({
    name, value, itemStyle: { color: posColors[i % posColors.length] }
  }))

  chart.setOption({
    tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
    legend: { orient: 'vertical', right: 10, top: 'center', textStyle: { fontSize: 12 } },
    series: [{
      type: 'pie', radius: ['42%', '68%'], center: ['35%', '50%'],
      label: { show: false },
      emphasis: { label: { show: true, fontSize: 14, fontWeight: 'bold' } },
      data
    }]
  })
}

function initWsShiftChart() {
  if (!wsShiftChartRef.value) return
  const chart = echarts.init(wsShiftChartRef.value)
  charts.push(chart)

  const wsNames = workshopList.value.map(w => w.workshopName)
  const shifts = shiftList.value
  const shiftColors = ['#F97316', '#64748B', '#3B82F6', '#10B981', '#8B5CF6']

  const series = shifts.map((s, i) => ({
    name: s.shiftName,
    type: 'bar',
    barWidth: 28,
    itemStyle: { borderRadius: [4, 4, 0, 0], color: shiftColors[i % shiftColors.length] },
    data: workshopList.value.map(w =>
      empList.value.filter(e => e.workshopId === w.id && e.defaultShiftId === s.id).length
    )
  }))

  chart.setOption({
    tooltip: { trigger: 'axis' },
    legend: { bottom: 0, textStyle: { fontSize: 12 } },
    grid: { top: 10, right: 20, bottom: 40, left: 50 },
    xAxis: { type: 'category', data: wsNames, axisLine: { lineStyle: { color: '#E2E8F0' } }, axisLabel: { color: '#64748B', fontSize: 11 } },
    yAxis: { type: 'value', minInterval: 1, splitLine: { lineStyle: { color: '#F1F5F9' } }, axisLabel: { color: '#94A3B8' } },
    series
  })
}

function initAllCharts() {
  nextTick(() => {
    initWsEquipChart()
    initEquipTypeChart()
    initEmpPosChart()
    initWsShiftChart()
  })
}

function handleResize() {
  charts.forEach(c => c && c.resize())
}

async function loadAllData() {
  const bigPage = { pageNum: 1, pageSize: 9999 }
  const [wsRes, lnRes, eqRes, shRes, emRes, mtRes] = await Promise.all([
    listWorkshop(bigPage),
    listLine(bigPage),
    listEquipment(bigPage),
    listShift(bigPage),
    listEmployee(bigPage),
    listMaterial(bigPage)
  ])
  workshopList.value = wsRes.rows || []
  lineList.value = lnRes.rows || []
  equipList.value = eqRes.rows || []
  shiftList.value = shRes.rows || []
  empList.value = emRes.rows || []
  materialList.value = mtRes.rows || []

  initAllCharts()
}

onMounted(() => {
  window.addEventListener('resize', handleResize)
  loadAllData()
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', handleResize)
  charts.forEach(c => c && c.dispose())
  charts = []
})
</script>

<style scoped lang="scss">
.overview-page {
  padding-bottom: 24px;
}

.kpi-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(190px, 1fr));
  gap: 14px;
  margin-bottom: 20px;
}

.kpi-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 16px;
  display: flex;
  align-items: center;
  gap: 14px;
  transition: all 0.2s;
  &:hover {
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.06);
    border-color: #CBD5E1;
  }
}

.kpi-icon {
  width: 46px;
  height: 46px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.kpi-label {
  font-size: 12px;
  color: #94A3B8;
  margin-bottom: 2px;
}

.kpi-value {
  font-size: 24px;
  font-weight: 700;
  color: #1E293B;
  line-height: 1.2;
}

.kpi-sub {
  font-size: 11px;
  color: #94A3B8;
  margin-top: 2px;
}

.mb16 {
  margin-bottom: 16px;
}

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
  margin-bottom: 10px;
  display: flex;
  align-items: center;
  gap: 6px;
}

.chart-body {
  width: 100%;
  height: 260px;
}

.table-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  overflow: hidden;
}

.table-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 14px 20px;
  border-bottom: 1px solid #F1F5F9;
}

.table-title {
  font-size: 14px;
  font-weight: 600;
  color: #1E293B;
  display: flex;
  align-items: center;
  gap: 6px;
}

@media (max-width: 1200px) {
  .kpi-grid {
    grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
  }
}

@media (max-width: 768px) {
  .kpi-grid {
    grid-template-columns: repeat(2, 1fr);
  }
}
</style>
