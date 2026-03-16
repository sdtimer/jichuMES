<template>
   <div class="app-container quality-check-page">
      <el-row :gutter="16" class="mb16">
         <el-col :span="6" v-for="item in kpiCards" :key="item.label">
            <div class="kpi-card" :class="{ active: queryParams.result === item.key }" @click="filterByResult(item.key)">
               <div class="kpi-icon" :style="{ background: item.bg, color: item.color }">
                  <el-icon :size="20"><component :is="item.icon" /></el-icon>
               </div>
               <div class="kpi-info">
                  <div class="kpi-label">{{ item.label }}</div>
                  <div class="kpi-value">{{ item.count }}</div>
               </div>
            </div>
         </el-col>
      </el-row>
      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['mes:quality:check:add']">新增质检</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['mes:quality:check:export']">导出</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>
      <div class="filter-bar" v-show="showSearch">
         <span class="filter-label">筛选：</span>
         <el-input v-model="queryParams.checkCode" placeholder="质检编码" clearable style="width: 160px" @keyup.enter="handleQuery" />
         <el-input v-model="queryParams.woCode" placeholder="工单编码" clearable style="width: 160px" @keyup.enter="handleQuery" />
         <el-select v-model="queryParams.checkType" placeholder="检验类型" clearable style="width: 130px" @change="handleQuery">
            <el-option v-for="item in checkTypeOptions" :key="item.value" :label="item.label" :value="item.value" />
         </el-select>
         <el-select v-model="queryParams.result" placeholder="检验结果" clearable style="width: 120px" @change="handleQuery">
            <el-option label="合格" value="PASS" />
            <el-option label="不合格" value="FAIL" />
         </el-select>
         <el-button icon="Refresh" @click="resetQuery" style="margin-left:auto">重置</el-button>
      </div>
      <el-table v-loading="loading" :data="checkList" @row-click="handleRowClick">
         <el-table-column type="selection" width="50" align="center" />
         <el-table-column label="质检编码" align="center" prop="checkCode" min-width="140">
            <template #default="scope"><span class="code-text">{{ scope.row.checkCode }}</span></template>
         </el-table-column>
         <el-table-column label="工单编码" align="center" prop="woCode" min-width="140">
            <template #default="scope"><span class="code-text">{{ scope.row.woCode }}</span></template>
         </el-table-column>
         <el-table-column label="物料" align="center" prop="materialName" min-width="120" show-overflow-tooltip />
         <el-table-column label="检验类型" align="center" prop="checkType" width="100">
            <template #default="scope">
               <el-tag :type="getCheckTypeTag(scope.row.checkType)" size="small">{{ getCheckTypeLabel(scope.row.checkType) }}</el-tag>
            </template>
         </el-table-column>
         <el-table-column label="检验结果" align="center" prop="result" width="90">
            <template #default="scope">
               <el-tag :type="scope.row.result === 'PASS' ? 'success' : 'danger'" size="small" effect="dark">{{ scope.row.result === 'PASS' ? '合格' : '不合格' }}</el-tag>
            </template>
         </el-table-column>
         <el-table-column label="检验员" align="center" prop="inspectorName" width="100" />
         <el-table-column label="检验时间" align="center" prop="checkTime" width="160">
            <template #default="scope"><span>{{ parseTime(scope.row.checkTime) }}</span></template>
         </el-table-column>
         <el-table-column label="操作" width="150" align="center">
            <template #default="scope">
               <el-button link type="danger" icon="Delete" @click.stop="handleDelete(scope.row)" v-hasPermi="['mes:quality:check:remove']">删除</el-button>
               <el-button link type="primary" icon="View" @click.stop="handleDetail(scope.row)">详情</el-button>
            </template>
         </el-table-column>
      </el-table>
      <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

      <el-drawer v-model="drawerVisible" title="质检详情" size="520px">
         <template v-if="detailData">
            <div class="detail-section">
               <div class="detail-title">基本信息</div>
               <el-descriptions :column="2" border size="small">
                  <el-descriptions-item label="质检编码">{{ detailData.checkCode }}</el-descriptions-item>
                  <el-descriptions-item label="工单编码">{{ detailData.woCode }}</el-descriptions-item>
                  <el-descriptions-item label="物料">{{ detailData.materialName }}</el-descriptions-item>
                  <el-descriptions-item label="产线">{{ detailData.lineName }}</el-descriptions-item>
                  <el-descriptions-item label="检验类型">
                     <el-tag :type="getCheckTypeTag(detailData.checkType)" size="small">{{ getCheckTypeLabel(detailData.checkType) }}</el-tag>
                  </el-descriptions-item>
                  <el-descriptions-item label="检验结果">
                     <el-tag :type="detailData.result === 'PASS' ? 'success' : 'danger'" size="small" effect="dark">{{ detailData.result === 'PASS' ? '合格' : '不合格' }}</el-tag>
                  </el-descriptions-item>
                  <el-descriptions-item label="检验员">{{ detailData.inspectorName }}</el-descriptions-item>
                  <el-descriptions-item label="检验时间">{{ parseTime(detailData.checkTime) }}</el-descriptions-item>
               </el-descriptions>
            </div>
            <div class="detail-section" v-if="detailData.details && detailData.details.length > 0">
               <div class="detail-title">检验明细</div>
               <el-table :data="detailData.details" size="small" border>
                  <el-table-column label="检验项" prop="itemName" min-width="120" />
                  <el-table-column label="结果" width="80" align="center">
                     <template #default="s">
                        <el-tag :type="s.row.itemResult === 'PASS' ? 'success' : 'danger'" size="small">{{ s.row.itemResult === 'PASS' ? '合格' : '不合格' }}</el-tag>
                     </template>
                  </el-table-column>
                  <el-table-column label="描述" prop="description" min-width="150" show-overflow-tooltip />
               </el-table>
            </div>
            <div class="detail-section" v-if="detailData.description">
               <div class="detail-title">备注</div>
               <div class="remark-text">{{ detailData.description }}</div>
            </div>
         </template>
      </el-drawer>

      <el-dialog title="新增质检记录" v-model="open" width="760px" append-to-body>
         <el-form ref="checkRef" :model="form" :rules="rules" label-width="100px">
            <div class="form-section">
               <div class="section-title">工单信息</div>
               <el-form-item label="选择工单" prop="woId">
                  <el-select v-model="form.woId" placeholder="请选择工单" filterable clearable style="width: 100%">
                     <el-option v-for="item in woOptions" :key="item.id" :label="item.woCode + ' - ' + item.materialName" :value="item.id" />
                  </el-select>
               </el-form-item>
            </div>
            <el-divider />
            <div class="form-section">
               <div class="section-title">检验信息</div>
               <el-row :gutter="20">
                  <el-col :span="12">
                     <el-form-item label="检验类型" prop="checkType">
                        <el-select v-model="form.checkType" placeholder="选择类型" style="width: 100%">
                           <el-option v-for="item in checkTypeOptions" :key="item.value" :label="item.label" :value="item.value" />
                        </el-select>
                     </el-form-item>
                  </el-col>
                  <el-col :span="12">
                     <el-form-item label="检验结果" prop="result">
                        <el-radio-group v-model="form.result">
                           <el-radio label="PASS">合格</el-radio>
                           <el-radio label="FAIL">不合格</el-radio>
                        </el-radio-group>
                     </el-form-item>
                  </el-col>
               </el-row>
               <el-row :gutter="20">
                  <el-col :span="8">
                     <el-form-item label="抽样数量">
                        <el-input-number v-model="form.sampleQty" :min="0" controls-position="right" style="width: 100%" />
                     </el-form-item>
                  </el-col>
                  <el-col :span="8">
                     <el-form-item label="合格数量">
                        <el-input-number v-model="form.passQty" :min="0" controls-position="right" style="width: 100%" />
                     </el-form-item>
                  </el-col>
                  <el-col :span="8">
                     <el-form-item label="不合格数量">
                        <el-input-number v-model="form.failQty" :min="0" controls-position="right" style="width: 100%" />
                     </el-form-item>
                  </el-col>
               </el-row>
               <el-form-item label="检验员" prop="inspectorName">
                  <el-input v-model="form.inspectorName" placeholder="请输入检验员姓名" />
               </el-form-item>
            </div>
            <el-divider />
            <div class="form-section">
               <div class="section-title">检验项明细</div>
               <el-table :data="form.details" size="small" border>
                  <el-table-column label="检验项" min-width="150">
                     <template #default="s"><el-input v-model="s.row.itemName" placeholder="检验项名称" /></template>
                  </el-table-column>
                  <el-table-column label="结果" width="120" align="center">
                     <template #default="s">
                        <el-select v-model="s.row.itemResult" style="width: 100%">
                           <el-option label="合格" value="PASS" /><el-option label="不合格" value="FAIL" />
                        </el-select>
                     </template>
                  </el-table-column>
                  <el-table-column label="描述" min-width="200">
                     <template #default="s"><el-input v-model="s.row.description" placeholder="描述" /></template>
                  </el-table-column>
                  <el-table-column label="" width="60" align="center">
                     <template #default="s"><el-button link type="danger" icon="Delete" @click="form.details.splice(s.$index, 1)" /></template>
                  </el-table-column>
               </el-table>
               <div style="margin-top: 8px; text-align: center">
                  <el-button link type="primary" icon="Plus" @click="form.details.push({ itemName: '', itemResult: 'PASS', description: '' })">添加检验项</el-button>
               </div>
            </div>
            <el-divider />
            <el-form-item label="备注">
               <el-input v-model="form.description" type="textarea" :rows="3" placeholder="请输入备注" />
            </el-form-item>
         </el-form>
         <template #footer>
            <el-button type="primary" @click="submitForm">确 定</el-button>
            <el-button @click="open = false">取 消</el-button>
         </template>
      </el-dialog>
   </div>
