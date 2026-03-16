<template>
  <div class="dashboard-page">
    <!-- 顶部: 产线选择 + 刷新 -->
    <div class="dashboard-toolbar">
      <el-select
        v-model="selectedLineId"
        placeholder="选择产线"
        @change="handleLineChange"
        class="line-select"
      >
        <el-option
          v-for="line in lineOptions"
          :key="line.id"
          :label="line.lineName"
          :value="line.id"
        />
      </el-select>
      <div class="toolbar-right">
        <span class="countdown-text">{{ countdown }}s 后刷新</span>
        <el-button :icon="Refresh" circle @click="refreshData" />
        <el-tooltip content="全屏大屏模式">
          <el-button :icon="FullScreen" circle @click="toggleFullscreen" />
        </el-tooltip>
      </div>
    </div>

    <!-- KPI 卡片区域 -->
    <div class="kpi-grid">
      <KpiCard
        label="当前工单"
        :value="dashboard.workOrderCode || '—'"
        :sub="dashboard.materialName || ''"
        :icon="Document"
        icon-bg="#EFF6FF"
        icon-color="#3B82F6"
        :loading="loading"
      />
      <KpiCard
        label="今日产量"
        :value="dashboard.todayQty || 0"
        :sub="`${dashboard.todayLength || 0} m / ${dashboard.todayWeight || 0} kg`"
        :icon="TrendCharts"
        icon-bg="#F0FDF4"
        icon-color="#22C55E"
        format="number"
        :loading="loading"
      />
      <KpiCard
        label="合格率"
        :value="dashboard.qualifiedRate || 0"
        sub="目标: 95%"
        :icon="CircleCheck"
        icon-bg="#FFFBEB"
        icon-color="#D97706"
        format="percent"
        :loading="loading"
      />
      <KpiCard
        label="待处理异常"
        :value="dashboard.pendingExceptionCount || 0"
        sub="需关注处理"
        :icon="Warning"
        icon-bg="#FEF2F2"
        icon-color="#DC2626"
        :value-style="(dashboard.pendingExceptionCount || 0) > 0 ? { color: '#EF4444' } : null"
        :loading="loading"
      />
    </div>

    <!-- 工单进度 -->
    <div class="section">
      <ChartCard title="工单进度" :icon="Document" :empty="!dashboard.workOrderCode">
        <div v-if="dashboard.workOrderCode" class="wo-progress">
          <div class="wo-info">
            <div class="wo-label">
              <span class="wo-tag">工单</span>
              {{ dashboard.workOrderCode }}
            </div>
            <div class="wo-label">
              <span class="wo-tag">物料</span>
              {{ dashboard.materialName }}
            </div>
          </div>
          <div class="wo-bar">
            <div class="wo-bar-header">
              <span class="wo-qty">{{ dashboard.completedQty || 0 }} / {{ dashboard.plannedQty || 0 }}</span>
              <span class="wo-percent">{{ dashboard.completionRate || 0 }}%</span>
            </div>
            <el-progress
              :percentage="parseFloat(dashboard.completionRate || 0)"
              :stroke-width="20"
              :status="progressStatus"
              :show-text="false"
            />
          </div>
        </div>
        <EmptyState v-else title="当前无生产中的工单" />
      </ChartCard>
    </div>

    <!-- 设备状态 -->
    <div class="section">
      <ChartCard title="设备状态" :icon="Monitor">
        <template #toolbar>
          <el-tag type="info" size="small" effect="plain" round>
            {{ dashboard.equipmentOnlineCount || 0 }} / {{ dashboard.equipmentTotalCount || 0 }} 在线
          </el-tag>
        </template>
        <div class="equipment-grid">
          <div
            v-for="(eq, index) in equipmentList"
            :key="index"
            class="eq-card"
            :class="eq.online ? 'eq-online' : 'eq-offline'"
          >
            <el-icon :size="22"><Monitor /></el-icon>
            <div class="eq-name">{{ eq.name }}</div>
            <StatusBadge
              :label="eq.online ? '在线' : '离线'"
              :type="eq.online ? 'success' : 'danger'"
              :pulse="eq.online"
            />
          </div>
        </div>
      </ChartCard>
    </div>

    <!-- 产量趋势图 -->
    <div class="section">
      <ChartCard title="近7天产量趋势" :icon="TrendCharts" :loading="loading">
        <div ref="trendChartRef" class="trend-chart" />
      </ChartCard>
    </div>
  </div>
