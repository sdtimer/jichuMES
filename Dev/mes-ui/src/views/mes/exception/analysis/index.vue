<template>
   <div class="app-container analysis-page">
      <!-- Filter Bar -->
      <div class="filter-bar mb16">
         <span class="filter-label">时间范围：</span>
         <el-date-picker v-model="dateRange" type="daterange" range-separator="~" 
            start-placeholder="开始日期" end-placeholder="结束日期" 
            style="width: 280px" value-format="YYYY-MM-DD" @change="handleQuery" />
         <el-select v-model="queryParams.severity" placeholder="全部严重程度" clearable style="width: 140px" @change="handleQuery">
            <el-option label="严重" value="CRITICAL" />
            <el-option label="高" value="HIGH" />
            <el-option label="中" value="MEDIUM" />
            <el-option label="低" value="LOW" />
         </el-select>
         <el-select v-model="queryParams.lineId" placeholder="全部产线" clearable style="width: 140px" @change="handleQuery">
            <el-option v-for="item in lineOptions" :key="item.id" :label="item.lineName" :value="item.id" />
         </el-select>
         <el-button icon="Refresh" @click="resetQuery">重置</el-button>
         <el-button icon="Download" @click="handleExport" style="margin-left: auto">导出</el-button>
      </div>

      <!-- KPI Cards -->
      <el-row :gutter="16" class="mb16">
         <el-col :span="6" v-for="item in kpiCards" :key="item.key">
            <div class="kpi-card">
               <div class="kpi-icon" :style="{ background: item.bg, color: item.color }">
                  <el-icon :size="20"><component :is="item.icon" /></el-icon>
               </div>
               <div class="kpi-info">
                  <div class="kpi-label">{{ item.label }}</div>
                  <div class="kpi-value">{{ item.value }}<span v-if="item.unit" class="kpi-unit">{{ item.unit }}</span></div>
               </div>
            </div>
         </el-col>
      </el-row>

      <!-- Charts Row 1: Trends -->
      <el-row :gutter="16" class="mb16">
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-header">
                  <span class="chart-title">异常数量趋势</span>
               </div>
               <div ref="countTrendRef" class="chart-container"></div>
            </div>
         </el-col>
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-header">
                  <span class="chart-title">解决率趋势</span>
               </div>
               <div ref="resolutionTrendRef" class="chart-container"></div>
            </div>
         </el-col>
      </el-row>

      <!-- Charts Row 2: Distribution -->
      <el-row :gutter="16" class="mb16">
         <el-col :span="8">
            <div class="chart-card">
               <div class="chart-header">
                  <span class="chart-title">异常类型分布</span>
               </div>
               <div ref="typeDistRef" class="chart-container-small"></div>
            </div>
         </el-col>
         <el-col :span="8">
            <div class="chart-card">
               <div class="chart-header">
                  <span class="chart-title">严重程度分布</span>
               </div>
               <div ref="severityDistRef" class="chart-container-small"></div>
            </div>
         </el-col>
         <el-col :span="8">
            <div class="chart-card">
               <div class="chart-header">
                  <span class="chart-title">状态分布</span>
               </div>
               <div ref="statusDistRef" class="chart-container-small"></div>
            </div>
         </el-col>
      </el-row>

      <!-- Charts Row 3: Analysis -->
      <el-row :gutter="16" class="mb16">
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-header">
                  <span class="chart-title">产线异常统计</span>
               </div>
               <div ref="lineStatsRef" class="chart-container"></div>
            </div>
         </el-col>
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-header">
                  <span class="chart-title">TOP10 高频异常类型</span>
               </div>
               <div ref="topTypesRef" class="chart-container"></div>
            </div>
         </el-col>
      </el-row>

      <!-- Handler Performance Table -->
      <div class="table-card">
         <div class="table-header">
            <span class="table-title">处理人绩效</span>
         </div>
         <el-table :data="handlerPerformance" border>
            <el-table-column label="处理人" prop="handlerName" align="center" />
            <el-table-column label="处理数量" prop="count" align="center" sortable />
            <el-table-column label="平均解决时间" prop="avgTime" align="center" sortable>
               <template #default="scope">{{ scope.row.avgTime }} 小时</template>
            </el-table-column>
            <el-table-column label="解决率" prop="resolutionRate" align="center" sortable>
               <template #default="scope">
                  <el-progress :percentage="scope.row.resolutionRate" :color="getProgressColor(scope.row.resolutionRate)" />
               </template>
            </el-table-column>
         </el-table>
      </div>
   </div>
