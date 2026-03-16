<template>
  <div class="report-page">
    <!-- 搜索栏 -->
    <div class="search-card">
      <el-form :model="queryParams" ref="queryRef" :inline="true" class="search-form">
        <div class="search-fields">
          <el-form-item label="日期范围" prop="dateRange">
            <el-date-picker
              v-model="dateRange"
              type="daterange"
              range-separator="至"
              start-placeholder="开始日期"
              end-placeholder="结束日期"
              value-format="YYYY-MM-DD"
              :shortcuts="dateShortcuts"
              style="width: 260px"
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
          </el-form-item>
        </div>
        <div class="search-export">
          <el-button type="primary" link icon="Download" @click="handleExport">导出</el-button>
        </div>
      </el-form>
    </div>

    <!-- 图表 -->
    <ChartCard title="产量趋势与合格率" :empty="reportList.length === 0" :loading="loading">
      <div ref="chartRef" style="height: 340px"></div>
    </ChartCard>

    <!-- 数据表格 -->
    <div class="table-card">
      <el-table
        v-loading="loading"
        :data="reportList"
        stripe
        :header-cell-style="{ background: '#F8FAFC', color: '#475569', fontWeight: 600 }"
        highlight-current-row
      >
        <el-table-column label="日期" prop="reportDate" width="110" align="center" />
        <el-table-column label="产线" prop="lineName" width="130" />
        <el-table-column label="物料" prop="materialName" min-width="160" show-overflow-tooltip />
        <el-table-column label="计划数量" prop="plannedQty" width="100" align="right">
          <template #default="{ row }">
            <span class="num-cell">{{ row.plannedQty ?? '-' }}</span>
          </template>
        </el-table-column>
        <el-table-column label="实际数量" prop="actualQty" width="100" align="right">
          <template #default="{ row }">
            <span class="num-cell">{{ row.actualQty ?? '-' }}</span>
          </template>
        </el-table-column>
        <el-table-column label="长度(m)" prop="actualLength" width="100" align="right">
          <template #default="{ row }">
            <span class="num-cell">{{ row.actualLength ?? '-' }}</span>
          </template>
        </el-table-column>
        <el-table-column label="重量(kg)" prop="actualWeight" width="100" align="right">
          <template #default="{ row }">
            <span class="num-cell">{{ row.actualWeight ?? '-' }}</span>
          </template>
        </el-table-column>
        <el-table-column label="合格数" prop="qualifiedQty" width="90" align="right">
          <template #default="{ row }">
            <span class="num-cell">{{ row.qualifiedQty ?? '-' }}</span>
          </template>
        </el-table-column>
        <el-table-column label="不合格数" prop="defectiveQty" width="100" align="right">
          <template #default="{ row }">
            <span class="num-cell">{{ row.defectiveQty ?? '-' }}</span>
          </template>
        </el-table-column>
        <el-table-column label="合格率" width="100" align="center">
          <template #default="{ row }">
            <el-tag
              :type="row.qualifiedRate >= 95 ? 'success' : row.qualifiedRate >= 90 ? 'warning' : 'danger'"
              round
              size="small"
              class="rate-tag"
            >
              {{ row.qualifiedRate }}%
            </el-tag>
          </template>
        </el-table-column>
      </el-table>
      <div class="table-pagination" v-show="total > 0">
        <pagination
          small
          :total="total"
          v-model:page="queryParams.pageNum"
          v-model:limit="queryParams.pageSize"
          @pagination="getList"
        />
      </div>
    </div>
  </div>
</template>

<script setup name="DailyReport">
import { ref, onMounted, onBeforeUnmount, nextTick, getCurrentInstance } from 'vue'
import { listDailyReport, exportDailyReport } from '@/api/mes/report/daily'
import { listLine } from '@/api/mes/basedata/line'
import { listMaterial } from '@/api/mes/basedata/material'
import { download } from '@/utils/request'
import * as echarts from 'echarts'
import ChartCard from '@/components/mes/ChartCard.vue'

const { proxy } = getCurrentInstance()

