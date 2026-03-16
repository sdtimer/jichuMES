<template>
   <div class="app-container workshop-page">
      <!-- Search Form -->
      <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" class="search-form">
         <el-form-item label="车间编码" prop="workshopCode">
            <el-input v-model="queryParams.workshopCode" placeholder="请输入车间编码" clearable style="width: 200px" @keyup.enter="handleQuery" />
         </el-form-item>
         <el-form-item label="车间名称" prop="workshopName">
            <el-input v-model="queryParams.workshopName" placeholder="请输入车间名称" clearable style="width: 200px" @keyup.enter="handleQuery" />
         </el-form-item>
         <el-form-item label="状态" prop="status">
            <el-select v-model="queryParams.status" placeholder="车间状态" clearable style="width: 200px">
               <el-option :key="1" label="正常" :value="1" />
               <el-option :key="0" label="停用" :value="0" />
            </el-select>
         </el-form-item>
         <el-form-item>
            <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
            <el-button icon="Refresh" @click="resetQuery">重置</el-button>
         </el-form-item>
      </el-form>

      <!-- Toolbar -->
      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['mes:basedata:workshop:add']">新增</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['mes:basedata:workshop:export']">导出</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <!-- Filter Tags -->
      <div class="filter-tags">
         <el-button :type="filterType === '' ? 'primary' : ''" size="small" @click="filterType = ''; handleQuery()">
            全部 ({{ total }})
         </el-button>
         <el-button v-for="t in workshopTypes" :key="t" :type="filterType === t ? 'primary' : ''" size="small" @click="filterType = t; handleQuery()">
            {{ t }} ({{ workshopList.filter(w => w.workshopType === t).length }})
         </el-button>
      </div>

      <!-- Workshop Cards -->
      <div class="workshop-grid" v-loading="loading">
         <div
            class="ws-card"
            :class="getCardAccent(item)"
            v-for="item in workshopList"
            :key="item.id"
            @click="toggleExpand(item.id)"
         >
            <div class="ws-card-header">
               <div>
                  <div class="ws-name">{{ item.workshopName }}</div>
                  <div class="ws-code">{{ item.workshopCode }}</div>
               </div>
               <el-tag :type="item.status === 1 ? 'success' : 'danger'" size="small">{{ item.status === 1 ? '正常' : '停用' }}</el-tag>
            </div>
            <div class="ws-meta">
               <div class="ws-meta-item"><el-icon><Coin /></el-icon> {{ item.area || 0 }} ㎡</div>
               <div class="ws-meta-item"><el-icon><User /></el-icon> {{ item.manager || '—' }}</div>
            </div>
            <div class="ws-meta" style="margin-top:6px">
               <div class="ws-meta-item"><el-icon><Connection /></el-icon> {{ item.lineCount || 0 }} 条产线</div>
               <div class="ws-meta-item"><el-icon><SetUp /></el-icon> {{ item.equipCount || 0 }} 台设备</div>
            </div>

            <!-- Expand: Production Lines -->
            <div class="ws-expand" v-if="expandedId === item.id && item.lines && item.lines.length > 0" @click.stop>
               <div class="ws-expand-title">下属产线</div>
               <div class="ws-expand-list">
                  <div class="ws-expand-item" v-for="line in item.lines" :key="line.id">
                     <div><span class="mono-code">{{ line.lineCode }}</span>{{ line.lineName }}</div>
                     <div class="ws-expand-detail">{{ line.equipCount || 0 }} 台设备 · {{ line.capacity || 0 }} kg/h</div>
                  </div>
               </div>
            </div>
            <div class="ws-expand" v-else-if="expandedId === item.id" @click.stop>
               <div class="ws-expand-empty">暂无产线</div>
            </div>

            <!-- Actions -->
            <div class="ws-actions" @click.stop>
               <el-button link type="primary" size="small" @click="handleUpdate(item)" v-hasPermi="['mes:basedata:workshop:edit']">
                  <el-icon><Edit /></el-icon> 编辑
               </el-button>
               <el-button link type="danger" size="small" @click="handleDelete(item)" v-hasPermi="['mes:basedata:workshop:remove']">
                  <el-icon><Delete /></el-icon> 删除
               </el-button>
            </div>
         </div>
      </div>

      <!-- Pagination -->
      <pagination
         v-show="total > 0"
         :total="total"
         v-model:page="queryParams.pageNum"
         v-model:limit="queryParams.pageSize"
         @pagination="getList"
      />

      <!-- 添加或修改车间对话框 -->
      <el-dialog :title="title" v-model="open" width="600px" append-to-body>
         <el-form ref="workshopRef" :model="form" :rules="rules" label-width="100px">
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="车间编码" prop="workshopCode">
                     <el-input v-model="form.workshopCode" placeholder="请输入车间编码" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="车间名称" prop="workshopName">
                     <el-input v-model="form.workshopName" placeholder="请输入车间名称" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="车间类型" prop="workshopType">
                     <el-input v-model="form.workshopType" placeholder="请输入车间类型" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="面积(㎡)" prop="area">
                     <el-input-number v-model="form.area" :precision="2" :min="0" controls-position="right" style="width: 100%" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="负责人" prop="manager">
                     <el-input v-model="form.manager" placeholder="请输入负责人" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="联系电话" prop="phone">
                     <el-input v-model="form.phone" placeholder="请输入联系电话" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-form-item label="车间地址" prop="address">
               <el-input v-model="form.address" placeholder="请输入车间地址" />
            </el-form-item>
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

