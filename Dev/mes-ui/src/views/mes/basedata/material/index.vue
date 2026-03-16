<template>
   <div class="app-container mat-page">
      <!-- Toolbar -->
      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['mes:basedata:material:add']">新增物料</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['mes:basedata:material:export']">导出</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <!-- Stats Row -->
      <div class="stats-row">
         <div class="stat-mini">
            <div class="sm-icon" style="background:#DBEAFE;color:#2563EB"><el-icon :size="18"><Box /></el-icon></div>
            <div class="sm-info">
               <div class="sm-label">物料总数</div>
               <div class="sm-value">{{ total }}</div>
               <div class="sm-sub">{{ materialTypeCount }} 种类型</div>
            </div>
         </div>
         <div class="stat-mini">
            <div class="sm-icon" style="background:#DBEAFE;color:#2563EB"><el-icon :size="18"><SetUp /></el-icon></div>
            <div class="sm-info">
               <div class="sm-label">原材料</div>
               <div class="sm-value">{{ materialList.filter(m => m.materialType === 'RAW').length }}</div>
               <div class="sm-sub">RAW_MATERIAL</div>
            </div>
         </div>
         <div class="stat-mini">
            <div class="sm-icon" style="background:#DCFCE7;color:#16A34A"><el-icon :size="18"><Goods /></el-icon></div>
            <div class="sm-info">
               <div class="sm-label">成品</div>
               <div class="sm-value">{{ materialList.filter(m => m.materialType === 'PRODUCT').length }}</div>
               <div class="sm-sub">FINISHED</div>
            </div>
         </div>
         <div class="stat-mini">
            <div class="sm-icon" style="background:#FEF3C7;color:#D97706"><el-icon :size="18"><Files /></el-icon></div>
            <div class="sm-info">
               <div class="sm-label">半成品</div>
               <div class="sm-value">{{ materialList.filter(m => m.materialType === 'SEMI').length }}</div>
               <div class="sm-sub">SEMI</div>
            </div>
         </div>
      </div>

      <!-- Filter Bar -->
      <div class="filter-bar">
         <span class="filter-label">筛选：</span>
         <el-input v-model="queryParams.materialCode" placeholder="搜索物料编码/名称" clearable style="width: 200px" @keyup.enter="handleQuery" />
         <el-select v-model="queryParams.materialType" placeholder="全部类型" clearable style="width: 140px" @change="handleQuery">
            <el-option label="原材料" value="RAW" />
            <el-option label="成品" value="PRODUCT" />
            <el-option label="半成品" value="SEMI" />
         </el-select>
         <el-select v-model="queryParams.materialBroad" placeholder="全部大类" clearable style="width: 140px" @change="handleQuery">
            <el-option label="PVC" value="PVC" />
            <el-option label="HDPE" value="HDPE" />
            <el-option label="PPR" value="PPR" />
            <el-option label="PERT" value="PERT" />
         </el-select>
         <el-select v-model="queryParams.status" placeholder="全部状态" clearable style="width: 120px" @change="handleQuery">
            <el-option :key="1" label="正常" :value="1" />
            <el-option :key="0" label="停用" :value="0" />
         </el-select>
         <el-button icon="Refresh" @click="resetQuery" style="margin-left:auto">重置</el-button>
      </div>

      <!-- Material Table with Expand -->
      <div class="table-card">
         <div class="table-header">
            <span class="table-title">物料列表 <span class="table-count">共 {{ total }} 条记录</span></span>
         </div>
         <el-table v-loading="loading" :data="materialList" @selection-change="handleSelectionChange" row-key="id">
            <el-table-column type="expand">
               <template #default="scope">
                  <div class="expand-content">
                     <div class="expand-field">
                        <span class="ef-label">米重上限</span>
                        <span class="ef-value">{{ scope.row.upperLimit ? scope.row.upperLimit + ' kg/m' : '—' }}</span>
                     </div>
                     <div class="expand-field">
                        <span class="ef-label">米重下限</span>
                        <span class="ef-value">{{ scope.row.lowerLimit ? scope.row.lowerLimit + ' kg/m' : '—' }}</span>
                     </div>
                     <div class="expand-field">
                        <span class="ef-label">包装重量</span>
                        <span class="ef-value">{{ scope.row.packingWeight ? scope.row.packingWeight + ' kg' : '—' }}</span>
                     </div>
                     <div class="expand-field">
                        <span class="ef-label">ERP编码</span>
                        <span class="ef-value">{{ scope.row.erpCode || '—' }}</span>
                     </div>
                     <div class="expand-field">
                        <span class="ef-label">物料大类</span>
                        <span class="ef-value">{{ scope.row.materialBroad || '—' }}</span>
                     </div>
                     <div class="expand-field">
                        <span class="ef-label">物料分类</span>
                        <span class="ef-value">{{ scope.row.category || '—' }}</span>
                     </div>
                  </div>
               </template>
            </el-table-column>
            <el-table-column type="selection" width="55" align="center" />
            <el-table-column label="物料编码" align="center" prop="materialCode" min-width="120">
               <template #default="scope"><span class="mono-text">{{ scope.row.materialCode }}</span></template>
            </el-table-column>
            <el-table-column label="物料名称" align="center" prop="materialName" min-width="150" show-overflow-tooltip />
            <el-table-column label="类型" align="center" prop="materialType" width="100">
               <template #default="scope">
                  <span class="mt-badge" :class="getTypeBadgeClass(scope.row.materialType)">{{ getTypeName(scope.row.materialType) }}</span>
               </template>
            </el-table-column>
            <el-table-column label="物料大类" align="center" prop="materialBroad" width="100" />
            <el-table-column label="产品系列" align="center" prop="productSeries" width="100" />
            <el-table-column label="规格型号" align="center" prop="spec" min-width="140" show-overflow-tooltip />
            <el-table-column label="单位" align="center" prop="unit" width="60" />
            <el-table-column label="标准米重" align="center" prop="standardMeterWeight" width="100">
               <template #default="scope">{{ scope.row.standardMeterWeight || '—' }}</template>
            </el-table-column>
            <el-table-column label="状态" align="center" prop="status" width="80">
               <template #default="scope">
                  <el-tag :type="scope.row.status === 1 ? 'success' : 'info'" size="small">{{ scope.row.status === 1 ? '正常' : '停用' }}</el-tag>
               </template>
            </el-table-column>
            <el-table-column label="操作" width="150" align="center" class-name="small-padding fixed-width">
               <template #default="scope">
                  <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['mes:basedata:material:edit']">修改</el-button>
                  <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['mes:basedata:material:remove']">删除</el-button>
               </template>
            </el-table-column>
         </el-table>
      </div>

      <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

      <!-- 添加或修改物料对话框 -->
      <el-dialog :title="title" v-model="open" width="800px" append-to-body>
         <el-form ref="materialRef" :model="form" :rules="rules" label-width="110px">
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="物料编码" prop="materialCode">
                     <el-input v-model="form.materialCode" placeholder="请输入物料编码" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="物料名称" prop="materialName">
                     <el-input v-model="form.materialName" placeholder="请输入物料名称" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="8">
                  <el-form-item label="物料类型" prop="materialType">
                     <el-select v-model="form.materialType" placeholder="请选择类型" style="width: 100%">
                        <el-option label="原材料(RAW)" value="RAW" />
                        <el-option label="成品(PRODUCT)" value="PRODUCT" />
                        <el-option label="半成品(SEMI)" value="SEMI" />
                     </el-select>
                  </el-form-item>
               </el-col>
               <el-col :span="8">
                  <el-form-item label="物料大类" prop="materialBroad">
                     <el-select v-model="form.materialBroad" placeholder="请选择" clearable style="width: 100%">
                        <el-option label="PVC" value="PVC" />
                        <el-option label="HDPE" value="HDPE" />
                        <el-option label="PPR" value="PPR" />
                        <el-option label="PERT" value="PERT" />
                     </el-select>
                  </el-form-item>
               </el-col>
               <el-col :span="8">
                  <el-form-item label="产品系列" prop="productSeries">
                     <el-select v-model="form.productSeries" placeholder="请选择" clearable style="width: 100%">
                        <el-option label="给水管" value="给水管" />
                        <el-option label="排水管" value="排水管" />
                        <el-option label="地暖管" value="地暖管" />
                        <el-option label="原料" value="原料" />
                     </el-select>
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="规格型号" prop="spec">
                     <el-input v-model="form.spec" placeholder="请输入规格型号" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="计量单位" prop="unit">
                     <el-select v-model="form.unit" placeholder="单位" style="width: 100%">
                        <el-option label="米(m)" value="m" />
                        <el-option label="千克(kg)" value="kg" />
                        <el-option label="件(pcs)" value="pcs" />
                     </el-select>
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="8">
                  <el-form-item label="标准米重" prop="standardMeterWeight">
                     <el-input-number v-model="form.standardMeterWeight" :precision="3" :min="0" controls-position="right" style="width: 100%" />
                  </el-form-item>
               </el-col>
               <el-col :span="8">
                  <el-form-item label="米重上限" prop="upperLimit">
                     <el-input-number v-model="form.upperLimit" :precision="3" :min="0" controls-position="right" style="width: 100%" />
                  </el-form-item>
               </el-col>
               <el-col :span="8">
                  <el-form-item label="米重下限" prop="lowerLimit">
                     <el-input-number v-model="form.lowerLimit" :precision="3" :min="0" controls-position="right" style="width: 100%" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="8">
                  <el-form-item label="包装重量" prop="packingWeight">
                     <el-input-number v-model="form.packingWeight" :precision="3" :min="0" controls-position="right" style="width: 100%" />
                  </el-form-item>
               </el-col>
               <el-col :span="8">
                  <el-form-item label="ERP编码" prop="erpCode">
                     <el-input v-model="form.erpCode" placeholder="ERP物料编码" />
                  </el-form-item>
               </el-col>
               <el-col :span="8">
                  <el-form-item label="物料大类编码" prop="materialBroadCode">
                     <el-input v-model="form.materialBroadCode" placeholder="大类编码" />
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
                        <el-radio :value="1">正常</el-radio>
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

