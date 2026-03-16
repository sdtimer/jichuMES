<template>
   <div class="app-container dashboard-page">
      <!-- Real-time Stats Cards -->
      <el-row :gutter="16" class="mb16">
         <el-col :span="6" v-for="item in statsCards" :key="item.key">
            <div class="stats-card" :class="item.class">
               <div class="stats-icon" :style="{ background: item.bg, color: item.color }">
                  <el-icon :size="24"><component :is="item.icon" /></el-icon>
               </div>
               <div class="stats-info">
                  <div class="stats-count">
                     <span v-if="item.pulse" class="pulse-dot" :style="{ background: item.color }"></span>
                     {{ item.count }}
                  </div>
                  <div class="stats-label">{{ item.label }}</div>
               </div>
            </div>
         </el-col>
      </el-row>

      <!-- Alert Banner -->
      <el-alert v-if="urgentCount > 0" type="error" :closable="false" class="mb16">
         <template #title>
            <span style="font-weight: 600;">⚠️ 紧急告警：当前有 {{ urgentCount }} 个紧急异常待处理！</span>
         </template>
      </el-alert>

      <!-- Main Content -->
      <el-row :gutter="16" class="mb16">
         <!-- Left: Charts -->
         <el-col :span="16">
            <div class="chart-card mb16">
               <div class="chart-header">
                  <span class="chart-title">今日异常趋势</span>
                  <el-tag size="small" type="info">自动刷新: {{ countdown }}s</el-tag>
               </div>
               <div ref="trendChartRef" class="chart-container"></div>
            </div>

            <el-row :gutter="16">
               <el-col :span="12">
                  <div class="chart-card">
                     <div class="chart-header">
                        <span class="chart-title">异常类型分布</span>
                     </div>
                     <div ref="typeChartRef" class="chart-container-small"></div>
                  </div>
               </el-col>
               <el-col :span="12">
                  <div class="chart-card">
                     <div class="chart-header">
                        <span class="chart-title">严重程度分布</span>
                     </div>
                     <div ref="severityChartRef" class="chart-container-small"></div>
                  </div>
               </el-col>
            </el-row>
         </el-col>

         <!-- Right: Active Exceptions -->
         <el-col :span="8">
            <div class="list-card">
               <div class="list-header">
                  <span class="list-title">活跃异常</span>
                  <el-badge :value="activeExceptions.length" type="danger" />
               </div>
               <div class="exception-list">
                  <div v-for="exc in activeExceptions" :key="exc.id" class="exception-item" @click="handleView(exc)">
                     <div class="exc-header">
                        <el-tag :type="getSeverityType(exc.severity)" size="small">{{ exc.severity }}</el-tag>
                        <span class="exc-time">{{ formatTime(exc.reportTime) }}</span>
                     </div>
                     <div class="exc-title">{{ exc.exceptionType }}</div>
                     <div class="exc-desc">{{ exc.description }}</div>
                     <div class="exc-footer">
                        <span class="exc-line">{{ exc.lineName }}</span>
                        <el-tag v-if="exc.status === 'PENDING'" type="danger" size="small">待处理</el-tag>
                        <el-tag v-else-if="exc.status === 'PROCESSING'" type="warning" size="small">处理中</el-tag>
                     </div>
                  </div>
                  <el-empty v-if="activeExceptions.length === 0" description="暂无活跃异常" :image-size="80" />
               </div>
            </div>
         </el-col>
      </el-row>

      <!-- Line Status -->
      <div class="chart-card">
         <div class="chart-header">
            <span class="chart-title">产线异常状态</span>
         </div>
         <div ref="lineStatusChartRef" class="chart-container"></div>
      </div>

      <!-- Exception Detail Dialog -->
      <el-dialog v-model="detailVisible" title="异常详情" width="700px">
         <div v-if="currentException">
            <el-descriptions :column="2" border>
               <el-descriptions-item label="异常编码">{{ currentException.exceptionCode }}</el-descriptions-item>
               <el-descriptions-item label="异常类型">{{ currentException.exceptionType }}</el-descriptions-item>
               <el-descriptions-item label="严重程度">
                  <el-tag :type="getSeverityType(currentException.severity)">{{ currentException.severity }}</el-tag>
               </el-descriptions-item>
               <el-descriptions-item label="状态">
                  <el-tag :type="getStatusType(currentException.status)">{{ getStatusLabel(currentException.status) }}</el-tag>
               </el-descriptions-item>
               <el-descriptions-item label="产线">{{ currentException.lineName }}</el-descriptions-item>
               <el-descriptions-item label="工单">{{ currentException.woCode }}</el-descriptions-item>
               <el-descriptions-item label="上报时间" :span="2">{{ currentException.reportTime }}</el-descriptions-item>
               <el-descriptions-item label="描述" :span="2">{{ currentException.description }}</el-descriptions-item>
            </el-descriptions>
         </div>
      </el-dialog>
   </div>