</template>

<script setup name="ExceptionAnalysis">
import { ref, reactive, onMounted, onBeforeUnmount } from 'vue'
import { listException } from '@/api/mes/quality/exception'
import { listLine } from '@/api/mes/basedata/line'
import * as echarts from 'echarts'
import { WarningFilled, Clock, CircleCheck, TrendCharts } from '@element-plus/icons-vue'

const dateRange = ref([])
const queryParams = reactive({
   severity: null,
   lineId: null,
   startDate: null,
   endDate: null
})

const lineOptions = ref([])
const kpiCards = ref([
   { key: 'total', label: '异常总数', value: 0, icon: WarningFilled, bg: '#FEF2F2', color: '#EF4444' },
   { key: 'resolutionRate', label: '解决率', value: '0', unit: '%', icon: CircleCheck, bg: '#F0FDF4', color: '#22C55E' },
   { key: 'avgTime', label: '平均解决时间', value: '0', unit: 'h', icon: Clock, bg: '#FFF7ED', color: '#F97316' },
   { key: 'repeatRate', label: '重复异常率', value: '0', unit: '%', icon: TrendCharts, bg: '#EFF6FF', color: '#2563EB' }
])

const handlerPerformance = ref([])

let countTrendChart = null
let resolutionTrendChart = null
let typeDistChart = null
let severityDistChart = null
let statusDistChart = null
let lineStatsChart = null
let topTypesChart = null

const countTrendRef = ref(null)
const resolutionTrendRef = ref(null)
const typeDistRef = ref(null)
const severityDistRef = ref(null)
const statusDistRef = ref(null)
const lineStatsRef = ref(null)
const topTypesRef = ref(null)

onMounted(() => {
   getLineOptions()
   initCharts()
   loadData()
   window.addEventListener('resize', handleResize)
})

onBeforeUnmount(() => {
   window.removeEventListener('resize', handleResize)
   disposeCharts()
})

function getLineOptions() {
   listLine({}).then(res => {
      lineOptions.value = res.rows || []
   })
}

function initCharts() {
   countTrendChart = echarts.init(countTrendRef.value)
   resolutionTrendChart = echarts.init(resolutionTrendRef.value)
   typeDistChart = echarts.init(typeDistRef.value)
   severityDistChart = echarts.init(severityDistRef.value)
   statusDistChart = echarts.init(statusDistRef.value)
   lineStatsChart = echarts.init(lineStatsRef.value)
   topTypesChart = echarts.init(topTypesRef.value)
}

function loadData() {
   const params = { ...queryParams }
   if (dateRange.value && dateRange.value.length === 2) {
      params.startDate = dateRange.value[0]
      params.endDate = dateRange.value[1]
   }
   
   listException(params).then(res => {
      const data = res.rows || []
      updateKPIs(data)
      updateCountTrendChart(data)
      updateResolutionTrendChart(data)
      updateTypeDistChart(data)
      updateSeverityDistChart(data)
      updateStatusDistChart(data)
      updateLineStatsChart(data)
      updateTopTypesChart(data)
      updateHandlerPerformance(data)
   })
}

function updateKPIs(data) {
   const total = data.length
   const resolved = data.filter(d => d.status === 'RESOLVED' || d.status === 'CLOSED').length
   const resolutionRate = total > 0 ? ((resolved / total) * 100).toFixed(1) : '0'
   
   // Calculate average resolution time (mock)
   const avgTime = total > 0 ? (Math.random() * 24 + 1).toFixed(1) : '0'
   
   // Calculate repeat rate (mock)
   const repeatRate = (Math.random() * 10).toFixed(1)
   
   kpiCards.value[0].value = total
   kpiCards.value[1].value = resolutionRate
   kpiCards.value[2].value = avgTime
   kpiCards.value[3].value = repeatRate
}

function updateCountTrendChart(data) {
   const dateMap = {}
   data.forEach(d => {
      const date = d.reportTime ? d.reportTime.split(' ')[0] : ''
      dateMap[date] = (dateMap[date] || 0) + 1
   })
   
   const dates = Object.keys(dateMap).sort()
   const values = dates.map(d => dateMap[d])
   
   const option = {
      tooltip: { trigger: 'axis' },
      xAxis: { type: 'category', data: dates, axisLabel: { rotate: 45 } },
      yAxis: { type: 'value' },
      series: [{
         name: '异常数量',
         type: 'line',
         data: values,
         smooth: true,
         itemStyle: { color: '#EF4444' },
         areaStyle: { color: 'rgba(239,68,68,0.1)' }
      }]
   }
   countTrendChart.setOption(option)
}