const reportList = ref([])
const loading = ref(false)
const total = ref(0)
const lineOptions = ref([])
const materialOptions = ref([])
const dateRange = ref([])
const chartRef = ref(null)
let chartInstance = null

const queryParams = ref({
  pageNum: 1,
  pageSize: 10,
  lineId: null,
  materialId: null
})

const dateShortcuts = [
  {
    text: '最近7天',
    value: () => {
      const end = new Date()
      const start = new Date()
      start.setTime(start.getTime() - 3600 * 1000 * 24 * 7)
      return [start, end]
    }
  },
  {
    text: '最近30天',
    value: () => {
      const end = new Date()
      const start = new Date()
      start.setTime(start.getTime() - 3600 * 1000 * 24 * 30)
      return [start, end]
    }
  },
  {
    text: '本月',
    value: () => {
      const end = new Date()
      const start = new Date()
      start.setDate(1)
      return [start, end]
    }
  }
]

/** 获取产线选项 */
function getLineOptions() {
  listLine({ pageSize: 100 }).then(res => {
    lineOptions.value = res.rows || []
  })
}

/** 获取物料选项 */
function getMaterialOptions() {
  listMaterial({ pageSize: 100 }).then(res => {
    materialOptions.value = res.rows || []
  })
}

/** 查询列表 */
function getList() {
  loading.value = true
  const params = { ...queryParams.value }
  if (dateRange.value && dateRange.value.length === 2) {
    params.startDate = dateRange.value[0]
    params.endDate = dateRange.value[1]
  }
  listDailyReport(params).then(res => {
    reportList.value = res.rows || []
    total.value = res.total || 0
    loading.value = false
    nextTick(() => updateChart())
  }).catch(() => {
    loading.value = false
  })
}

/** 搜索 */
function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

/** 重置 */
function resetQuery() {
  dateRange.value = []
  queryParams.value = {
    pageNum: 1,
    pageSize: 10,
    lineId: null,
    materialId: null
  }
  getList()
}

/** 导出 */
function handleExport() {
  const params = { ...queryParams.value }
  if (dateRange.value && dateRange.value.length === 2) {
    params.startDate = dateRange.value[0]
    params.endDate = dateRange.value[1]
  }
  const fileName = dateRange.value?.length === 2
    ? `日产量报表_${dateRange.value[0]}_${dateRange.value[1]}.xlsx`
    : '日产量报表.xlsx'
  exportDailyReport(params).then(res => {
    download(res, fileName)
  })
}

