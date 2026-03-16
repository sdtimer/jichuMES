<template>
  <div class="app-container dashboard">
    <!-- Welcome Bar -->
    <div class="welcome-bar">
      <div class="welcome-info">
        <div class="welcome-title">欢迎回来，{{ nickName }}</div>
        <div class="welcome-subtitle">今日白班 · 一号挤出车间 + 二号挤出车间 · 8条产线运行中</div>
      </div>
      <div class="welcome-actions">
        <el-button type="primary" @click="$router.push('/mes/production/workorder')">
          <el-icon><Plus /></el-icon> 新建工单
        </el-button>
        <el-button @click="$router.push('/mes/production/report')">
          <el-icon><Promotion /></el-icon> 扫码报工
        </el-button>
      </div>
    </div>

    <!-- KPI Cards -->
    <div class="kpi-row">
      <div class="kpi-col" v-for="kpi in kpiList" :key="kpi.label">
        <div class="kpi-card" @click="kpi.route && $router.push(kpi.route)">
          <div class="kpi-icon" :style="{ background: kpi.iconBg, color: kpi.iconColor }">
            <el-icon :size="24"><component :is="kpi.icon" /></el-icon>
          </div>
          <div class="kpi-info">
            <div class="kpi-label">{{ kpi.label }}</div>
            <div class="kpi-value" :style="kpi.valueStyle || {}">{{ kpi.value }}</div>
            <div class="kpi-change" :class="kpi.changeClass">{{ kpi.change }}</div>
          </div>
        </div>
      </div>
    </div>

    <!-- Quick Actions -->
    <div class="quick-actions-row">
      <div class="qa-col" v-for="action in quickActions" :key="action.label">
        <div class="quick-action" @click="action.route && $router.push(action.route)">
          <div class="qa-icon" :style="{ background: action.iconBg, color: action.iconColor }">
            <el-icon :size="22"><component :is="action.icon" /></el-icon>
          </div>
          <div class="qa-label">{{ action.label }}</div>
        </div>
      </div>
    </div>

    <!-- Production Line Status + Trend Chart -->
    <el-row :gutter="16" class="section-row">
      <el-col :xs="24" :sm="24" :md="12" :lg="12">
        <el-card shadow="hover" class="section-card">
          <template #header>
            <div class="card-header">
              <span class="card-title"><el-icon><Cpu /></el-icon> 产线实时状态</span>
              <el-tag type="success" size="small" round>8/8 运行中</el-tag>
            </div>
          </template>
          <div class="line-status-list">
            <div class="line-status-card" v-for="line in lineStatusList" :key="line.code">
              <div class="line-status-icon" :style="{ background: line.iconBg, color: line.iconColor }">
                <el-icon :size="20"><component :is="line.icon" /></el-icon>
              </div>
              <div class="line-status-info">
                <div class="line-status-name">{{ line.code }} · {{ line.name }}</div>
                <div class="line-status-detail">{{ line.detail }}</div>
              </div>
              <div class="line-status-right">
                <div class="line-status-value" :style="{ color: line.valueColor }">{{ line.value }}</div>
                <div class="line-status-unit">{{ line.unit }}</div>
              </div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :xs="24" :sm="24" :md="12" :lg="12">
        <el-card shadow="hover" class="section-card">
          <template #header>
            <div class="card-header">
              <span class="card-title"><el-icon><TrendCharts /></el-icon> 近7日产量趋势</span>
            </div>
          </template>
          <div ref="trendChartRef" class="chart-container"></div>
        </el-card>
      </el-col>
    </el-row>

    <!-- Bottom Row: Capacity + Exceptions + Todo -->
    <el-row :gutter="16" class="section-row">
      <!-- Capacity Utilization -->
      <el-col :xs="24" :sm="24" :md="8" :lg="8">
        <el-card shadow="hover" class="section-card">
          <template #header>
            <div class="card-header">
              <span class="card-title"><el-icon><Odometer /></el-icon> 产能利用率</span>
            </div>
          </template>
          <div class="capacity-list">
            <div class="capacity-item" v-for="cap in capacityList" :key="cap.name">
              <div class="capacity-header">
                <span>{{ cap.name }}</span>
                <span class="capacity-pct" :style="{ color: cap.color }">{{ cap.label }}</span>
              </div>
              <el-progress :percentage="cap.pct" :color="cap.color" :show-text="false" :stroke-width="8" />
            </div>
          </div>
        </el-card>
      </el-col>

      <!-- Exception Distribution -->
      <el-col :xs="24" :sm="24" :md="8" :lg="8">
        <el-card shadow="hover" class="section-card">
          <template #header>
            <div class="card-header">
              <span class="card-title"><el-icon><WarnTriangleFilled /></el-icon> 异常分布</span>
            </div>
          </template>
          <div ref="exceptionChartRef" class="chart-container"></div>
        </el-card>
      </el-col>

      <!-- Todo List -->
      <el-col :xs="24" :sm="24" :md="8" :lg="8">
        <el-card shadow="hover" class="section-card">
          <template #header>
            <div class="card-header">
              <span class="card-title"><el-icon><Finished /></el-icon> 待办事项</span>
              <el-badge :value="todoList.length" type="danger" />
            </div>
          </template>
          <div class="todo-list">
            <div class="todo-item" v-for="(todo, idx) in todoList" :key="idx">
              <div class="todo-dot" :class="todo.level"></div>
              <div class="todo-info">
                <div class="todo-title">{{ todo.title }}</div>
                <div class="todo-meta">{{ todo.meta }}</div>
              </div>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup name="Index">