</template>

<script setup name="QualityCheck">
import { listCheck, getCheck, addCheck, delCheck } from "@/api/mes/quality/check"
import { listWorkOrder } from "@/api/mes/production/workorder"

const { proxy } = getCurrentInstance()
const checkList = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const total = ref(0)
const woOptions = ref([])
const drawerVisible = ref(false)
const detailData = ref(null)

const checkTypeOptions = [
   { value: 'FIRST', label: '首检' },
   { value: 'PATROL', label: '巡检' },
   { value: 'FINAL', label: '终检' }
]

const kpiCards = computed(() => {
   let pass = 0, fail = 0
   checkList.value.forEach(c => { if (c.result === 'PASS') pass++; else if (c.result === 'FAIL') fail++ })
   const rate = total.value > 0 ? Math.round(pass / total.value * 100) : 0
   return [
      { key: undefined, label: '质检总数', count: total.value, icon: 'Document', bg: '#F1F5F9', color: '#64748B' },
      { key: 'PASS', label: '合格数', count: pass, icon: 'CircleCheck', bg: '#F0FDF4', color: '#22C55E' },
      { key: 'FAIL', label: '不合格数', count: fail, icon: 'CircleClose', bg: '#FEF2F2', color: '#EF4444' },
      { key: undefined, label: '合格率', count: rate + '%', icon: 'DataLine', bg: '#EFF6FF', color: '#3B82F6' },
   ]
})