</template>

<script setup name="ReportDashboard">
import { ref, onMounted, onUnmounted, computed, nextTick } from 'vue'
import { getDashboard } from '@/api/mes/report/dashboard'
import { listLine } from '@/api/mes/basedata/line'
import * as echarts from 'echarts'
import { Document, TrendCharts, CircleCheck, Warning, Monitor, Refresh, FullScreen } from '@element-plus/icons-vue'
import KpiCard from '@/components/mes/KpiCard.vue'
import ChartCard from '@/components/mes/ChartCard.vue'
import StatusBadge from '@/components/mes/StatusBadge.vue'
import EmptyState from '@/components/mes/EmptyState.vue'

// ── 状态 ──
const selectedLineId = ref(null)
const lineOptions = ref([])
const dashboard = ref({})
const loading = ref(false)
const trendChartRef = ref(null)
const countdown = ref(30)

let chartInstance = null
let refreshTimer = null
let countdownTimer = null

// 模拟设备数据
const equipmentList = ref([
  { name: '挤出机', online: true },
  { name: '定径台', online: true },
  { name: '冷却槽', online: true },
  { name: '牵引机', online: true },
  { name: '切割机', online: false },
  { name: '计米器', online: true },
  { name: '电子秤', online: true },
  { name: '其他', online: true }
])

// ── 计算属性 ──
const progressStatus = computed(() => {
  const rate = parseFloat(dashboard.value.completionRate || 0)
  if (rate >= 90) return 'success'
  if (rate >= 50) return ''
  return 'exception'
})

// ── 产线列表 ──
function getLineOptions() {
  listLine({ pageSize: 100 }).then(res => {
    lineOptions.value = res.rows || []
    if (lineOptions.value.length > 0 && !selectedLineId.value) {
      selectedLineId.value = lineOptions.value[0].id
      getDashboardData()
    }
  })
}

// ── 看板数据 ──
function getDashboardData() {
  if (!selectedLineId.value) return
  loading.value = true
  getDashboard(selectedLineId.value).then(res => {
    dashboard.value = res.data || {}
    updateTrendChart()
  }).finally(() => {
    loading.value = false
  })
}

function handleLineChange() {
  getDashboardData()
}

function refreshData() {
  countdown.value = 30
  getDashboardData()
}

// ── 趋势图 ──
function updateTrendChart() {
  if (!chartInstance) return
  const dates = []
  const data = []
  for (let i = 6; i >= 0; i--) {
    const d = new Date()
    d.setDate(d.getDate() - i)
    dates.push(d.toLocaleDateString('zh-CN', { month: '2-digit', day: '2-digit' }))
    data.push(Math.floor(Math.random() * 200) + 100)
  }

  const option = {
    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(255,255,255,0.96)',
      borderColor: '#E2E8F0',
      borderWidth: 1,
      textStyle: { color: '#334155', fontSize: 13 },
      formatter(params) {
        const p = params[0]
        return `<div style="font-weight:600;margin-bottom:4px">${p.axisValue}</div>
                <div style="color:#3B82F6">产量: <b>${p.value}</b></div>`
      }
    },
    grid: { top: 10, right: 20, bottom: 30, left: 50 },
    xAxis: {
      type: 'category',
      data: dates,
      axisLine: { lineStyle: { color: '#E2E8F0' } },
      axisTick: { show: false },
      axisLabel: { color: '#64748B', fontSize: 12 }
    },
    yAxis: {
      type: 'value',
      name: '产量',
      nameTextStyle: { color: '#94A3B8', fontSize: 12 },
      axisLine: { show: false },
      axisTick: { show: false },
      splitLine: { lineStyle: { color: '#F1F5F9', type: 'dashed' } },
      axisLabel: { color: '#64748B', fontSize: 12 }
    },
    series: [{
      data,
      type: 'line',
      smooth: true,
      symbol: 'circle',
      symbolSize: 6,
      lineStyle: { width: 2.5, color: '#3B82F6' },
      itemStyle: { color: '#3B82F6', borderWidth: 2, borderColor: '#fff' },
      areaStyle: {
        color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
          { offset: 0, color: 'rgba(59, 130, 246, 0.25)' },
          { offset: 1, color: 'rgba(59, 130, 246, 0.02)' }
        ])
      }
    }]
  }
  chartInstance.setOption(option, true)
}