<script setup name="Material">
import { listMaterial, addMaterial, delMaterial, getMaterial, updateMaterial } from "@/api/mes/basedata/material"
import { Box, SetUp, Goods, Files } from '@element-plus/icons-vue'

const { proxy } = getCurrentInstance()

const materialList = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref("")

const materialTypeCount = computed(() => {
  const types = new Set()
  materialList.value.forEach(m => { if (m.materialType) types.add(m.materialType) })
  return types.size
})

const typeNameMap = { RAW: '原材料', PRODUCT: '成品', SEMI: '半成品' }
function getTypeName(type) { return typeNameMap[type] || type || '—' }
function getTypeBadgeClass(type) {
  if (type === 'RAW') return 'raw'
  if (type === 'PRODUCT') return 'finished'
  if (type === 'SEMI') return 'semi'
  return ''
}

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1, pageSize: 10,
    materialCode: undefined, materialName: undefined, materialType: undefined,
    materialBroad: undefined, status: undefined
  },
  rules: {
    materialCode: [{ required: true, message: "物料编码不能为空", trigger: "blur" }],
    materialName: [{ required: true, message: "物料名称不能为空", trigger: "blur" }],
  }
})

const { queryParams, form, rules } = toRefs(data)

function getList() {
  loading.value = true
  listMaterial(queryParams.value).then(response => {
    materialList.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

function cancel() { open.value = false; reset() }

function reset() {
  form.value = {
    id: undefined, materialCode: undefined, materialName: undefined, materialType: undefined,
    materialBroadCode: undefined, materialBroad: undefined, category: undefined,
    productSeries: undefined, spec: undefined, unit: 'm',
    upperLimit: undefined, lowerLimit: undefined, standardMeterWeight: undefined,
    packingWeight: undefined, erpCode: undefined, sortOrder: 0, status: 1, remark: undefined
  }
  proxy.resetForm("materialRef")
}

function handleQuery() { queryParams.value.pageNum = 1; getList() }
function resetQuery() {
  proxy.resetForm("queryRef")
  queryParams.value.materialBroad = undefined
  handleQuery()
}

function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

function handleAdd() { reset(); open.value = true; title.value = "添加物料" }

function handleUpdate(row) {
  reset()
  const id = row.id || ids.value
  getMaterial(id).then(response => { form.value = response.data; open.value = true; title.value = "修改物料" })
}

function submitForm() {
  proxy.$refs["materialRef"].validate(valid => {
    if (valid) {
      if (form.value.id != undefined) {
        updateMaterial(form.value).then(() => { proxy.$modal.msgSuccess("修改成功"); open.value = false; getList() })
      } else {
        addMaterial(form.value).then(() => { proxy.$modal.msgSuccess("新增成功"); open.value = false; getList() })
      }
    }
  })
}

function handleDelete(row) {
  const materialIds = row.id || ids.value
  proxy.$modal.confirm('是否确认删除所选物料数据？').then(() => delMaterial(materialIds)).then(() => { getList(); proxy.$modal.msgSuccess("删除成功") }).catch(() => {})
}

function handleExport() {
  proxy.download("mes/basedata/material/export", { ...queryParams.value }, `material_${new Date().getTime()}.xlsx`)
}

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

.mt-badge {
  display: inline-flex;
  align-items: center;
  padding: 2px 10px;
  border-radius: 99px;
  font-size: 11px;
  font-weight: 500;
  &.raw { background: #DBEAFE; color: #2563EB; }
  &.finished { background: #DCFCE7; color: #16A34A; }
  &.semi { background: #FEF3C7; color: #D97706; }
}

.expand-content {
  padding: 12px 20px;
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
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

@media (max-width: 1024px) {
  .stats-row { grid-template-columns: repeat(2, 1fr); }
  .filter-bar { flex-direction: column; align-items: stretch; }
}
@media (max-width: 768px) {
  .stats-row { grid-template-columns: 1fr; }
}
</style>