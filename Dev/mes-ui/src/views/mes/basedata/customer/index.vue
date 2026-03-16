<template>
   <div class="app-container cust-page">
      <!-- Toolbar -->
      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['mes:basedata:customer:add']">新增客户</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['mes:basedata:customer:export']">导出</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <!-- Stats Row -->
      <div class="stats-row">
         <div class="stat-mini">
            <div class="sm-icon" style="background:#DBEAFE;color:#2563EB"><el-icon :size="18"><OfficeBuilding /></el-icon></div>
            <div class="sm-info">
               <div class="sm-label">客户总数</div>
               <div class="sm-value">{{ total }}</div>
               <div class="sm-sub">{{ countryCount }} 个国家/地区</div>
            </div>
         </div>
         <div class="stat-mini">
            <div class="sm-icon" style="background:#DCFCE7;color:#16A34A"><el-icon :size="18"><CircleCheck /></el-icon></div>
            <div class="sm-info">
               <div class="sm-label">启用客户</div>
               <div class="sm-value">{{ customerList.filter(c => c.status === 1).length }}</div>
               <div class="sm-sub">ENABLED</div>
            </div>
         </div>
         <div class="stat-mini">
            <div class="sm-icon" style="background:#FEF3C7;color:#D97706"><el-icon :size="18"><Location /></el-icon></div>
            <div class="sm-info">
               <div class="sm-label">国家/地区</div>
               <div class="sm-value">{{ countryCount }}</div>
               <div class="sm-sub">COUNTRIES</div>
            </div>
         </div>
         <div class="stat-mini">
            <div class="sm-icon" style="background:#F3E8FF;color:#9333EA"><el-icon :size="18"><Calendar /></el-icon></div>
            <div class="sm-info">
               <div class="sm-label">停用客户</div>
               <div class="sm-value">{{ customerList.filter(c => c.status === 0).length }}</div>
               <div class="sm-sub">DISABLED</div>
            </div>
         </div>
      </div>

      <!-- Filter Bar -->
      <div class="filter-bar">
         <span class="filter-label">筛选：</span>
         <el-input v-model="queryParams.customerCode" placeholder="搜索客户编码/名称" clearable style="width: 220px" @keyup.enter="handleQuery" />
         <el-select v-model="queryParams.country" placeholder="全部国家" clearable style="width: 140px" @change="handleQuery">
            <el-option v-for="c in countryOptions" :key="c" :label="c" :value="c" />
         </el-select>
         <el-select v-model="queryParams.status" placeholder="全部状态" clearable style="width: 120px" @change="handleQuery">
            <el-option :key="1" label="启用" :value="1" />
            <el-option :key="0" label="停用" :value="0" />
         </el-select>
         <el-button icon="Refresh" @click="resetQuery" style="margin-left:auto">重置</el-button>
      </div>

      <!-- Customer Table with Expand -->
      <div class="table-card">
         <div class="table-header">
            <span class="table-title">客户列表 <span class="table-count">共 {{ total }} 条记录</span></span>
         </div>
         <el-table v-loading="loading" :data="customerList" @selection-change="handleSelectionChange" row-key="id">
            <el-table-column type="expand">
               <template #default="scope">
                  <div class="expand-content">
                     <div class="expand-field">
                        <span class="ef-label">联系电话</span>
                        <span class="ef-value">{{ scope.row.contactPhone || '—' }}</span>
                     </div>
                     <div class="expand-field">
                        <span class="ef-label">电子邮箱</span>
                        <span class="ef-value">{{ scope.row.email || '—' }}</span>
                     </div>
                     <div class="expand-field">
                        <span class="ef-label">地址</span>
                        <span class="ef-value">{{ scope.row.address || '—' }}</span>
                     </div>
                     <div class="expand-field">
                        <span class="ef-label">国家</span>
                        <span class="ef-value">{{ scope.row.country || '—' }}</span>
                     </div>
                     <div class="expand-field">
                        <span class="ef-label">创建时间</span>
                        <span class="ef-value">{{ scope.row.createTime || '—' }}</span>
                     </div>
                     <div class="expand-field">
                        <span class="ef-label">备注</span>
                        <span class="ef-value">{{ scope.row.remark || '—' }}</span>
                     </div>
                  </div>
               </template>
            </el-table-column>
            <el-table-column type="selection" width="55" align="center" />
            <el-table-column label="客户编码" align="center" prop="customerCode" min-width="120">
               <template #default="scope"><span class="mono-text">{{ scope.row.customerCode }}</span></template>
            </el-table-column>
            <el-table-column label="客户名称" align="center" prop="customerName" min-width="180" show-overflow-tooltip />
            <el-table-column label="简称" align="center" prop="shortName" min-width="120" show-overflow-tooltip>
               <template #default="scope">{{ scope.row.shortName || '—' }}</template>
            </el-table-column>
            <el-table-column label="联系人" align="center" prop="contactPerson" width="120">
               <template #default="scope">{{ scope.row.contactPerson || '—' }}</template>
            </el-table-column>
            <el-table-column label="国家" align="center" prop="country" width="100">
               <template #default="scope">
                  <span v-if="scope.row.country" class="country-badge">{{ scope.row.country }}</span>
                  <span v-else>—</span>
               </template>
            </el-table-column>
            <el-table-column label="状态" align="center" prop="status" width="80">
               <template #default="scope">
                  <el-tag :type="scope.row.status === 1 ? 'success' : 'info'" size="small">{{ scope.row.status === 1 ? '启用' : '停用' }}</el-tag>
               </template>
            </el-table-column>
            <el-table-column label="操作" width="150" align="center" class-name="small-padding fixed-width">
               <template #default="scope">
                  <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['mes:basedata:customer:edit']">修改</el-button>
                  <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['mes:basedata:customer:remove']">删除</el-button>
               </template>
            </el-table-column>
         </el-table>
      </div>

      <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

      <!-- Charts Row -->
      <el-row :gutter="16" class="charts-row">
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-title">国家/地区分布</div>
               <div ref="countryChartRef" class="chart-area"></div>
            </div>
         </el-col>
         <el-col :span="12">
            <div class="chart-card">
               <div class="chart-title">客户状态分布</div>
               <div ref="statusChartRef" class="chart-area"></div>
            </div>
         </el-col>
      </el-row>

      <!-- 添加或修改客户对话框 -->
      <el-dialog :title="title" v-model="open" width="700px" append-to-body>
         <el-form ref="customerRef" :model="form" :rules="rules" label-width="100px">
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="客户编码" prop="customerCode">
                     <el-input v-model="form.customerCode" placeholder="请输入客户编码" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="客户名称" prop="customerName">
                     <el-input v-model="form.customerName" placeholder="请输入客户名称" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="客户简称" prop="shortName">
                     <el-input v-model="form.shortName" placeholder="请输入客户简称" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="联系人" prop="contactPerson">
                     <el-input v-model="form.contactPerson" placeholder="请输入联系人" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="联系电话" prop="contactPhone">
                     <el-input v-model="form.contactPhone" placeholder="请输入联系电话" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="电子邮箱" prop="email">
                     <el-input v-model="form.email" placeholder="请输入电子邮箱" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="地址" prop="address">
                     <el-input v-model="form.address" placeholder="请输入地址" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="国家" prop="country">
                     <el-input v-model="form.country" placeholder="请输入国家" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="排序" prop="sortOrder">
                     <el-input-number v-model="form.sortOrder" controls-position="right" :min="0" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="状态" prop="status">
                     <el-radio-group v-model="form.status">
                        <el-radio :value="1">启用</el-radio>
                        <el-radio :value="0">停用</el-radio>
                     </el-radio-group>
                  </el-form-item>
               </el-col>
            </el-row>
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