<script setup name="Workshop">
import { listWorkshop, addWorkshop, delWorkshop, getWorkshop, updateWorkshop } from "@/api/mes/basedata/workshop"
import { listLine } from "@/api/mes/basedata/line"
import { Coin, User, Connection, SetUp, Edit, Delete } from '@element-plus/icons-vue'

const { proxy } = getCurrentInstance()

const workshopList = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref("")
const expandedId = ref(null)
const filterType = ref("")
const workshopTypes = ref([])

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    workshopCode: undefined,
    workshopName: undefined,
    status: undefined
  },
  rules: {
    workshopCode: [{ required: true, message: "车间编码不能为空", trigger: "blur" }],
    workshopName: [{ required: true, message: "车间名称不能为空", trigger: "blur" }],
  }
})

const { queryParams, form, rules } = toRefs(data)

function toggleExpand(id) {
  expandedId.value = expandedId.value === id ? null : id
}

function getCardAccent(item) {
  const type = (item.workshopType || '').toUpperCase()
  if (type.includes('EXTRUSION') || type.includes('挤出')) return 'accent-orange'
  if (type.includes('AUXILIARY') || type.includes('辅助')) return 'accent-slate'
  return ''
}

/** 查询车间列表 */
function getList() {
  loading.value = true
  listWorkshop(queryParams.value).then(response => {
    workshopList.value = response.rows || []
    total.value = response.total
    // Extract unique workshop types
    const types = new Set()
    workshopList.value.forEach(w => { if (w.workshopType) types.add(w.workshopType) })
    workshopTypes.value = [...types]
    // Load lines for each workshop
    workshopList.value.forEach(ws => {
      listLine({ workshopId: ws.id, pageNum: 1, pageSize: 100 }).then(res => {
        ws.lines = res.rows || []
        ws.lineCount = ws.lines.length
        ws.equipCount = ws.lines.reduce((sum, l) => sum + (l.equipCount || 0), 0)
      }).catch(() => {
        ws.lines = []
        ws.lineCount = 0
        ws.equipCount = 0
      })
    })
    loading.value = false
  })
}

/** 取消按钮 */
function cancel() {
  open.value = false
  reset()
}

/** 表单重置 */
function reset() {
  form.value = {
    id: undefined,
    workshopCode: undefined,
    workshopName: undefined,
    workshopType: undefined,
    area: undefined,
    manager: undefined,
    phone: undefined,
    address: undefined,
    sortOrder: 0,
    status: 1,
    remark: undefined
  }
  proxy.resetForm("workshopRef")
}

/** 搜索按钮操作 */
function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

/** 重置按钮操作 */
function resetQuery() {
  proxy.resetForm("queryRef")
  filterType.value = ""
  handleQuery()
}