</template>

<script setup name="ExceptionDashboard">
import { ref, reactive, onMounted, onBeforeUnmount } from 'vue'
import { listException } from '@/api/mes/quality/exception'
import * as echarts from 'echarts'
import { WarningFilled, Clock, CircleCheck, Loading } from '@element-plus/icons-vue'

const statsCards = ref([
   { key: 'today', label: '今日异常', count: 0, icon: WarningFilled, bg: '#FEF2F2', color: '#EF4444', pulse: true, class: 'urgent' },
   { key: 'pending', label: '待处理', count: 0, icon: Clock, bg: '#FFF7ED', color: '#F97316', class: 'warning' },
   { key: 'processing', label: '处理中', count: 0, icon: Loading, bg: '#FEF9C3', color: '#EAB308', class: 'info' },
   { key: 'resolved', label: '已解决', count: 0, icon: CircleCheck, bg: '#F0FDF4', color: '#22C55E', class: 'success' }
])

const urgentCount = ref(0)
const countdown = ref(30)
const activeExceptions = ref([])
const detailVisible = ref(false)
const currentException = ref(null)

let trendChart = null
let typeChart = null
let severityChart = null
let lineStatusChart = null
let refreshTimer = null
let countdownTimer = null

const trendChartRef = ref(null)
const typeChartRef = ref(null)
const severityChartRef = ref(null)
const lineStatusChartRef = ref(null)

onMounted(() => {
   initCharts()
   loadData()
   startAutoRefresh()
   window.addEventListener('resize', handleResize)
})

onBeforeUnmount(() => {
   stopAutoRefresh()
   window.removeEventListener('resize', handleResize)
   disposeCharts()
})

function initCharts() {
   trendChart = echarts.init(trendChartRef.value)
   typeChart = echarts.init(typeChartRef.value)
   severityChart = echarts.init(severityChartRef.value)
   lineStatusChart = echarts.init(lineStatusChartRef.value)
}

function loadData() {
   const today = new Date().toISOString().split('T')[0]
   
   listException({ startDate: today, endDate: today }).then(res => {
      const data = res.rows || []
      updateStats(data)
      updateActiveExceptions(data)
      updateTrendChart(data)
      updateTypeChart(data)
      updateSeverityChart(data)
      updateLineStatusChart(data)
   })
}

function updateStats(data) {
   const todayCount = data.length
   const pendingCount = data.filter(d => d.status === 'PENDING').length
   const processingCount = data.filter(d => d.status === 'PROCESSING').length
   const resolvedCount = data.filter(d => d.status === 'RESOLVED').length
   
   statsCards.value[0].count = todayCount
   statsCards.value[1].count = pendingCount
   statsCards.value[2].count = processingCount
   statsCards.value[3].count = resolvedCount
   
   urgentCount.value = data.filter(d => d.severity === 'CRITICAL' && d.status !== 'RESOLVED').length
}

function updateActiveExceptions(data) {
   activeExceptions.value = data
      .filter(d => d.status === 'PENDING' || d.status === 'PROCESSING')
      .sort((a, b) => {
         const severityOrder = { 'CRITICAL': 0, 'HIGH': 1, 'MEDIUM': 2, 'LOW': 3 }
         return severityOrder[a.severity] - severityOrder[b.severity]
      })
      .slice(0, 10)
}

function updateTrendChart(data) {
   const hourMap = {}
   for (let i = 0; i < 24; i++) {
      hourMap[i] = 0
   }
   
   data.forEach(d => {
      if (d.reportTime) {
         const hour = parseInt(d.reportTime.split(' ')[1].split(':')[0])
         hourMap[hour]++
      }
   })
   
   const hours = Object.keys(hourMap).map(h => `${h}:00`)
   const values = Object.values(hourMap)
   
   const option = {
      tooltip: { trigger: 'axis' },
      xAxis: { type: 'category', data: hours, axisLabel: { interval: 2 } },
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
   trendChart.setOption(option)
}

function updateTypeChart(data) {
   const typeMap = {}
   data.forEach(d => {
      const type = d.exceptionType || '未知'
      typeMap[type] = (typeMap[type] || 0) + 1
   })
   
   const pieData = Object.keys(typeMap).map(k => ({ name: k, value: typeMap[k] }))
   
   const option = {
      tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
      legend: { bottom: 5, left: 'center' },
      series: [{
         type: 'pie',
         radius: ['40%', '70%'],
         data: pieData,
         emphasis: { itemStyle: { shadowBlur: 10, shadowOffsetX: 0, shadowColor: 'rgba(0, 0, 0, 0.5)' } }
      }]
   }
   typeChart.setOption(option)
}

function updateSeverityChart(data) {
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
      legend: { bottom: 5, left: 'center' },
      series: [{
         type: 'pie',
         radius: ['40%', '70%'],
         data: pieData,
         emphasis: { itemStyle: { shadowBlur: 10, shadowOffsetX: 0, shadowColor: 'rgba(0, 0, 0, 0.5)' } }
      }]
   }
   severityChart.setOption(option)
}