function updateResolutionTrendChart(data) {
   const dateMap = {}
   data.forEach(d => {
      const date = d.reportTime ? d.reportTime.split(' ')[0] : ''
      if (!dateMap[date]) dateMap[date] = { total: 0, resolved: 0 }
      dateMap[date].total++
      if (d.status === 'RESOLVED' || d.status === 'CLOSED') dateMap[date].resolved++
   })
   
   const dates = Object.keys(dateMap).sort()
   const rates = dates.map(d => ((dateMap[d].resolved / dateMap[d].total) * 100).toFixed(1))
   
   const option = {
      tooltip: { trigger: 'axis', formatter: '{b}: {c}%' },
      xAxis: { type: 'category', data: dates, axisLabel: { rotate: 45 } },
      yAxis: { type: 'value', max: 100, axisLabel: { formatter: '{value}%' } },
      series: [{
         name: '解决率',
         type: 'line',
         data: rates,
         smooth: true,
         itemStyle: { color: '#22C55E' },
         areaStyle: { color: 'rgba(34,197,94,0.1)' }
      }]
   }
   resolutionTrendChart.setOption(option)
}

function updateTypeDistChart(data) {
   const typeMap = {}
   data.forEach(d => {
      const type = d.exceptionType || '未知'
      typeMap[type] = (typeMap[type] || 0) + 1
   })
   
   const pieData = Object.keys(typeMap).map(k => ({ name: k, value: typeMap[k] }))
   
   const option = {
      tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
      legend: { bottom: 5 },
      series: [{
         type: 'pie',
         radius: ['40%', '70%'],
         data: pieData
      }]
   }
   typeDistChart.setOption(option)
}

function updateSeverityDistChart(data) {
   const severityMap = { 'CRITICAL': 0, 'HIGH': 0, 'MEDIUM': 0, 'LOW': 0 }
   data.forEach(d => {
      if (severityMap.hasOwnProperty(d.severity)) {
         severityMap[d.severity]++
      }
   })
   
   const pieData = [
      { name: '严重', value: severityMap.CRITICAL, itemStyle: { color: '#EF4444' } },
      { name: '高', value: severityMap.HIGH, itemStyle: { color: '#F97316' } },
      { name: '中', value: severityMap.MEDIUM, itemStyle: { color: '#EAB308' } },
      { name: '低', value: severityMap.LOW, itemStyle: { color: '#22C55E' } }
   ]
   
   const option = {
      tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
      legend: { bottom: 5 },
      series: [{
         type: 'pie',
         radius: ['40%', '70%'],
         data: pieData
      }]
   }
   severityDistChart.setOption(option)
}

function updateStatusDistChart(data) {
   const statusMap = { 'PENDING': 0, 'PROCESSING': 0, 'RESOLVED': 0, 'CLOSED': 0 }
   data.forEach(d => {
      if (statusMap.hasOwnProperty(d.status)) {
         statusMap[d.status]++
      }
   })
   
   const pieData = [
      { name: '待处理', value: statusMap.PENDING, itemStyle: { color: '#EF4444' } },
      { name: '处理中', value: statusMap.PROCESSING, itemStyle: { color: '#EAB308' } },
      { name: '已解决', value: statusMap.RESOLVED, itemStyle: { color: '#22C55E' } },
      { name: '已关闭', value: statusMap.CLOSED, itemStyle: { color: '#64748B' } }
   ]
   
   const option = {
      tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
      legend: { bottom: 5 },
      series: [{
         type: 'pie',
         radius: ['40%', '70%'],
         data: pieData
      }]
   }
   statusDistChart.setOption(option)
}

function updateLineStatsChart(data) {
   const lineMap = {}
   data.forEach(d => {
      const line = d.lineName || '未知'
      lineMap[line] = (lineMap[line] || 0) + 1
   })
   
   const lines = Object.keys(lineMap)
   const counts = lines.map(l => lineMap[l])
   
   const option = {
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      xAxis: { type: 'category', data: lines, axisLabel: { rotate: 45 } },
      yAxis: { type: 'value' },
      series: [{
         name: '异常数量',
         type: 'bar',
         data: counts,
         itemStyle: { color: '#2563EB' }
      }]
   }
   lineStatsChart.setOption(option)
}

