<template>
   <div class="app-container equip-page">
      <!-- Toolbar -->
      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['mes:basedata:equipment:add']">新增</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['mes:basedata:equipment:export']">导出</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <!-- Filter Bar -->
      <div class="filter-bar">
         <span class="filter-label">筛选：</span>
         <el-input v-model="queryParams.equipCode" placeholder="搜索设备编码/名称" clearable style="width: 200px" @keyup.enter="handleQuery" />
         <el-select v-model="queryParams.workshopId" placeholder="全部车间" clearable style="width: 160px" @change="handleQuery">
            <el-option v-for="item in workshopOptions" :key="item.id" :label="item.workshopName" :value="item.id" />
         </el-select>
         <el-select v-model="queryParams.lineId" placeholder="全部产线" clearable style="width: 160px" @change="handleQuery">
            <el-option v-for="item in lineOptions" :key="item.id" :label="item.lineName" :value="item.id" />
         </el-select>
         <el-select v-model="queryParams.equipType" placeholder="全部类型" clearable style="width: 160px" @change="handleQuery">
            <el-option label="挤出机" value="EXTRUDER" />
            <el-option label="定径机" value="CALIBRATOR" />
            <el-option label="冷却槽" value="COOLER" />
            <el-option label="牵引机" value="HAULER" />
            <el-option label="切割机" value="CUTTER" />
            <el-option label="计米器" value="METER" />
            <el-option label="电子秤" value="SCALE" />
         </el-select>
         <el-select v-model="queryParams.status" placeholder="全部状态" clearable style="width: 120px" @change="handleQuery">
            <el-option :key="1" label="正常" :value="1" />
            <el-option :key="0" label="停用" :value="0" />
         </el-select>
         <el-button icon="Refresh" @click="resetQuery" style="margin-left:auto">重置</el-button>
      </div>

      <!-- Stats Row -->
      <el-row :gutter="16" class="mb16">
         <el-col :span="8">
            <div class="stat-card">
               <div class="stat-icon" style="background:#DBEAFE;color:#2563EB"><el-icon :size="20"><SetUp /></el-icon></div>
               <div class="stat-info">
                  <div class="stat-label">设备总数</div>
                  <div class="stat-value">{{ total }}</div>
               </div>
            </div>
         </el-col>
         <el-col :span="8">
            <div class="stat-card">
               <div class="stat-icon" style="background:#DCFCE7;color:#16A34A"><el-icon :size="20"><CircleCheck /></el-icon></div>
               <div class="stat-info">
                  <div class="stat-label">正常运行</div>
                  <div class="stat-value">{{ normalCount }}</div>
               </div>
            </div>
         </el-col>
         <el-col :span="8">
            <div class="stat-card">
               <div class="stat-icon" style="background:#FEE2E2;color:#EF4444"><el-icon :size="20"><WarningFilled /></el-icon></div>
               <div class="stat-info">
                  <div class="stat-label">已停用</div>
                  <div class="stat-value">{{ disabledCount }}</div>
               </div>
            </div>
         </el-col>
      </el-row>

      <!-- List Table -->
      <el-table v-loading="loading" :data="equipmentList" @selection-change="handleSelectionChange">
         <el-table-column type="selection" width="55" align="center" />
         <el-table-column label="设备编码" align="center" prop="equipCode" />
         <el-table-column label="设备名称" align="center" prop="equipName" />
         <el-table-column label="设备类型" align="center" prop="equipType">
            <template #default="scope">{{ getTypeName(scope.row.equipType) }}</template>
         </el-table-column>
         <el-table-column label="所属产线" align="center" prop="lineName" />
         <el-table-column label="所属车间" align="center" prop="workshopName" />
         <el-table-column label="品牌" align="center" prop="brand" />
         <el-table-column label="型号" align="center" prop="model" />
         <el-table-column label="状态" align="center" prop="status">
            <template #default="scope">
               <el-tag :type="scope.row.status === 1 ? 'success' : 'danger'" size="small">{{ scope.row.status === 1 ? '正常' : '停用' }}</el-tag>
            </template>
         </el-table-column>
         <el-table-column label="操作" width="180" align="center" class-name="small-padding fixed-width">
            <template #default="scope">
               <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['mes:basedata:equipment:edit']">修改</el-button>
               <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['mes:basedata:equipment:remove']">删除</el-button>
            </template>
         </el-table-column>
      </el-table>

      <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

      <!-- 添加或修改设备对话框 -->
      <el-dialog :title="title" v-model="open" width="700px" append-to-body>
         <el-form ref="equipmentRef" :model="form" :rules="rules" label-width="100px">
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="设备编码" prop="equipCode">
                     <el-input v-model="form.equipCode" placeholder="请输入设备编码" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="设备名称" prop="equipName">
                     <el-input v-model="form.equipName" placeholder="请输入设备名称" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="设备类型" prop="equipType">
                     <el-select v-model="form.equipType" placeholder="请选择设备类型" style="width: 100%">
                        <el-option label="挤出机(EXTRUDER)" value="EXTRUDER" />
                        <el-option label="定径机(CALIBRATOR)" value="CALIBRATOR" />
                        <el-option label="冷却槽(COOLER)" value="COOLER" />
                        <el-option label="牵引机(HAULER)" value="HAULER" />
                        <el-option label="切割机(CUTTER)" value="CUTTER" />
                        <el-option label="计米器(METER)" value="METER" />
                        <el-option label="电子秤(SCALE)" value="SCALE" />
                     </el-select>
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="所属车间" prop="workshopId">
                     <el-select v-model="form.workshopId" placeholder="请选择车间" style="width: 100%">
                        <el-option v-for="item in workshopOptions" :key="item.id" :label="item.workshopName" :value="item.id" />
                     </el-select>
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="所属产线" prop="lineId">
                     <el-select v-model="form.lineId" placeholder="请选择产线" clearable style="width: 100%">
                        <el-option v-for="item in lineOptions" :key="item.id" :label="item.lineName" :value="item.id" />
                     </el-select>
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="品牌" prop="brand">
                     <el-input v-model="form.brand" placeholder="请输入品牌" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="型号" prop="model">
                     <el-input v-model="form.model" placeholder="请输入型号" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="出厂编号" prop="serialNumber">
                     <el-input v-model="form.serialNumber" placeholder="请输入出厂编号" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="购入日期" prop="purchaseDate">
                     <el-date-picker v-model="form.purchaseDate" type="date" value-format="YYYY-MM-DD" placeholder="选择购入日期" style="width: 100%" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="安装日期" prop="installDate">
                     <el-date-picker v-model="form.installDate" type="date" value-format="YYYY-MM-DD" placeholder="选择安装日期" style="width: 100%" />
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