function initChart() {
  nextTick(() => {
    if (trendChartRef.value) {
      chartInstance = echarts.init(trendChartRef.value)
      updateTrendChart()
    }
  })
}

// ── 图表自适应 ──
function handleResize() {
  chartInstance && chartInstance.resize()
}

// ── 全屏大屏模式 ──
function toggleFullscreen() {
  const el = document.querySelector('.dashboard-page')
  if (!document.fullscreenElement) {
    el?.requestFullscreen()
  } else {
    document.exitFullscreen()
  }
}

// ── 自动刷新 + 倒计时 ──
function startAutoRefresh() {
  countdownTimer = setInterval(() => {
    countdown.value--
    if (countdown.value <= 0) {
      countdown.value = 30
      getDashboardData()
    }
  }, 1000)
}

function stopAutoRefresh() {
  if (countdownTimer) {
    clearInterval(countdownTimer)
    countdownTimer = null
  }
  if (refreshTimer) {
    clearInterval(refreshTimer)
    refreshTimer = null
  }
}

// ── 生命周期 ──
onMounted(() => {
  getLineOptions()
  initChart()
  startAutoRefresh()
  window.addEventListener('resize', handleResize)
})

onUnmounted(() => {
  stopAutoRefresh()
  window.removeEventListener('resize', handleResize)
  if (chartInstance) {
    chartInstance.dispose()
    chartInstance = null
  }
})
</script>

<style scoped lang="scss">
.dashboard-page {
  background: #F8FAFC;
  padding: 20px;
  min-height: calc(100vh - 84px);
}

/* ── 顶部工具栏 ── */
.dashboard-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 16px;
}

.line-select {
  width: 220px;
  :deep(.el-input__wrapper) {
    border-radius: 8px;
  }
}

.toolbar-right {
  display: flex;
  align-items: center;
  gap: 12px;
}

.countdown-text {
  font-size: 13px;
  color: #94A3B8;
  font-variant-numeric: tabular-nums;
}

/* ── KPI 网格 ── */
.kpi-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 16px;
  margin-bottom: 16px;
}

/* ── 通用区块间距 ── */
.section {
  margin-bottom: 16px;
}

/* ── 工单进度 ── */
.wo-progress {
  display: flex;
  align-items: center;
  gap: 32px;
}

.wo-info {
  flex-shrink: 0;
  min-width: 240px;
}

.wo-label {
  font-size: 14px;
  color: #334155;
  line-height: 1;
  display: flex;
  align-items: center;
  gap: 8px;

  & + & {
    margin-top: 12px;
  }
}

.wo-tag {
  display: inline-block;
  font-size: 12px;
  font-weight: 500;
  color: #3B82F6;
  background: #EFF6FF;
  padding: 3px 8px;
  border-radius: 4px;
  line-height: 1;
}

.wo-bar {
  flex: 1;
  min-width: 0;
}

.wo-bar-header {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  margin-bottom: 8px;
}

.wo-qty {
  font-size: 13px;
  color: #64748B;
}

.wo-percent {
  font-size: 18px;
  font-weight: 700;
  color: #3B82F6;
}

/* ── 设备网格 ── */
.equipment-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 10px;
}

.eq-card {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  padding: 16px 8px;
  border-radius: 8px;
  transition: all 0.2s ease;
}

.eq-online {
  background: #F0FDF4;
  color: #16A34A;

  &:hover {
    background: #DCFCE7;
  }
}

.eq-offline {
  background: #FEF2F2;
  color: #DC2626;

  &:hover {
    background: #FEE2E2;
  }
}

.eq-name {
  font-size: 13px;
  font-weight: 500;
  color: #1E293B;
  text-align: center;
}

/* ── 趋势图 ── */
.trend-chart {
  width: 100%;
  height: 300px;
}

/* ── 全屏模式 ── */
.dashboard-page:fullscreen {
  overflow-y: auto;
  padding: 24px 32px;
}

/* ── 响应式 ── */
@media (max-width: 768px) {
  .kpi-grid {
    grid-template-columns: repeat(2, 1fr);
  }

  .equipment-grid {
    grid-template-columns: repeat(2, 1fr);
  }

  .wo-progress {
    flex-direction: column;
    gap: 16px;
  }

  .wo-info {
    min-width: unset;
    width: 100%;
  }
}
</style>