/** 多选框选中数据 */
function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

/** 新增按钮操作 */
function handleAdd() {
  reset()
  open.value = true
  title.value = "添加车间"
}

/** 修改按钮操作 */
function handleUpdate(row) {
  reset()
  const id = row.id || ids.value
  getWorkshop(id).then(response => {
    form.value = response.data
    open.value = true
    title.value = "修改车间"
  })
}

/** 提交按钮 */
function submitForm() {
  proxy.$refs["workshopRef"].validate(valid => {
    if (valid) {
      if (form.value.id != undefined) {
        updateWorkshop(form.value).then(() => {
          proxy.$modal.msgSuccess("修改成功")
          open.value = false
          getList()
        })
      } else {
        addWorkshop(form.value).then(() => {
          proxy.$modal.msgSuccess("新增成功")
          open.value = false
          getList()
        })
      }
    }
  })
}

/** 删除按钮操作 */
function handleDelete(row) {
  const workshopIds = row.id || ids.value
  proxy.$modal.confirm('是否确认删除所选车间数据？').then(function() {
    return delWorkshop(workshopIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("删除成功")
  }).catch(() => {})
}

/** 导出按钮操作 */
function handleExport() {
  proxy.download("mes/basedata/workshop/export", {
    ...queryParams.value
  }, `workshop_${new Date().getTime()}.xlsx`)
}

getList()
</script>

<style scoped lang="scss">
.workshop-page {
  .filter-tags {
    display: flex;
    gap: 8px;
    margin-bottom: 16px;
  }
}

.workshop-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
  margin-bottom: 20px;
}

.ws-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 20px;
  cursor: pointer;
  transition: all 0.2s ease;
  position: relative;
  overflow: hidden;
  &::before {
    content: '';
    position: absolute;
    top: 0; left: 0; right: 0;
    height: 3px;
    background: #94A3B8;
  }
  &:hover {
    box-shadow: 0 4px 12px rgba(0,0,0,0.08);
    border-color: #CBD5E1;
  }
  &.accent-orange::before {
    background: linear-gradient(90deg, #F97316, #FB923C);
  }
  &.accent-slate::before {
    background: linear-gradient(90deg, #64748B, #94A3B8);
  }
}

.ws-card-header {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  margin-bottom: 12px;
}
.ws-name {
  font-size: 15px;
  font-weight: 600;
  color: #1E293B;
}
.ws-code {
  font-size: 11px;
  color: #94A3B8;
  font-family: 'Courier New', monospace;
  margin-top: 2px;
}

.ws-meta {
  display: flex;
  gap: 16px;
  font-size: 13px;
  color: #64748B;
  .ws-meta-item {
    display: flex;
    align-items: center;
    gap: 4px;
    .el-icon { font-size: 14px; }
  }
}

.ws-expand {
  margin-top: 16px;
  padding-top: 16px;
  border-top: 1px solid #E2E8F0;
  animation: fadeIn 0.2s ease;
}
.ws-expand-title {
  font-size: 13px;
  font-weight: 600;
  color: #64748B;
  margin-bottom: 8px;
}
.ws-expand-list {
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.ws-expand-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 8px 12px;
  background: #F8FAFC;
  border-radius: 6px;
  font-size: 13px;
  .mono-code {
    color: #94A3B8;
    font-family: 'Courier New', monospace;
    margin-right: 8px;
  }
}
.ws-expand-detail {
  color: #94A3B8;
  font-size: 12px;
}
.ws-expand-empty {
  font-size: 13px;
  color: #94A3B8;
  text-align: center;
  padding: 16px 0;
}

.ws-actions {
  display: flex;
  gap: 8px;
  margin-top: 14px;
  padding-top: 12px;
  border-top: 1px solid #F1F5F9;
}

@keyframes fadeIn {
  from { opacity: 0; transform: translateY(-4px); }
  to { opacity: 1; transform: translateY(0); }
}

@media (max-width: 1200px) {
  .workshop-grid { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 768px) {
  .workshop-grid { grid-template-columns: 1fr; }
}
</style>