function updateLineStatusChart(data) {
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
   lineStatusChart.setOption(option)
}

function startAutoRefresh() {
   refreshTimer = setInterval(() => {
      loadData()
      countdown.value = 30
   }, 30000)
   
   countdownTimer = setInterval(() => {
      countdown.value--
      if (countdown.value <= 0) countdown.value = 30
   }, 1000)
}

function stopAutoRefresh() {
   if (refreshTimer) clearInterval(refreshTimer)
   if (countdownTimer) clearInterval(countdownTimer)
}

function handleResize() {
   trendChart?.resize()
   typeChart?.resize()
   severityChart?.resize()
   lineStatusChart?.resize()
}

function disposeCharts() {
   trendChart?.dispose()
   typeChart?.dispose()
   severityChart?.dispose()
   lineStatusChart?.dispose()
}

function handleView(row) {
   currentException.value = row
   detailVisible.value = true
}

function getSeverityType(severity) {
   const map = { 'CRITICAL': 'danger', 'HIGH': 'warning', 'MEDIUM': 'info', 'LOW': 'success' }
   return map[severity] || 'info'
}

function getStatusType(status) {
   const map = { 'PENDING': 'danger', 'PROCESSING': 'warning', 'RESOLVED': 'success', 'CLOSED': 'info' }
   return map[status] || 'info'
}

function getStatusLabel(status) {
   const map = { 'PENDING': '待处理', 'PROCESSING': '处理中', 'RESOLVED': '已解决', 'CLOSED': '已关闭' }
   return map[status] || status
}

function formatTime(time) {
   if (!time) return ''
   return time.split(' ')[1].substring(0, 5)
}
</script>

<style scoped lang="scss">
/* Design System: Liansu MES - Exception Dashboard Page */
/* Primary: #2563EB | CTA: #F97316 | Background: #EFF6FF | Text: #1E40AF */

.dashboard-page {
   background: #EFF6FF;
   padding: 16px;
}

.mb16 { margin-bottom: 16px; }

/* Stats Cards */
.stats-card {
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

.stats-card:hover {
   box-shadow: 0 4px 6px rgba(37,99,235,0.1);
   border-color: #2563EB;
   transform: translateY(-2px);
}

.stats-card.urgent:hover {
   border-color: #EF4444;
}

.stats-icon {
   width: 52px;
   height: 52px;
   border-radius: 12px;
   display: flex;
   align-items: center;
   justify-content: center;
   flex-shrink: 0;
}

.stats-info { flex: 1; }

.stats-count {
   font-size: 28px;
   font-weight: 700;
   color: #1E40AF;
   display: flex;
   align-items: center;
   letter-spacing: -0.02em;
}

.stats-label {
   font-size: 13px;
   color: #64748B;
   font-weight: 500;
}

.pulse-dot {
   display: inline-block;
   width: 8px;
   height: 8px;
   border-radius: 50%;
   margin-right: 8px;
   animation: pulse 2s infinite;
}

@keyframes pulse {
   0%, 100% { opacity: 1; }
   50% { opacity: 0.4; }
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
   display: flex;
   justify-content: space-between;
   align-items: center;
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

/* List Card */
.list-card {
   background: white;
   border: 2px solid #E2E8F0;
   border-radius: 12px;
   padding: 20px;
   box-shadow: 0 1px 2px rgba(0,0,0,0.05);
   height: 100%;
}

.list-header {
   display: flex;
   justify-content: space-between;
   align-items: center;
   margin-bottom: 16px;
   padding-bottom: 12px;
   border-bottom: 2px solid #2563EB;
}

.list-title {
   font-size: 15px;
   font-weight: 700;
   color: #1E40AF;
}

.exception-list {
   max-height: 680px;
   overflow-y: auto;
}

.exception-item {
   padding: 12px;
   border: 1px solid #E2E8F0;
   border-radius: 8px;
   margin-bottom: 12px;
   cursor: pointer;
   transition: all 150ms ease;
}

.exception-item:hover {
   background: #EFF6FF;
   border-color: #2563EB;
}

.exc-header {
   display: flex;
   justify-content: space-between;
   align-items: center;
   margin-bottom: 8px;
}

.exc-time {
   font-size: 12px;
   color: #64748B;
}

.exc-title {
   font-size: 14px;
   font-weight: 600;
   color: #1E40AF;
   margin-bottom: 4px;
}

.exc-desc {
   font-size: 13px;
   color: #64748B;
   margin-bottom: 8px;
   overflow: hidden;
   text-overflow: ellipsis;
   white-space: nowrap;
}

.exc-footer {
   display: flex;
   justify-content: space-between;
   align-items: center;
}

.exc-line {
   font-size: 12px;
   color: #64748B;
}
</style>