import { Plus, Promotion, Cpu, Odometer, Finished, TrendCharts, WarnTriangleFilled } from '@element-plus/icons-vue'
import * as echarts from 'echarts'
import useUserStore from '@/store/modules/user'

const userStore = useUserStore()
const nickName = computed(() => userStore.nickName || 'Admin')

const trendChartRef = ref(null)
const exceptionChartRef = ref(null)
let trendChart = null
let exceptionChart = null

// ==================== KPI Data ====================
const kpiList = reactive([
  {
    label: '今日产量',
    value: '12,580',
    change: 'kg · 较昨日 +8.2%',
    changeClass: 'up',
    icon: 'Box',
    iconBg: '#FFF7ED',
    iconColor: '#F97316',
    route: null
  },
  {
    label: '在产工单',
    value: '6',
    change: '2 待派工 · 1 已暂停',
    changeClass: '',
    icon: 'Document',
    iconBg: '#EFF6FF',
    iconColor: '#3B82F6',
    route: '/mes/production/workorder'
  },
  {
    label: '设备在线率',
    value: '92%',
    change: '51/55 台在线',
    changeClass: 'up',
    icon: 'Monitor',
    iconBg: '#F0FDF4',
    iconColor: '#22C55E',
    route: '/mes/basedata/equipment'
  },
  {
    label: '质检合格率',
    value: '98.5%',
    change: '今日 20 批次',
    changeClass: 'up',
    icon: 'CircleCheck',
    iconBg: '#FAF5FF',
    iconColor: '#A855F7',
    route: null
  },
  {
    label: '待处理异常',
    value: '3',
    change: '1 紧急 · 2 一般',
    changeClass: 'down',
    icon: 'Warning',
    iconBg: '#F1F5F9',
    iconColor: '#64748B',
    valueStyle: { color: '#EF4444' },
    route: null
  }
])

// ==================== Quick Actions ====================
const quickActions = reactive([
  { label: '创建订单', icon: 'DocumentAdd', iconBg: '#FFF7ED', iconColor: '#F97316', route: '/mes/production/order' },
  { label: '派工', icon: 'Position', iconBg: '#EFF6FF', iconColor: '#3B82F6', route: '/mes/production/workorder' },
  { label: '开始生产', icon: 'VideoPlay', iconBg: '#F0FDF4', iconColor: '#22C55E', route: '/mes/production/execution' },
  { label: '提交报工', icon: 'Select', iconBg: '#FAF5FF', iconColor: '#A855F7', route: '/mes/production/report' },
  { label: '基础数据', icon: 'Coin', iconBg: '#F1F5F9', iconColor: '#64748B', route: '/mes/basedata/workshop' }
])

// ==================== Line Status ====================
const lineStatusList = reactive([
  {
    code: 'PL005', name: 'HDPE大口径管材线',
    detail: 'WO-20260211-003 · HDPE-DN630 · 二号挤出车间',
    value: '2,180', unit: 'kg/h', valueColor: '#22C55E',
    icon: 'Lightning', iconBg: '#F0FDF4', iconColor: '#22C55E'
  },
  {
    code: 'PL003', name: 'PVC高速管材线',
    detail: 'WO-20260211-001 · PVC-DN110 · 一号挤出车间',
    value: '1,020', unit: 'kg/h', valueColor: '#22C55E',
    icon: 'Lightning', iconBg: '#F0FDF4', iconColor: '#22C55E'
  },
  {
    code: 'PL006', name: 'HDPE小口径盘管线',
    detail: 'WO-20260211-005 · HDPE-DN32 · 二号挤出车间',
    value: '785', unit: 'kg/h', valueColor: '#22C55E',
    icon: 'Lightning', iconBg: '#F0FDF4', iconColor: '#22C55E'
  },
  {
    code: 'PL001', name: '一号管材产线',
    detail: 'WO-20260211-002 · PVC-DN75 · 已暂停(换料)',
    value: '暂停', unit: '15min', valueColor: '#EAB308',
    icon: 'VideoPause', iconBg: '#FFFBEB', iconColor: '#D97706'
  }
])