const data = reactive({
   form: { details: [], result: 'PASS', sampleQty: 1, passQty: 1, failQty: 0 },
   queryParams: { pageNum: 1, pageSize: 10, checkCode: undefined, woCode: undefined, checkType: undefined, result: undefined },
   rules: {
      woId: [{ required: true, message: "请选择工单", trigger: "change" }],
      checkType: [{ required: true, message: "请选择检验类型", trigger: "change" }],
      result: [{ required: true, message: "请选择检验结果", trigger: "change" }],
      inspectorName: [{ required: true, message: "请输入检验员", trigger: "blur" }],
   }
})
const { queryParams, form, rules } = toRefs(data)

function getCheckTypeTag(t) { return { 'FIRST': 'warning', 'PATROL': 'primary', 'FINAL': 'success' }[t] || 'info' }
function getCheckTypeLabel(t) { const i = checkTypeOptions.find(x => x.value === t); return i ? i.label : t }

function getList() {
   loading.value = true
   listCheck(queryParams.value).then(res => {
      checkList.value = res.rows
      total.value = res.total
   }).catch(() => {}).finally(() => { loading.value = false })
}

function filterByResult(key) { queryParams.value.result = key; handleQuery() }
function handleQuery() { queryParams.value.pageNum = 1; getList() }
function resetQuery() { data.queryParams = { pageNum: 1, pageSize: 10 }; getList() }

function handleAdd() {
   data.form = { details: [], result: 'PASS', sampleQty: 1, passQty: 1, failQty: 0 }
   open.value = true
   listWorkOrder({ pageNum: 1, pageSize: 1000, status: 'IN_PROGRESS' }).then(res => { woOptions.value = res.rows }).catch(() => {})
}

function handleDelete(row) {
   proxy.$modal.confirm('确认删除质检记录 "' + row.checkCode + '" 吗？').then(() => delCheck(row.id)).then(() => { getList(); proxy.$modal.msgSuccess("删除成功") }).catch(() => {})
}

function handleRowClick(row) { detailData.value = row; drawerVisible.value = true }