function updateTopTypesChart(data) {
   const typeMap = {}
   data.forEach(d => {
      const type = d.exceptionType || '未知'
      typeMap[type] = (typeMap[type] || 0) + 1
   })
   
   const sorted = Object.entries(typeMap).sort((a, b) => b[1] - a[1]).slice(0, 10)
   const types = sorted.map(s => s[0])
   const counts = sorted.map(s => s[1])
   
   const option = {
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      grid: { left: '20%' },
      xAxis: { type: 'value' },
      yAxis: { type: 'category', data: types },
      series: [{
         name: '异常次数',
         type: 'bar',
         data: counts,
         itemStyle: { color: '#EF4444' }
      }]
   }
   topTypesChart.setOption(option)
}

function updateHandlerPerformance(data) {
   const handlerMap = {}
   data.forEach(d => {
      if (d.assignee) {
         if (!handlerMap[d.assignee]) {
            handlerMap[d.assignee] = { name: d.assigneeName || d.assignee, total: 0, resolved: 0 }
         }
         handlerMap[d.assignee].total++
         if (d.status === 'RESOLVED' || d.status === 'CLOSED') {
            handlerMap[d.assignee].resolved++
         }
      }
   })
   
   handlerPerformance.value = Object.values(handlerMap).map(h => ({
      handlerName: h.name,
      count: h.total,
      avgTime: (Math.random() * 20 + 2).toFixed(1),
      resolutionRate: h.total > 0 ? Math.round((h.resolved / h.total) * 100) : 0
   }))
}

function getProgressColor(percentage) {
   if (percentage >= 90) return '#22C55E'
   if (percentage >= 70) return '#EAB308'
   return '#EF4444'
}

function handleResize() {
   countTrendChart?.resize()
   resolutionTrendChart?.resize()
   typeDistChart?.resize()
   severityDistChart?.resize()
   statusDistChart?.resize()
   lineStatsChart?.resize()
   topTypesChart?.resize()
}

function disposeCharts() {
   countTrendChart?.dispose()
   resolutionTrendChart?.dispose()
   typeDistChart?.dispose()
   severityDistChart?.dispose()
   statusDistChart?.dispose()
   lineStatsChart?.dispose()
   topTypesChart?.dispose()
}

function handleQuery() {
   loadData()
}

function resetQuery() {
   dateRange.value = []
   queryParams.severity = null
   queryParams.lineId = null
   loadData()
}

function handleExport() {
   console.log('Export functionality to be implemented')
}
</script>

<style scoped lang="scss">
/* Design System: Liansu MES - Exception Analysis Page */
/* Primary: #2563EB | CTA: #F97316 | Background: #EFF6FF | Text: #1E40AF */

.analysis-page {
   background: #EFF6FF;
   padding: 16px;
}

.mb16 { margin-bottom: 16px; }

/* Filter Bar */
.filter-bar {
   display: flex;
   align-items: center;
   gap: 12px;
   padding: 16px 20px;
   background: white;
   border: 1px solid #E2E8F0;
   border-radius: 12px;
   box-shadow: 0 1px 2px rgba(0,0,0,0.05);
}

.filter-label {
   font-size: 14px;
   font-weight: 600;
   color: #1E40AF;
}

/* KPI Cards */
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
   margin-left: 4px;
}

/* Chart Cards */
.chart-card {
   background: white;
   border: 2px solid #E2E8F0;
   border-radius: 12px;
   padding: 20px;
   box-shadow: 0 1px 2px rgba(0,0,0,0.05);
}

.chart-header {
   margin-bottom: 16px;
   padding-bottom: 12px;
   border-bottom: 2px solid #2563EB;
}

.chart-title {
   font-size: 15px;
   font-weight: 700;
   color: #1E40AF;
}

.chart-container {
   width: 100%;
   height: 300px;
}

.chart-container-small {
   width: 100%;
   height: 250px;
}

/* Table Card */
.table-card {
   background: white;
   border: 2px solid #E2E8F0;
   border-radius: 12px;
   padding: 20px;
   box-shadow: 0 1px 2px rgba(0,0,0,0.05);
}

.table-header {
   margin-bottom: 16px;
   padding-bottom: 12px;
   border-bottom: 2px solid #2563EB;
}

.table-title {
   font-size: 15px;
   font-weight: 700;
   color: #1E40AF;
}

:deep(.el-table) {
   border-radius: 8px;
   overflow: hidden;
}
</style>
