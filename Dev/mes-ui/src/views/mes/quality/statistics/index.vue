<template>
   <div class="app-container statistics-page">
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

      <!-- Filter Bar -->
      <div class="filter-bar mb16">
         <span class="filter-label">时间范围：</span>
         <el-date-picker v-model="dateRange" type="daterange" range-separator="~" 
            start-placeholder="开始日期" end-placeholder="结束日期" 
            style="width: 280px" value-format="YYYY-MM-DD" @change="handleQuery" />
         <el-select v-model="queryParams.lineId" placeholder="全部产线" clearable style="width: 140px" @change="handleQuery">
            <el-option v-for="item in lineOptions" :key="item.id" :label="item.lineName" :value="item.id" />
         </el-select>
         <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </div>

      <!-- Charts Row 1 -->
      <el-row :gutter="16" class="mb16">
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-header">
                  <span class="chart-title">检验次数趋势</span>
               </div>
               <div ref="trendChartRef" class="chart-container"></div>
            </div>
         </el-col>
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-header">
                  <span class="chart-title">合格率趋势</span>
               </div>
               <div ref="passRateChartRef" class="chart-container"></div>
            </div>
         </el-col>
      </el-row>

      <!-- Charts Row 2 -->
      <el-row :gutter="16" class="mb16">
         <el-col :span="8">
            <div class="chart-card">
               <div class="chart-header">
                  <span class="chart-title">检验类型分布</span>
               </div>
               <div ref="typeChartRef" class="chart-container"></div>
            </div>
         </el-col>
         <el-col :span="16">
            <div class="chart-card">
               <div class="chart-header">
                  <span class="chart-title">产线合格率对比</span>
               </div>
               <div ref="linePassRateChartRef" class="chart-container"></div>
            </div>
         </el-col>
      </el-row>

      <!-- Charts Row 3 -->
      <el-row :gutter="16">
         <el-col :span="24">
            <div class="chart-card">
               <div class="chart-header">
                  <span class="chart-title">TOP10 失败检验项</span>
               </div>
               <div ref="failItemsChartRef" class="chart-container"></div>
            </div>
         </el-col>
      </el-row>
   </div>
</template>

<script setup name="QualityStatistics">
import { ref, reactive, onMounted, onBeforeUnmount } from 'vue'
import { listCheck } from '@/api/mes/quality/check'
import { listLine } from '@/api/mes/basedata/line'
import * as echarts from 'echarts'
import { Tickets, CircleCheck, WarningFilled, User } from '@element-plus/icons-vue'

const dateRange = ref([])
const queryParams = reactive({
   lineId: null,
   startDate: null,
   endDate: null
})

const lineOptions = ref([])
const kpiCards = ref([
   { key: 'total', label: '总检验次数', value: 0, icon: Tickets, bg: '#EFF6FF', color: '#2563EB' },
   { key: 'passRate', label: '合格率', value: '0', unit: '%', icon: CircleCheck, bg: '#F0FDF4', color: '#22C55E' },
   { key: 'fail', label: '不合格次数', value: 0, icon: WarningFilled, bg: '#FEF2F2', color: '#EF4444' },
   { key: 'inspector', label: '检验员数', value: 0, icon: User, bg: '#FFF7ED', color: '#F97316' }
])

let trendChart = null
let passRateChart = null
let typeChart = null
let linePassRateChart = null
let failItemsChart = null

const trendChartRef = ref(null)
const passRateChartRef = ref(null)
const typeChartRef = ref(null)
const linePassRateChartRef = ref(null)
const failItemsChartRef = ref(null)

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
   trendChart = echarts.init(trendChartRef.value)
   passRateChart = echarts.init(passRateChartRef.value)
   typeChart = echarts.init(typeChartRef.value)
   linePassRateChart = echarts.init(linePassRateChartRef.value)
   failItemsChart = echarts.init(failItemsChartRef.value)
}

function loadData() {
   const params = { ...queryParams }
   if (dateRange.value && dateRange.value.length === 2) {
      params.startDate = dateRange.value[0]
      params.endDate = dateRange.value[1]
   }
   
   listCheck(params).then(res => {
      const data = res.rows || []
      updateKPIs(data)
      updateTrendChart(data)
      updatePassRateChart(data)
      updateTypeChart(data)
      updateLinePassRateChart(data)
      updateFailItemsChart(data)
   })
}

function updateKPIs(data) {
   const total = data.length
   const passCount = data.filter(d => d.result === 'PASS').length
   const failCount = total - passCount
   const passRate = total > 0 ? ((passCount / total) * 100).toFixed(1) : '0'
   const inspectors = new Set(data.map(d => d.inspector)).size
   
   kpiCards.value[0].value = total
   kpiCards.value[1].value = passRate
   kpiCards.value[2].value = failCount
   kpiCards.value[3].value = inspectors
}

function updateTrendChart(data) {
   const dateMap = {}
   data.forEach(d => {
      const date = d.checkTime ? d.checkTime.split(' ')[0] : ''
      dateMap[date] = (dateMap[date] || 0) + 1
   })
   
   const dates = Object.keys(dateMap).sort()
   const values = dates.map(d => dateMap[d])
   
   const option = {
      tooltip: { trigger: 'axis' },
      xAxis: { type: 'category', data: dates, axisLabel: { rotate: 45 } },
      yAxis: { type: 'value' },
      series: [{
         name: '检验次数',
         type: 'line',
         data: values,
         smooth: true,
         itemStyle: { color: '#2563EB' },
         areaStyle: { color: 'rgba(37,99,235,0.1)' }
      }]
   }
   trendChart.setOption(option)
}

