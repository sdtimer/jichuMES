<template>
  <div class="monthly-report">
    <!-- 搜索栏 -->
    <div class="search-card">
      <el-form :model="queryParams" ref="queryRef" :inline="true" label-width="80px">
        <el-form-item label="月份" prop="yearMonth">
          <el-date-picker
            v-model="queryParams.yearMonth"
            type="month"
            placeholder="选择月份"
            value-format="YYYY-MM"
          />
        </el-form-item>
        <el-form-item label="产线" prop="lineId">
          <el-select v-model="queryParams.lineId" placeholder="全部产线" clearable style="width: 180px">
            <el-option v-for="line in lineOptions" :key="line.id" :label="line.lineName" :value="line.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="物料" prop="materialId">
          <el-select v-model="queryParams.materialId" placeholder="全部物料" clearable style="width: 180px">
            <el-option v-for="m in materialOptions" :key="m.id" :label="m.materialName" :value="m.id" />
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
        label="总产量"
        :value="summary.totalQty"
        :icon="Box"
        iconBg="#EFF6FF"
        iconColor="#3B82F6"
        format="number"
        :loading="loading"
      />
      <KpiCard
        label="总合格数"
        :value="summary.totalQualified"
        :icon="CircleCheck"
        iconBg="#F0FDF4"
        iconColor="#22C55E"
        format="number"
        :loading="loading"
      />
      <KpiCard
        label="平均合格率"
        :value="summary.avgQualifiedRate"
        :icon="TrendCharts"
        iconBg="#FFFBEB"
        iconColor="#D97706"
        format="percent"
        :loading="loading"
      />
      <KpiCard
        label="工单数"
        :value="summary.workOrderCount"
        :icon="Document"
        iconBg="#FAF5FF"
        iconColor="#9333EA"
        format="number"
        :loading="loading"
      />
    </div>

    <!-- 图表区域 -->
    <el-row :gutter="16" class="chart-section">
      <el-col :span="14">
        <ChartCard title="月度趋势" :icon="TrendCharts" :loading="loading" :empty="reportList.length === 0">
          <div ref="trendChartRef" style="height: 320px"></div>
        </ChartCard>
      </el-col>
      <el-col :span="10">
        <ChartCard title="物料分布" :loading="loading" :empty="reportList.length === 0">
          <div ref="pieChartRef" style="height: 320px"></div>
        </ChartCard>
      </el-col>
    </el-row>

    <!-- 数据表格 -->
    <div class="table-card">
      <el-table
        v-loading="loading"
        :data="reportList"
        stripe
        :header-cell-style="{ background: '#F8FAFC', color: '#475569', fontWeight: 600 }"
      >
        <el-table-column label="月份" prop="yearMonth" width="100" />
        <el-table-column label="产线" prop="lineName" width="120" />
        <el-table-column label="物料" prop="materialName" min-width="150" />
        <el-table-column label="总数量" prop="totalQty" width="90" align="right" />
        <el-table-column label="总长度(m)" prop="totalLength" width="110" align="right" />
        <el-table-column label="总重量(kg)" prop="totalWeight" width="110" align="right" />
        <el-table-column label="合格数" prop="totalQualified" width="90" align="right" />
        <el-table-column label="不合格数" prop="totalDefective" width="100" align="right" />
        <el-table-column label="合格率" width="90" align="right">
          <template #default="scope">
            <el-tag
              :type="scope.row.qualifiedRate >= 95 ? 'success' : scope.row.qualifiedRate >= 90 ? 'warning' : 'danger'"
              size="small"
            >
              {{ scope.row.qualifiedRate }}%
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="工单数" prop="workOrderCount" width="80" align="right" />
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

<script setup name="MonthlyReport">
import { ref, onMounted, onBeforeUnmount, nextTick, computed } from 'vue'
import { listMonthlyReport, exportMonthlyReport } from '@/api/mes/report/monthly'
import { listLine } from '@/api/mes/basedata/line'
import { listMaterial } from '@/api/mes/basedata/material'
import { download } from '@/utils/request'
import * as echarts from 'echarts'
import { Box, CircleCheck, TrendCharts, Document } from '@element-plus/icons-vue'
import KpiCard from '@/components/mes/KpiCard.vue'
import ChartCard from '@/components/mes/ChartCard.vue'

const reportList = ref([])
const loading = ref(false)
const total = ref(0)
const lineOptions = ref([])
const materialOptions = ref([])
const trendChartRef = ref(null)
const pieChartRef = ref(null)
let trendChart = null
let pieChart = null

const queryParams = ref({
  pageNum: 1,
  pageSize: 10,
  yearMonth: '',
  lineId: null,
  materialId: null
})