// ==================== Capacity ====================
const capacityList = reactive([
  { name: 'PL005 HDPE大口径', pct: 99, label: '99%', color: '#22C55E' },
  { name: 'PL003 PVC高速', pct: 97, label: '97%', color: '#22C55E' },
  { name: 'PL006 HDPE盘管', pct: 98, label: '98%', color: '#22C55E' },
  { name: 'PL004 PVC发泡', pct: 85, label: '85%', color: '#F97316' },
  { name: 'PL001 一号管材', pct: 0, label: '0% (暂停)', color: '#EAB308' }
])

// ==================== Todo ====================
const todoList = reactive([
  { title: 'PL007 设备异常待处理', meta: 'PPR双管产线 · 切割机报警 · 10分钟前', level: 'urgent' },
  { title: 'WO-0211-008 待派工', meta: 'HDPE-DN315 · 计划产量 5,000kg', level: 'urgent' },
  { title: 'PL003 首检待确认', meta: 'PVC-DN110 · 质检员: 赵六', level: 'normal' },
  { title: 'WO-0211-009 待派工', meta: 'PPR-DN25 · 计划产量 2,000kg', level: 'normal' },
  { title: 'PL001 恢复生产确认', meta: '换料完成 · 等待操作员确认', level: 'low' },
  { title: '月度产量报表待导出', meta: '2026年1月 · 数据分析', level: 'low' }
])

// ==================== Charts ====================
function initTrendChart() {
  if (!trendChartRef.value) return
  trendChart = echarts.init(trendChartRef.value)
  trendChart.setOption({
    tooltip: { trigger: 'axis' },
    legend: { bottom: 0, data: ['一号挤出车间', '二号挤出车间'] },
    grid: { top: 10, right: 20, bottom: 40, left: 50 },
    xAxis: {
      type: 'category',
      data: ['02-05', '02-06', '02-07', '02-08', '02-09', '02-10', '02-11'],
      axisLine: { lineStyle: { color: '#E2E8F0' } },
      axisLabel: { color: '#64748B' }
    },
    yAxis: {
      type: 'value',
      axisLabel: { color: '#64748B', formatter: v => (v / 1000) + 'k' },
      splitLine: { lineStyle: { color: '#F1F5F9' } }
    },
    series: [
      {
        name: '一号挤出车间',
        type: 'line',
        smooth: true,
        data: [9200, 8800, 9500, 10100, 9800, 11200, 5800],
        lineStyle: { color: '#64748B', width: 2 },
        itemStyle: { color: '#64748B' },
        areaStyle: { color: 'rgba(100,116,139,0.08)' },
        symbol: 'circle',
        symbolSize: 6
      },
      {
        name: '二号挤出车间',
        type: 'line',
        smooth: true,
        data: [11500, 12200, 11800, 13000, 12500, 12800, 6780],
        lineStyle: { color: '#F97316', width: 2 },
        itemStyle: { color: '#F97316' },
        areaStyle: { color: 'rgba(249,115,22,0.08)' },
        symbol: 'circle',
        symbolSize: 6
      }
    ]
  })
}

function initExceptionChart() {
  if (!exceptionChartRef.value) return
  exceptionChart = echarts.init(exceptionChartRef.value)
  exceptionChart.setOption({
    tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
    legend: { bottom: 0, data: ['设备故障', '质量异常', '物料异常', '工艺异常'] },
    series: [
      {
        type: 'pie',
        radius: ['40%', '70%'],
        center: ['50%', '42%'],
        avoidLabelOverlap: false,
        label: { show: false },
        data: [
          { value: 5, name: '设备故障', itemStyle: { color: '#EF4444' } },
          { value: 3, name: '质量异常', itemStyle: { color: '#F97316' } },
          { value: 2, name: '物料异常', itemStyle: { color: '#EAB308' } },
          { value: 1, name: '工艺异常', itemStyle: { color: '#3B82F6' } }
        ]
      }
    ]
  })
}

function handleResize() {
  trendChart && trendChart.resize()
  exceptionChart && exceptionChart.resize()
}

onMounted(() => {
  nextTick(() => {
    initTrendChart()
    initExceptionChart()
  })
  window.addEventListener('resize', handleResize)
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', handleResize)
  trendChart && trendChart.dispose()
  exceptionChart && exceptionChart.dispose()
})
</script>

<style scoped lang="scss">
.dashboard {
  padding: 20px;
  background: #F8FAFC;
  min-height: calc(100vh - 84px);
}