<script setup name="Equipment">
import { listEquipment, addEquipment, delEquipment, getEquipment, updateEquipment } from "@/api/mes/basedata/equipment"
import { optionsWorkshop } from "@/api/mes/basedata/workshop"
import { optionsLine } from "@/api/mes/basedata/line"
import { SetUp, CircleCheck, WarningFilled } from '@element-plus/icons-vue'

const { proxy } = getCurrentInstance()

const equipmentList = ref([])
const workshopOptions = ref([])
const lineOptions = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref("")

const normalCount = computed(() => equipmentList.value.filter(e => e.status === 1).length)
const disabledCount = computed(() => equipmentList.value.filter(e => e.status === 0).length)

const typeNameMap = {
  EXTRUDER: '挤出机', CALIBRATOR: '定径机', COOLER: '冷却槽',
  HAULER: '牵引机', CUTTER: '切割机', METER: '计米器', SCALE: '电子秤'
}
function getTypeName(type) { return typeNameMap[type] || type || '—' }

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1, pageSize: 10,
    equipCode: undefined, equipName: undefined, workshopId: undefined, lineId: undefined, equipType: undefined, status: undefined
  },
  rules: {
    equipCode: [{ required: true, message: "设备编码不能为空", trigger: "blur" }],
    equipName: [{ required: true, message: "设备名称不能为空", trigger: "blur" }],
  }
})

const { queryParams, form, rules } = toRefs(data)

function getOptions() {
  optionsWorkshop().then(response => { workshopOptions.value = response.data })
  optionsLine().then(response => { lineOptions.value = response.data })
}

function getList() {
  loading.value = true
  listEquipment(queryParams.value).then(response => {
    equipmentList.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

function cancel() { open.value = false; reset() }

function reset() {
  form.value = {
    id: undefined, equipCode: undefined, equipName: undefined, equipType: undefined,
    lineId: undefined, workshopId: undefined, brand: undefined, model: undefined,
    serialNumber: undefined, purchaseDate: undefined, installDate: undefined,
    sortOrder: 0, status: 1, remark: undefined
  }
  proxy.resetForm("equipmentRef")
}

function handleQuery() { queryParams.value.pageNum = 1; getList() }
function resetQuery() {
  proxy.resetForm("queryRef")
  queryParams.value.lineId = undefined
  queryParams.value.equipType = undefined
  handleQuery()
}

function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

function handleAdd() { reset(); open.value = true; title.value = "添加设备" }

function handleUpdate(row) {
  reset()
  const id = row.id || ids.value
  getEquipment(id).then(response => { form.value = response.data; open.value = true; title.value = "修改设备" })
}

function submitForm() {
  proxy.$refs["equipmentRef"].validate(valid => {
    if (valid) {
      if (form.value.id != undefined) {
        updateEquipment(form.value).then(() => { proxy.$modal.msgSuccess("修改成功"); open.value = false; getList() })
      } else {
        addEquipment(form.value).then(() => { proxy.$modal.msgSuccess("新增成功"); open.value = false; getList() })
      }
    }
  })
}

function handleDelete(row) {
  const equipIds = row.id || ids.value
  proxy.$modal.confirm('是否确认删除所选设备数据？').then(() => delEquipment(equipIds)).then(() => { getList(); proxy.$modal.msgSuccess("删除成功") }).catch(() => {})
}

function handleExport() {
  proxy.download("mes/basedata/equipment/export", { ...queryParams.value }, `equipment_${new Date().getTime()}.xlsx`)
}

getOptions()
getList()
</script>

<style scoped lang="scss">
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
  .filter-label {
    font-size: 12px;
    color: #64748B;
    font-weight: 500;
  }
}

.mb16 { margin-bottom: 16px; }

.stat-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 10px;
  padding: 14px 16px;
  display: flex;
  align-items: center;
  gap: 12px;
}
.stat-icon {
  width: 42px; height: 42px;
  border-radius: 10px;
  display: flex; align-items: center; justify-content: center;
}
.stat-label { font-size: 12px; color: #94A3B8; }
.stat-value { font-size: 22px; font-weight: 700; color: #1E293B; }

@media (max-width: 768px) {
  .filter-bar { flex-direction: column; align-items: stretch; }
}
</style>