<template>
  <div class="exception-stats">
    <!-- 搜索栏 -->
    <div class="search-card">
      <el-form :model="queryParams" ref="queryRef" :inline="true" label-width="80px">
        <el-form-item label="日期范围" prop="dateRange">
          <el-date-picker
            v-model="dateRange"
            type="daterange"
            range-separator="至"
            start-placeholder="开始日期"
            end-placeholder="结束日期"
            value-format="YYYY-MM-DD"
          />
        </el-form-item>
        <el-form-item label="异常类型" prop="exceptionType">
          <el-select v-model="queryParams.exceptionType" placeholder="全部类型" clearable style="width: 150px">
            <el-option label="设备异常" value="EQUIPMENT" />
            <el-option label="质量异常" value="QUALITY" />
            <el-option label="物料异常" value="MATERIAL" />
            <el-option label="其他" value="OTHER" />
          </el-select>
        </el-form-item>
        <el-form-item label="异常级别" prop="exceptionLevel">
          <el-select v-model="queryParams.exceptionLevel" placeholder="全部级别" clearable style="width: 150px">
            <el-option label="紧急" value="URGENT" />
            <el-option label="高" value="HIGH" />
            <el-option label="中" value="MEDIUM" />
            <el-option label="低" value="LOW" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
          <el-button icon="Refresh" @click="resetQuery">重置</el-button>
          <el-button type="warning" plain icon="Download" @click="handleExport">导出</el-button>
        </el-form-item>
      </el-form>
    </div>

    <!-- KPI 卡片 -->
    <div class="kpi-grid">
      <KpiCard
        label="异常总数"
        :value="summary.totalCount"
        :icon="Warning"
        iconBg="#FEF2F2"
        iconColor="#DC2626"
        :valueStyle="{ color: '#EF4444' }"
        :loading="loading"
      />
      <KpiCard
        label="平均处理时长"
        :value="summary.avgHandleTime"
        :icon="Timer"
        iconBg="#FFFBEB"
        iconColor="#D97706"
        sub="分钟"
        :loading="loading"
      />
      <KpiCard
        label="待处理数"
        :value="summary.pendingCount"
        :icon="Bell"
        iconBg="#EFF6FF"
        iconColor="#2563EB"
        :loading="loading"
      />
      <KpiCard
        label="已关闭数"
        :value="summary.closedCount"
        :icon="CircleCheck"
        iconBg="#F0FDF4"
        iconColor="#16A34A"
        :loading="loading"
      />
    </div>

    <!-- 图表区域 -->
    <el-row :gutter="16" class="chart-section">
      <el-col :span="8">
        <ChartCard title="类型分布" :icon="Warning" :loading="loading" :empty="statsList.length === 0">
          <div ref="typeChartRef" style="height: 280px"></div>
        </ChartCard>
      </el-col>
      <el-col :span="8">
        <ChartCard title="级别分布" :loading="loading" :empty="statsList.length === 0">
          <div ref="levelChartRef" style="height: 280px"></div>
        </ChartCard>
      </el-col>
      <el-col :span="8">
        <ChartCard title="处理时长趋势" :icon="Timer" :loading="loading" :empty="statsList.length === 0">
          <div ref="timeChartRef" style="height: 280px"></div>
        </ChartCard>
      </el-col>
    </el-row>

    <!-- 数据表格 -->
    <div class="table-card">
      <el-table
        v-loading="loading"
        :data="statsList"
        stripe
        :header-cell-style="{ background: '#F8FAFC', color: '#475569', fontWeight: 600 }"
      >
        <el-table-column label="异常类型" prop="exceptionType" width="120">
          <template #default="scope">
            <el-tag :type="getTypeTagType(scope.row.exceptionType)" size="small">
              {{ getTypeLabel(scope.row.exceptionType) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="异常级别" prop="exceptionLevel" width="100">
          <template #default="scope">
            <el-tag :type="getLevelType(scope.row.exceptionLevel)" size="small">
              {{ getLevelLabel(scope.row.exceptionLevel) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="数量" prop="count" width="80" align="right" />
        <el-table-column label="平均处理时长(分钟)" prop="avgHandleTime" width="150" align="right" />
        <el-table-column label="最短时长(分钟)" prop="minHandleTime" width="120" align="right" />
        <el-table-column label="最长时长(分钟)" prop="maxHandleTime" width="120" align="right" />
      </el-table>

      <pagination
        v-show="total > 0"
        :total="total"
        v-model:page="queryParams.pageNum"
        v-model:limit="queryParams.pageSize"
        @pagination="getList"
      />
    </div>
  </div>
</template>

<script setup name="ExceptionStats">
import { ref, onMounted, onBeforeUnmount, nextTick, computed } from 'vue'
import { listExceptionStats, exportExceptionStats } from '@/api/mes/report/exception'
import { download } from '@/utils/request'
import * as echarts from 'echarts'
import { Warning, Timer, Bell, CircleCheck } from '@element-plus/icons-vue'
import KpiCard from '@/components/mes/KpiCard.vue'
import ChartCard from '@/components/mes/ChartCard.vue'

const statsList = ref([])
const loading = ref(false)
const total = ref(0)
const dateRange = ref([])
const typeChartRef = ref(null)
const levelChartRef = ref(null)
const timeChartRef = ref(null)
let typeChart = null
let levelChart = null
let timeChart = null

const queryParams = ref({
  pageNum: 1,
  pageSize: 10,
  exceptionType: null,
  exceptionLevel: null,
  lineId: null
})

const summary = computed(() => {
  let totalCount = 0, avgHandleTime = 0, pendingCount = 0, closedCount = 0
  let totalTime = 0, countWithTime = 0
  statsList.value.forEach(item => {
    totalCount += item.count || 0
    if (item.avgHandleTime) {
      totalTime += item.avgHandleTime * item.count
      countWithTime += item.count
    }
  })
  avgHandleTime = countWithTime > 0 ? (totalTime / countWithTime).toFixed(1) : 0
  return { totalCount, avgHandleTime, pendingCount, closedCount }
})

const typeLabels = { EQUIPMENT: '设备异常', QUALITY: '质量异常', MATERIAL: '物料异常', OTHER: '其他' }
const levelLabels = { URGENT: '紧急', HIGH: '高', MEDIUM: '中', LOW: '低' }
const levelTypes = { URGENT: 'danger', HIGH: 'warning', MEDIUM: '', LOW: 'info' }
const typeTagTypes = { EQUIPMENT: 'danger', QUALITY: 'warning', MATERIAL: '', OTHER: 'info' }

function getTypeLabel(type) { return typeLabels[type] || type }
function getLevelLabel(level) { return levelLabels[level] || level }
function getLevelType(level) { return levelTypes[level] || '' }
function getTypeTagType(type) { return typeTagTypes[type] || '' }

function getList() {
  loading.value = true
  const params = { ...queryParams.value }
  if (dateRange.value && dateRange.value.length === 2) {
    params.startDate = dateRange.value[0]
    params.endDate = dateRange.value[1]
  }
  listExceptionStats(params).then(res => {
    statsList.value = res.rows || []
    total.value = res.total || 0
    loading.value = false
    updateCharts()
  }).catch(() => { loading.value = false })
}

function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

function resetQuery() {
  dateRange.value = []
  queryParams.value = { pageNum: 1, pageSize: 10, exceptionType: null, exceptionLevel: null, lineId: null }
  getList()
}

function handleExport() {
  const params = { ...queryParams.value }
  if (dateRange.value && dateRange.value.length === 2) {
    params.startDate = dateRange.value[0]
    params.endDate = dateRange.value[1]
  }
  const fileName = dateRange.value?.length === 2
    ? `异常统计报表_${dateRange.value[0]}_${dateRange.value[1]}.xlsx`
    : '异常统计报表.xlsx'
  exportExceptionStats(params).then(res => { download(res, fileName) })
}

// 类型分布 饼图颜色: 设备=红, 质量=橙, 物料=黄, 其他=蓝
const typeColorMap = { EQUIPMENT: '#EF4444', QUALITY: '#F59E0B', MATERIAL: '#EAB308', OTHER: '#3B82F6' }

function updateCharts() {
  if (!typeChart || !levelChart || !timeChart || statsList.value.length === 0) return

  // 类型分布饼图
  const typeData = statsList.value.map(item => ({
    name: getTypeLabel(item.exceptionType),
    value: item.count,
    itemStyle: { color: typeColorMap[item.exceptionType] || '#94A3B8' }
  }))
  typeChart.setOption({
    tooltip: {
      trigger: 'item',
      backgroundColor: '#fff',
      borderColor: '#E2E8F0',
      borderWidth: 1,
      textStyle: { color: '#334155', fontSize: 13 },
      formatter: '{b}: {c} ({d}%)'
    },
    legend: {
      orient: 'horizontal',
      bottom: 0,
      textStyle: { color: '#64748B', fontSize: 12 },
      itemWidth: 10,
      itemHeight: 10,
      itemGap: 12
    },
    series: [{
      type: 'pie',
      radius: '60%',
      center: ['50%', '45%'],
      data: typeData,
      label: { show: false },
      emphasis: {
        label: { show: true, fontSize: 13, fontWeight: 600 },
        itemStyle: { shadowBlur: 10, shadowOffsetX: 0, shadowColor: 'rgba(0, 0, 0, 0.15)' }
      },
      itemStyle: { borderColor: '#fff', borderWidth: 2 }
    }]
  })

  // 级别分布柱状图
  const levelData = statsList.value.map(item => ({
    name: getLevelLabel(item.exceptionLevel),
    value: item.count
  }))
  const levelColors = ['#EF4444', '#F59E0B', '#3B82F6', '#94A3B8']
  levelChart.setOption({
    tooltip: {
      trigger: 'axis',
      backgroundColor: '#fff',
      borderColor: '#E2E8F0',
      borderWidth: 1,
      textStyle: { color: '#334155', fontSize: 13 },
      axisPointer: { type: 'shadow' }
    },
    grid: { top: 20, right: 16, bottom: 30, left: 46 },
    xAxis: {
      type: 'category',
      data: levelData.map(d => d.name),
      axisLine: { lineStyle: { color: '#E2E8F0' } },
      axisLabel: { color: '#64748B', fontSize: 12 },
      axisTick: { show: false }
    },
    yAxis: {
      type: 'value',
      axisLine: { show: false },
      axisTick: { show: false },
      axisLabel: { color: '#64748B', fontSize: 12 },
      splitLine: { lineStyle: { color: '#F1F5F9', type: 'dashed' } }
    },
    series: [{
      type: 'bar',
      data: levelData.map((d, i) => ({
        value: d.value,
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: levelColors[i % levelColors.length] },
            { offset: 1, color: levelColors[i % levelColors.length] + '88' }
          ]),
          borderRadius: [6, 6, 0, 0]
        }
      })),
      barWidth: '40%'
    }]
  })

  // 处理时长趋势折线图
  const timeData = statsList.value.map(item => item.avgHandleTime)
  const labels = statsList.value.map(item => getTypeLabel(item.exceptionType))
  timeChart.setOption({
    tooltip: {
      trigger: 'axis',
      backgroundColor: '#fff',
      borderColor: '#E2E8F0',
      borderWidth: 1,
      textStyle: { color: '#334155', fontSize: 13 },
      axisPointer: { type: 'shadow' }
    },
    grid: { top: 20, right: 16, bottom: 30, left: 50 },
    xAxis: {
      type: 'category',
      data: labels,
      axisLine: { lineStyle: { color: '#E2E8F0' } },
      axisLabel: { color: '#64748B', fontSize: 11 },
      axisTick: { show: false }
    },
    yAxis: {
      type: 'value',
      name: '分钟',
      nameTextStyle: { color: '#94A3B8', fontSize: 12 },
      axisLine: { show: false },
      axisTick: { show: false },
      axisLabel: { color: '#64748B', fontSize: 12 },
      splitLine: { lineStyle: { color: '#F1F5F9', type: 'dashed' } }
    },
    series: [{
      type: 'line',
      data: timeData,
      smooth: true,
      symbol: 'circle',
      symbolSize: 8,
      itemStyle: { color: '#22C55E', borderWidth: 2, borderColor: '#fff' },
      lineStyle: { width: 3, color: '#22C55E' },
      areaStyle: {
        color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
          { offset: 0, color: 'rgba(34, 197, 94, 0.25)' },
          { offset: 1, color: 'rgba(34, 197, 94, 0.02)' }
        ])
      }
    }]
  })
}