<script setup name="Customer">
import { listCustomer, addCustomer, delCustomer, getCustomer, updateCustomer } from "@/api/mes/basedata/customer"
import { OfficeBuilding, CircleCheck, Location, Calendar } from '@element-plus/icons-vue'
import * as echarts from 'echarts'

const { proxy } = getCurrentInstance()

const customerList = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref("")
const countryChartRef = ref(null)
const statusChartRef = ref(null)
let countryChart = null
let statusChart = null

const countryCount = computed(() => {
  const countries = new Set()
  customerList.value.forEach(c => { if (c.country) countries.add(c.country) })
  return countries.size
})

const countryOptions = computed(() => {
  const countries = new Set()
  customerList.value.forEach(c => { if (c.country) countries.add(c.country) })
  return Array.from(countries).sort()
})

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1, pageSize: 10,
    customerCode: undefined, customerName: undefined, country: undefined, status: undefined
  },
  rules: {
    customerCode: [{ required: true, message: "客户编码不能为空", trigger: "blur" }],
    customerName: [{ required: true, message: "客户名称不能为空", trigger: "blur" }],
  }
})

const { queryParams, form, rules } = toRefs(data)

function initCharts() {
  if (customerList.value.length === 0) return
  // Country distribution pie chart
  if (countryChartRef.value) {
    if (!countryChart) countryChart = echarts.init(countryChartRef.value)
    const countryMap = {}
    customerList.value.forEach(c => {
      const country = c.country || '未知'
      countryMap[country] = (countryMap[country] || 0) + 1
    })
    const colors = ['#3B82F6', '#F59E0B', '#10B981', '#A855F7', '#EF4444', '#6366F1', '#EC4899', '#14B8A6']
    countryChart.setOption({
      tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
      legend: { orient: 'vertical', right: 20, top: 'center', textStyle: { fontSize: 12 } },
      series: [{
        type: 'pie', radius: ['45%', '70%'], center: ['35%', '50%'],
        label: { show: false },
        emphasis: { label: { show: true, fontSize: 14, fontWeight: 'bold' } },
        data: Object.entries(countryMap).map(([name, value], i) => ({
          name, value, itemStyle: { color: colors[i % colors.length] }
        }))
      }]
    })
  }
  // Status distribution bar chart
  if (statusChartRef.value) {
    if (!statusChart) statusChart = echarts.init(statusChartRef.value)
    const enabledCount = customerList.value.filter(c => c.status === 1).length
    const disabledCount = customerList.value.filter(c => c.status === 0).length
    statusChart.setOption({
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      grid: { left: 20, right: 30, top: 10, bottom: 30, containLabel: true },
      xAxis: { type: 'category', data: ['启用', '停用'], axisLabel: { fontSize: 11 }, axisTick: { show: false } },
      yAxis: { type: 'value', minInterval: 1, splitLine: { lineStyle: { color: '#F1F5F9' } } },
      series: [{
        type: 'bar', data: [
          { value: enabledCount, itemStyle: { color: '#10B981', borderRadius: [6, 6, 0, 0] } },
          { value: disabledCount, itemStyle: { color: '#94A3B8', borderRadius: [6, 6, 0, 0] } }
        ], barWidth: 48
      }]
    })
  }
}