/** 更新图表 */
function updateChart() {
  if (!chartInstance || reportList.value.length === 0) {
    chartInstance && chartInstance.clear()
    return
  }

  const dates = reportList.value.map(item => item.reportDate).reverse()
  const qtyData = reportList.value.map(item => item.actualQty).reverse()
  const rateData = reportList.value.map(item => item.qualifiedRate).reverse()

  const option = {
    tooltip: {
      trigger: 'axis',
      axisPointer: { type: 'cross' },
      backgroundColor: 'rgba(255,255,255,0.96)',
      borderColor: '#E2E8F0',
      borderWidth: 1,
      textStyle: { color: '#334155', fontSize: 13 },
      formatter(params) {
        let html = `<div style="font-weight:600;margin-bottom:6px">${params[0].axisValue}</div>`
        params.forEach(p => {
          const dot = `<span style="display:inline-block;width:8px;height:8px;border-radius:50%;background:${p.color};margin-right:6px"></span>`
          const val = p.seriesName === '合格率' ? `${p.value}%` : p.value
          html += `<div style="line-height:22px">${dot}${p.seriesName}: <b>${val}</b></div>`
        })
        return html
      }
    },
    legend: {
      data: ['产量', '合格率'],
      right: 20,
      top: 0,
      itemWidth: 14,
      itemHeight: 8,
      textStyle: { fontSize: 12, color: '#64748B' }
    },
    grid: { top: 40, right: 60, bottom: 30, left: 60, containLabel: true },
    xAxis: {
      type: 'category',
      data: dates,
      axisLine: { lineStyle: { color: '#E2E8F0' } },
      axisTick: { show: false },
      axisLabel: { color: '#64748B', fontSize: 12 }
    },
    yAxis: [
      {
        type: 'value',
        name: '产量',
        position: 'left',
        nameTextStyle: { color: '#64748B', fontSize: 12 },
        axisLine: { show: false },
        axisTick: { show: false },
        splitLine: { lineStyle: { color: '#F1F5F9', type: 'dashed' } },
        axisLabel: { color: '#64748B', fontSize: 12 }
      },
      {
        type: 'value',
        name: '合格率(%)',
        position: 'right',
        min: 80,
        max: 100,
        nameTextStyle: { color: '#64748B', fontSize: 12 },
        axisLine: { show: false },
        axisTick: { show: false },
        splitLine: { show: false },
        axisLabel: { color: '#64748B', fontSize: 12, formatter: '{value}%' }
      }
    ],
    series: [
      {
        name: '产量',
        type: 'bar',
        data: qtyData,
        barMaxWidth: 32,
        itemStyle: {
          borderRadius: [4, 4, 0, 0],
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: '#60A5FA' },
            { offset: 1, color: '#3B82F6' }
          ])
        }
      },
      {
        name: '合格率',
        type: 'line',
        yAxisIndex: 1,
        data: rateData,
        smooth: true,
        symbol: 'circle',
        symbolSize: 6,
        lineStyle: { width: 2, color: '#22C55E' },
        itemStyle: { color: '#22C55E', borderColor: '#fff', borderWidth: 2 },
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(34,197,94,0.15)' },
            { offset: 1, color: 'rgba(34,197,94,0.01)' }
          ])
        }
      }
    ]
  }
  chartInstance.setOption(option, true)
}

/** 初始化图表 */
function initChart() {
  nextTick(() => {
    if (chartRef.value) {
      chartInstance = echarts.init(chartRef.value)
      window.addEventListener('resize', handleResize)
    }
  })
}

/** 窗口resize处理 */
function handleResize() {
  chartInstance && chartInstance.resize()
}

onMounted(() => {
  getLineOptions()
  getMaterialOptions()
  initChart()
  // 默认查询最近7天
  const end = new Date()
  const start = new Date()
  start.setTime(start.getTime() - 3600 * 1000 * 24 * 7)
  dateRange.value = [start.toISOString().split('T')[0], end.toISOString().split('T')[0]]
  getList()
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', handleResize)
  if (chartInstance) {
    chartInstance.dispose()
    chartInstance = null
  }
})
</script>

<style scoped lang="scss">
.report-page {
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
}

.search-form {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  width: 100%;

  .search-fields {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 0;
  }

  .search-export {
    display: flex;
    align-items: center;
    padding-top: 4px;
  }
}

.table-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 0;
  overflow: hidden;
  margin-top: 16px;
}

.table-pagination {
  display: flex;
  justify-content: flex-end;
  padding: 12px 20px;
  border-top: 1px solid #F1F5F9;
}

.num-cell {
  font-weight: 700;
  font-size: 13px;
  color: #1E293B;
}

.rate-tag {
  font-weight: 700;
  font-size: 12px;
  min-width: 52px;
  text-align: center;
}

// 表格样式微调
:deep(.el-table) {
  --el-table-border-color: #F1F5F9;
  --el-table-row-hover-bg-color: #F8FAFC;

  th.el-table__cell {
    font-size: 13px;
    color: #475569;
    padding: 10px 0;
  }

  td.el-table__cell {
    font-size: 13px;
    color: #334155;
    padding: 10px 0;
  }
}

// 标签13px #64748B 参考
:deep(.el-form-item__label) {
  font-size: 13px;
  color: #64748B;
}

// 搜索按钮样式
:deep(.el-button--primary) {
  --el-button-bg-color: #3B82F6;
  --el-button-border-color: #3B82F6;
  --el-button-hover-bg-color: #2563EB;
  --el-button-hover-border-color: #2563EB;
}

// 分页组件去除多余margin
:deep(.pagination-container) {
  margin: 0 !important;
  padding: 0 !important;
}
</style>