function handleResize() {
  typeChart && typeChart.resize()
  levelChart && levelChart.resize()
  timeChart && timeChart.resize()
}

function initCharts() {
  nextTick(() => {
    if (typeChartRef.value) typeChart = echarts.init(typeChartRef.value)
    if (levelChartRef.value) levelChart = echarts.init(levelChartRef.value)
    if (timeChartRef.value) timeChart = echarts.init(timeChartRef.value)
    window.addEventListener('resize', handleResize)
  })
}

onMounted(() => {
  initCharts()
  // 默认查询最近30天
  const end = new Date()
  const start = new Date()
  start.setTime(start.getTime() - 3600 * 1000 * 24 * 30)
  dateRange.value = [start.toISOString().split('T')[0], end.toISOString().split('T')[0]]
  getList()
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', handleResize)
  typeChart && typeChart.dispose()
  levelChart && levelChart.dispose()
  timeChart && timeChart.dispose()
  typeChart = null
  levelChart = null
  timeChart = null
})
</script>

<style scoped lang="scss">
.exception-stats {
  padding: 20px;
  background: #F8FAFC;
  min-height: calc(100vh - 84px);
}

.search-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 20px;
  margin-bottom: 16px;

  :deep(.el-form-item) {
    margin-bottom: 0;
  }
}

.kpi-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 16px;
  margin-bottom: 16px;

  @media (max-width: 768px) {
    grid-template-columns: repeat(2, 1fr);
  }
}

.chart-section {
  margin-bottom: 16px;

  .el-col {
    margin-bottom: 0;
  }
}

.table-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 20px;
  margin-bottom: 16px;

  :deep(.el-table) {
    border-radius: 8px;
    overflow: hidden;

    th.el-table__cell {
      font-size: 13px;
    }
    td.el-table__cell {
      font-size: 13px;
    }
  }

  :deep(.pagination-container) {
    margin-top: 16px;
    padding: 0;
  }
}
</style>