function getList() {
  loading.value = true
  listCustomer(queryParams.value).then(response => {
    customerList.value = response.rows
    total.value = response.total
    loading.value = false
    nextTick(() => initCharts())
  })
}

function cancel() { open.value = false; reset() }

function reset() {
  form.value = {
    id: undefined, customerCode: undefined, customerName: undefined, shortName: undefined,
    contactPerson: undefined, contactPhone: undefined, email: undefined,
    address: undefined, country: undefined, sortOrder: 0, status: 1, remark: undefined
  }
  proxy.resetForm("customerRef")
}

function handleQuery() { queryParams.value.pageNum = 1; getList() }
function resetQuery() {
  proxy.resetForm("queryRef")
  queryParams.value.country = undefined
  handleQuery()
}

function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

function handleAdd() { reset(); open.value = true; title.value = "添加客户" }

function handleUpdate(row) {
  reset()
  const id = row.id || ids.value
  getCustomer(id).then(response => { form.value = response.data; open.value = true; title.value = "修改客户" })
}

function submitForm() {
  proxy.$refs["customerRef"].validate(valid => {
    if (valid) {
      if (form.value.id != undefined) {
        updateCustomer(form.value).then(() => { proxy.$modal.msgSuccess("修改成功"); open.value = false; getList() })
      } else {
        addCustomer(form.value).then(() => { proxy.$modal.msgSuccess("新增成功"); open.value = false; getList() })
      }
    }
  })
}