function handleDetail(row) {
   getCheck(row.id).then(res => { detailData.value = res.data; drawerVisible.value = true }).catch(() => {})
}

function submitForm() {
   proxy.$refs["checkRef"].validate(valid => {
      if (!valid) return
      form.value.details = form.value.details.filter(d => d.itemName)
      addCheck(form.value).then(() => { proxy.$modal.msgSuccess("新增成功"); open.value = false; getList() }).catch(() => {})
   })
}

function handleExport() {
   proxy.download("/mes/quality/check/export", queryParams.value, "质检记录_" + new Date().getTime() + ".xlsx")
}

getList()
</script>

<style scoped lang="scss">
/* Design System: Liansu MES - Quality Check Page */
/* Primary: #2563EB | CTA: #F97316 | Background: #EFF6FF | Text: #1E40AF */

.quality-check-page {
   background: #EFF6FF;
   min-height: 100vh;
   padding: 16px;

   /* KPI Cards - Design System Compliant */
   .kpi-card {
      display: flex;
      align-items: center;
      gap: 12px;
      padding: 20px;
      border-radius: 12px;
      background: white;
      border: 2px solid #E2E8F0;
      cursor: pointer;
      transition: all 200ms ease;
      box-shadow: 0 1px 2px rgba(0,0,0,0.05);
   }
   
   .kpi-card:hover {
      border-color: #2563EB;
      box-shadow: 0 4px 6px rgba(37,99,235,0.1);
      transform: translateY(-2px);
   }
   
   .kpi-card.active {
      border-color: #2563EB;
      background: #EFF6FF;
      box-shadow: 0 4px 6px rgba(37,99,235,0.15);
   }
   
   .kpi-icon {
      width: 48px;
      height: 48px;
      border-radius: 12px;
      display: flex;
      align-items: center;
      justify-content: center;
      transition: transform 200ms ease;
   }
   
   .kpi-card:hover .kpi-icon {
      transform: scale(1.05);
   }
   
   .kpi-label {
      font-size: 13px;
      color: #64748B;
      margin-bottom: 4px;
      font-weight: 500;
   }
   
   .kpi-value {
      font-size: 24px;
      font-weight: 700;
      color: #1E40AF;
      letter-spacing: -0.02em;
   }

   /* Filter Bar - Enhanced */
   .filter-bar {
      display: flex;
      align-items: center;
      gap: 12px;
      padding: 16px 20px;
      background: white;
      border-radius: 12px;
      margin-bottom: 16px;
      box-shadow: 0 1px 2px rgba(0,0,0,0.05);
      border: 1px solid #E2E8F0;
   }
   
   .filter-label {
      font-size: 14px;
      color: #1E40AF;
      font-weight: 600;
   }

   /* Code Text - Primary Blue */
   .code-text {
      font-family: 'JetBrains Mono', 'Fira Code', monospace;
      font-weight: 600;
      color: #2563EB;
      font-size: 13px;
   }

   /* Detail Sections */
   .detail-section {
      margin-bottom: 24px;
   }
   
   .detail-title {
      font-weight: 700;
      font-size: 15px;
      color: #1E40AF;
      margin-bottom: 16px;
      padding-bottom: 10px;
      border-bottom: 2px solid #2563EB;
   }
   
   .remark-text {
      padding: 16px;
      background: #EFF6FF;
      border-radius: 8px;
      font-size: 14px;
      color: #1E40AF;
      line-height: 1.6;
      border-left: 4px solid #2563EB;
   }

   /* Form Sections */
   .form-section {
      margin-bottom: 16px;
   }
   
   .section-title {
      font-weight: 700;
      font-size: 15px;
      color: #1E40AF;
      margin-bottom: 16px;
      display: flex;
      align-items: center;
      gap: 8px;
   }

   /* Table Enhancements */
   :deep(.el-table) {
      border-radius: 12px;
      overflow: hidden;
      box-shadow: 0 1px 2px rgba(0,0,0,0.05);
   }
   
   :deep(.el-table__row) {
      cursor: pointer;
      transition: background-color 150ms ease;
   }
   
   :deep(.el-table__row:hover) {
      background-color: #EFF6FF !important;
   }

   /* Button Overrides - CTA Orange */
   :deep(.el-button--primary) {
      background: #F97316;
      border-color: #F97316;
      transition: all 200ms ease;
   }
   
   :deep(.el-button--primary:hover) {
      background: #EA580C;
      border-color: #EA580C;
      transform: translateY(-1px);
   }
}
</style>