function updatePassRateChart(data) {
   const dateMap = {}
   data.forEach(d => {
      const date = d.checkTime ? d.checkTime.split(' ')[0] : ''
      if (!dateMap[date]) dateMap[date] = { total: 0, pass: 0 }
      dateMap[date].total++
      if (d.result === 'PASS') dateMap[date].pass++
   })
   
   const dates = Object.keys(dateMap).sort()
   const rates = dates.map(d => ((dateMap[d].pass / dateMap[d].total) * 100).toFixed(1))
   
   const option = {
      tooltip: { trigger: 'axis', formatter: '{b}: {c}%' },
      xAxis: { type: 'category', data: dates, axisLabel: { rotate: 45 } },
      yAxis: { type: 'value', max: 100, axisLabel: { formatter: '{value}%' } },
      series: [{
         name: '合格率',
         type: 'line',
         data: rates,
         smooth: true,
         itemStyle: { color: '#22C55E' },
         areaStyle: { color: 'rgba(34,197,94,0.1)' }
      }]
   }
   passRateChart.setOption(option)
}

function updateTypeChart(data) {
   const typeMap = {}
   data.forEach(d => {
      const type = d.checkType || '未知'
      typeMap[type] = (typeMap[type] || 0) + 1
   })
   
   const pieData = Object.keys(typeMap).map(k => ({ name: k, value: typeMap[k] }))
   
   const option = {
      tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
      legend: { bottom: 10 },
      series: [{
         type: 'pie',
         radius: ['40%', '70%'],
         data: pieData,
         emphasis: { itemStyle: { shadowBlur: 10, shadowOffsetX: 0, shadowColor: 'rgba(0, 0, 0, 0.5)' } }
      }]
   }
   typeChart.setOption(option)
}

function updateLinePassRateChart(data) {
   const lineMap = {}
   data.forEach(d => {
      const line = d.lineName || '未知'
      if (!lineMap[line]) lineMap[line] = { total: 0, pass: 0 }
      lineMap[line].total++
      if (d.result === 'PASS') lineMap[line].pass++
   })
   
   const lines = Object.keys(lineMap)
   const rates = lines.map(l => ((lineMap[l].pass / lineMap[l].total) * 100).toFixed(1))
   
   const option = {
      tooltip: { trigger: 'axis', formatter: '{b}: {c}%' },
      xAxis: { type: 'category', data: lines, axisLabel: { rotate: 45 } },
      yAxis: { type: 'value', max: 100, axisLabel: { formatter: '{value}%' } },
      series: [{
         name: '合格率',
         type: 'bar',
         data: rates,
         itemStyle: { color: '#2563EB' }
      }]
   }
   linePassRateChart.setOption(option)
}

function updateFailItemsChart(data) {
   const failData = data.filter(d => d.result === 'FAIL')
   const itemMap = {}
   
   failData.forEach(d => {
      if (d.details && Array.isArray(d.details)) {
         d.details.forEach(detail => {
            if (detail.result === 'FAIL') {
               const item = detail.itemName || '未知'
               itemMap[item] = (itemMap[item] || 0) + 1
            }
         })
      }
   })
   
   const sorted = Object.entries(itemMap).sort((a, b) => b[1] - a[1]).slice(0, 10)
   const items = sorted.map(s => s[0])
   const counts = sorted.map(s => s[1])
   
   const option = {
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      grid: { left: '15%' },
      xAxis: { type: 'value' },
      yAxis: { type: 'category', data: items },
      series: [{
         name: '失败次数',
         type: 'bar',
         data: counts,
         itemStyle: { color: '#EF4444' }
      }]
   }
   failItemsChart.setOption(option)
}

function handleResize() {
   trendChart?.resize()
   passRateChart?.resize()
   typeChart?.resize()
   linePassRateChart?.resize()
   failItemsChart?.resize()
}

function disposeCharts() {
   trendChart?.dispose()
   passRateChart?.dispose()
   typeChart?.dispose()
   linePassRateChart?.dispose()
   failItemsChart?.dispose()
}

function handleQuery() {
   loadData()
}

function resetQuery() {
   dateRange.value = []
   queryParams.lineId = null
   loadData()
}
</script>

<style scoped lang="scss">
/* Design System: Liansu MES - Quality Statistics Page */
/* Primary: #2563EB | CTA: #F97316 | Background: #EFF6FF | Text: #1E40AF */

.statistics-page {
   background: #EFF6FF;
   padding: 16px;
}

.mb16 { margin-bottom: 16px; }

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

/* Chart Cards */
.chart-card {
   background: white;
   border: 2px solid #E2E8F0;
   border-radius: 12px;
   padding: 20px;
   box-shadow: 0 1px 2px rgba(0,0,0,0.05);
   transition: all 200ms ease;
}

.chart-card:hover {
   box-shadow: 0 4px 6px rgba(37,99,235,0.1);
   border-color: #2563EB;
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
</style>