function handleDelete(row) {
  const customerIds = row.id || ids.value
  proxy.$modal.confirm('是否确认删除所选客户数据？').then(() => delCustomer(customerIds)).then(() => { getList(); proxy.$modal.msgSuccess("删除成功") }).catch(() => {})
}

function handleExport() {
  proxy.download("mes/basedata/customer/export", { ...queryParams.value }, `customer_${new Date().getTime()}.xlsx`)
}

onMounted(() => {
  window.addEventListener('resize', () => {
    countryChart && countryChart.resize()
    statusChart && statusChart.resize()
  })
})
onBeforeUnmount(() => {
  countryChart && countryChart.dispose()
  statusChart && statusChart.dispose()
})

getList()
</script>

<style scoped lang="scss">
.stats-row {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 12px;
  margin-bottom: 16px;
}
.stat-mini {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 10px;
  padding: 14px 16px;
  display: flex;
  align-items: center;
  gap: 12px;
}
.sm-icon {
  width: 38px; height: 38px;
  border-radius: 8px;
  display: flex; align-items: center; justify-content: center;
}
.sm-label { font-size: 11px; color: #94A3B8; margin-bottom: 2px; }
.sm-value { font-size: 20px; font-weight: 700; color: #1E293B; }
.sm-sub { font-size: 11px; color: #64748B; margin-top: 1px; }

.filter-bar {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  align-items: center;
  padding: 14px 18px;
  background: #F8FAFC;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  margin-bottom: 16px;
  .filter-label { font-size: 12px; color: #64748B; font-weight: 500; }
}

.table-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  overflow: hidden;
  margin-bottom: 4px;
}
.table-header {
  padding: 14px 20px;
  border-bottom: 1px solid #E2E8F0;
}
.table-title {
  font-size: 14px;
  font-weight: 600;
  color: #1E293B;
  .table-count { font-size: 12px; color: #94A3B8; font-weight: 400; }
}

.mono-text { font-family: 'Courier New', monospace; color: #475569; }

.country-badge {
  display: inline-flex;
  align-items: center;
  padding: 2px 10px;
  border-radius: 99px;
  font-size: 11px;
  font-weight: 500;
  background: #EFF6FF;
  color: #1D4ED8;
}

.expand-content {
  padding: 12px 20px;
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 12px;
  background: #FAFBFC;
}
.expand-field {
  display: flex;
  flex-direction: column;
  gap: 2px;
  .ef-label {
    font-size: 10px;
    color: #94A3B8;
    text-transform: uppercase;
    letter-spacing: 0.5px;
  }
  .ef-value {
    font-size: 13px;
    color: #334155;
    font-family: 'Courier New', monospace;
  }
}

.charts-row { margin-top: 20px; }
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
  margin-bottom: 8px;
}
.chart-area {
  width: 100%;
  height: 240px;
}

@media (max-width: 1024px) {
  .stats-row { grid-template-columns: repeat(2, 1fr); }
  .filter-bar { flex-direction: column; align-items: stretch; }
}
@media (max-width: 768px) {
  .stats-row { grid-template-columns: 1fr; }
}
</style>