/* Welcome Bar */
.welcome-bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 20px;
  flex-wrap: wrap;
  gap: 12px;
}
.welcome-title {
  font-size: 20px;
  font-weight: 700;
  color: #334155;
}
.welcome-subtitle {
  font-size: 13px;
  color: #64748B;
  margin-top: 4px;
}
.welcome-actions {
  display: flex;
  gap: 8px;
}

/* KPI Cards */
.kpi-row {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  gap: 16px;
  margin-bottom: 20px;
}
.kpi-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 20px;
  display: flex;
  align-items: flex-start;
  gap: 16px;
  cursor: pointer;
  transition: all 0.2s ease;
  height: 100%;
}
.kpi-card:hover {
  box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1);
  border-color: #94A3B8;
}
.kpi-icon {
  width: 48px;
  height: 48px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}
.kpi-info {
  flex: 1;
  min-width: 0;
}
.kpi-label {
  font-size: 13px;
  color: #64748B;
  margin-bottom: 4px;
}
.kpi-value {
  font-size: 28px;
  font-weight: 700;
  color: #334155;
  line-height: 1.2;
}
.kpi-change {
  font-size: 12px;
  margin-top: 4px;
  color: #64748B;
}
.kpi-change.up {
  color: #22C55E;
}
.kpi-change.down {
  color: #EF4444;
}

/* Quick Actions */
.quick-actions-row {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  gap: 16px;
  margin-bottom: 20px;
}
.quick-action {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  padding: 16px;
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  cursor: pointer;
  transition: all 0.2s ease;
  text-decoration: none;
  color: #334155;
  height: 100%;
}
.quick-action:hover {
  box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1);
  border-color: #F97316;
  transform: translateY(-2px);
}
.qa-icon {
  width: 44px;
  height: 44px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
}
.qa-label {
  font-size: 13px;
  font-weight: 500;
}

/* Section Cards */
.section-row {
  margin-bottom: 16px;
}
.section-card {
  height: 100%;
  :deep(.el-card__header) {
    padding: 14px 20px;
  }
  :deep(.el-card__body) {
    padding: 16px 20px;
  }
}
.card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.card-title {
  font-size: 15px;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 6px;
  color: #334155;
}

/* Line Status */
.line-status-list {
  display: flex;
  flex-direction: column;
  gap: 8px;
}
.line-status-card {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 16px;
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 8px;
  transition: all 0.2s ease;
  cursor: pointer;
}
.line-status-card:hover {
  box-shadow: 0 1px 3px 0 rgb(0 0 0 / 0.1);
  border-color: #94A3B8;
}
.line-status-icon {
  width: 40px;
  height: 40px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}
.line-status-info {
  flex: 1;
  min-width: 0;
}
.line-status-name {
  font-size: 13px;
  font-weight: 600;
  color: #334155;
}
.line-status-detail {
  font-size: 11px;
  color: #94A3B8;
  margin-top: 2px;
}
.line-status-right {
  text-align: right;
  flex-shrink: 0;
}
.line-status-value {
  font-size: 16px;
  font-weight: 700;
}
.line-status-unit {
  font-size: 11px;
  color: #94A3B8;
}

/* Chart Container */
.chart-container {
  width: 100%;
  height: 280px;
}

/* Capacity */
.capacity-list {
  display: flex;
  flex-direction: column;
  gap: 14px;
}
.capacity-item {
  .capacity-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    font-size: 13px;
    margin-bottom: 6px;
    color: #334155;
  }
  .capacity-pct {
    font-weight: 600;
  }
}

/* Todo */
.todo-list {
  display: flex;
  flex-direction: column;
}
.todo-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 0;
  border-bottom: 1px solid #E2E8F0;
  font-size: 13px;
  &:last-child {
    border-bottom: none;
  }
}
.todo-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  flex-shrink: 0;
  &.urgent { background: #EF4444; }
  &.normal { background: #F97316; }
  &.low { background: #3B82F6; }
}
.todo-info {
  flex: 1;
  min-width: 0;
}
.todo-title {
  font-weight: 500;
  color: #334155;
}
.todo-meta {
  font-size: 11px;
  color: #94A3B8;
  margin-top: 2px;
}

/* Responsive */
@media (max-width: 1200px) {
  .kpi-row {
    grid-template-columns: repeat(3, 1fr);
  }
  .quick-actions-row {
    grid-template-columns: repeat(3, 1fr);
  }
}
@media (max-width: 768px) {
  .welcome-bar {
    flex-direction: column;
    align-items: flex-start;
  }
  .kpi-row {
    grid-template-columns: repeat(2, 1fr);
  }
  .quick-actions-row {
    grid-template-columns: repeat(2, 1fr);
  }
  .kpi-value {
    font-size: 22px;
  }
}
</style>