// 汇总数据
const summary = computed(() => {
  let totalQty = 0, totalQualified = 0, totalDefective = 0, workOrderCount = 0
  reportList.value.forEach(item => {
    totalQty += item.totalQty || 0
    totalQualified += item.totalQualified || 0
    totalDefective += item.totalDefective || 0
    workOrderCount += item.workOrderCount || 0
  })
  const avgRate = totalQty > 0 ? (totalQualified * 100 / totalQty).toFixed(2) : 0
  return { totalQty, totalQualified, totalDefective, workOrderCount, avgQualifiedRate: avgRate }
})

function getLineOptions() {
  listLine({ pageSize: 100 }).then(res => { lineOptions.value = res.rows || [] })
}

function getMaterialOptions() {
  listMaterial({ pageSize: 100 }).then(res => { materialOptions.value = res.rows || [] })
}

function getList() {
  loading.value = true
  listMonthlyReport(queryParams.value).then(res => {
    reportList.value = res.rows || []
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
  queryParams.value = { pageNum: 1, pageSize: 10, yearMonth: '', lineId: null, materialId: null }
  getList()
}

function handleExport() {
  const fileName = queryParams.value.yearMonth
    ? `月产量报表_${queryParams.value.yearMonth}.xlsx`
    : '月产量报表.xlsx'
  exportMonthlyReport(queryParams.value).then(res => { download(res, fileName) })
}

const pieColors = ['#3B82F6', '#22C55E', '#F59E0B', '#EF4444', '#8B5CF6', '#EC4899', '#06B6D4', '#F97316']

function updateCharts() {
  if (!trendChart || !pieChart || reportList.value.length === 0) return

  const months = [...new Set(reportList.value.map(item => item.yearMonth))]
  const trendData = months.map(m => {
    const items = reportList.value.filter(item => item.yearMonth === m)
    return items.reduce((sum, item) => sum + item.totalQty, 0)
  })

  trendChart.setOption({
    tooltip: {
      trigger: 'axis',
      backgroundColor: '#fff',
      borderColor: '#E2E8F0',
      borderWidth: 1,
      textStyle: { color: '#334155', fontSize: 13 },
      axisPointer: { type: 'shadow' }
    },
    grid: { top: 30, right: 20, bottom: 30, left: 50 },
    xAxis: {
      type: 'category',
      data: months,
      axisLine: { lineStyle: { color: '#E2E8F0' } },
      axisLabel: { color: '#64748B', fontSize: 12 },
      axisTick: { show: false }
    },
    yAxis: {
      type: 'value',
      name: '产量',
      nameTextStyle: { color: '#94A3B8', fontSize: 12 },
      axisLine: { show: false },
      axisTick: { show: false },
      axisLabel: { color: '#64748B', fontSize: 12 },
      splitLine: { lineStyle: { color: '#F1F5F9', type: 'dashed' } }
    },
    series: [{
      data: trendData,
      type: 'line',
      smooth: true,
      symbol: 'circle',
      symbolSize: 8,
      itemStyle: { color: '#3B82F6', borderWidth: 2, borderColor: '#fff' },
      lineStyle: { width: 3, color: '#3B82F6' },
      areaStyle: {
        color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
          { offset: 0, color: 'rgba(59, 130, 246, 0.25)' },
          { offset: 1, color: 'rgba(59, 130, 246, 0.02)' }
        ])
      }
    }]
  })

  const pieData = reportList.value.map(item => ({
    name: item.materialName,
    value: item.totalQty
  }))

  pieChart.setOption({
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
    color: pieColors,
    series: [{
      type: 'pie',
      radius: ['40%', '70%'],
      center: ['50%', '45%'],
      data: pieData,
      label: { show: false },
      emphasis: {
        label: { show: true, fontSize: 14, fontWeight: 600 },
        itemStyle: { shadowBlur: 10, shadowOffsetX: 0, shadowColor: 'rgba(0, 0, 0, 0.15)' }
      },
      itemStyle: { borderColor: '#fff', borderWidth: 2 }
    }]
  })
}

function handleResize() {
  trendChart && trendChart.resize()
  pieChart && pieChart.resize()
}

function initCharts() {
  nextTick(() => {
    if (trendChartRef.value) trendChart = echarts.init(trendChartRef.value)
    if (pieChartRef.value) pieChart = echarts.init(pieChartRef.value)
    window.addEventListener('resize', handleResize)
  })
}

onMounted(() => {
  getLineOptions()
  getMaterialOptions()
  initCharts()
  // 默认查询当前月份
  const now = new Date()
  queryParams.value.yearMonth = now.toISOString().slice(0, 7)
  getList()
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', handleResize)
  trendChart && trendChart.dispose()
  pieChart && pieChart.dispose()
  trendChart = null
  pieChart = null
})
</script>

<style scoped lang="scss">
.monthly-report {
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
