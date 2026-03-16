<template>
   <div class="app-container shift-page">
      <!-- Toolbar -->
      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['mes:basedata:shift:add']">新增班次</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['mes:basedata:shift:export']">导出</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <!-- Search Form -->
      <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" class="mb12">
         <el-form-item label="班次编码" prop="shiftCode">
            <el-input v-model="queryParams.shiftCode" placeholder="请输入班次编码" clearable style="width: 200px" @keyup.enter="handleQuery" />
         </el-form-item>
         <el-form-item label="班次名称" prop="shiftName">
            <el-input v-model="queryParams.shiftName" placeholder="请输入班次名称" clearable style="width: 200px" @keyup.enter="handleQuery" />
         </el-form-item>
         <el-form-item label="状态" prop="status">
            <el-select v-model="queryParams.status" placeholder="班次状态" clearable style="width: 200px">
               <el-option :key="1" label="正常" :value="1" />
               <el-option :key="0" label="停用" :value="0" />
            </el-select>
         </el-form-item>
         <el-form-item>
            <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
            <el-button icon="Refresh" @click="resetQuery">重置</el-button>
         </el-form-item>
      </el-form>

      <!-- 24h Timeline -->
      <div class="timeline-card" v-loading="loading">
         <div class="card-title"><el-icon><Clock /></el-icon> 班次时间轴（24小时）</div>
         <div class="timeline-24h">
            <div class="timeline-axis">
               <div class="tick" v-for="h in 13" :key="h">{{ String((h - 1) * 2).padStart(2, '0') }}:00</div>
            </div>
            <div class="timeline-tracks">
               <div class="timeline-track" v-for="shift in shiftList" :key="shift.id">
                  <template v-if="shift.crossDay === 1">
                     <div
                        class="timeline-block"
                        :class="getShiftClass(shift)"
                        :style="getBlockStyle(shift.startTime, '24:00')"
                     >
                        <span class="tb-time">{{ formatTime(shift.startTime) }}</span>
                     </div>
                     <div
                        class="timeline-block"
                        :class="getShiftClass(shift)"
                        :style="getBlockStyle('00:00', shift.endTime)"
                     >
                        <span class="tb-label">{{ shift.shiftName }}</span>
                        <span class="tb-time">→ {{ formatTime(shift.endTime) }}</span>
                     </div>
                  </template>
                  <template v-else>
                     <div
                        class="timeline-block"
                        :class="getShiftClass(shift)"
                        :style="getBlockStyle(shift.startTime, shift.endTime)"
                     >
                        <span class="tb-label">{{ shift.shiftName }}</span>
                        <span class="tb-time">{{ formatTime(shift.startTime) }} — {{ formatTime(shift.endTime) }}</span>
                     </div>
                  </template>
               </div>
            </div>
            <div class="timeline-legend">
               <div class="legend-item"><div class="dot day-dot"></div> 白班 (Day Shift)</div>
               <div class="legend-item"><div class="dot night-dot"></div> 夜班 (Night Shift)</div>
               <div class="legend-item"><div class="dot cross-dot"></div> 跨天标记</div>
            </div>
         </div>
      </div>

      <!-- Shift Cards -->
      <div class="section-header">
         <span class="section-title">班次列表 <span class="section-count">共 {{ total }} 个班次</span></span>
      </div>
      <div class="shift-grid" v-loading="loading">
         <div class="shift-card" :class="getShiftClass(item)" v-for="item in shiftList" :key="item.id">
            <div class="sc-header">
               <div class="sc-title">
                  <div class="sc-icon" :class="getShiftClass(item)">
                     <el-icon v-if="isNightShift(item)"><Moon /></el-icon>
                     <el-icon v-else><Sunny /></el-icon>
                  </div>
                  <div>
                     <div class="sc-name">{{ item.shiftName }}</div>
                     <div class="sc-code">{{ item.shiftCode }}</div>
                  </div>
               </div>
               <el-tag :type="item.status === 1 ? 'success' : 'danger'" size="small">{{ item.status === 1 ? '正常' : '停用' }}</el-tag>
            </div>
            <div class="sc-body">
               <div class="sc-field">
                  <span class="sf-label">开始时间</span>
                  <span class="sf-value">{{ item.startTime }}</span>
               </div>
               <div class="sc-field">
                  <span class="sf-label">结束时间</span>
                  <span class="sf-value">{{ item.endTime }}</span>
               </div>
               <div class="sc-field">
                  <span class="sf-label">时长</span>
                  <span class="sf-value">{{ calcDuration(item) }} 小时</span>
               </div>
               <div class="sc-field">
                  <span class="sf-label">是否跨天</span>
                  <span class="cross-badge" :class="item.crossDay === 1 ? 'yes' : 'no'">
                     {{ item.crossDay === 1 ? '是' : '否' }}
                  </span>
               </div>
            </div>
            <div class="sc-footer">
               <div class="sc-emp-count"><el-icon><User /></el-icon> {{ item.empCount || 0 }} 名员工</div>
               <div class="sc-actions">
                  <el-button link type="primary" size="small" @click="handleUpdate(item)" v-hasPermi="['mes:basedata:shift:edit']">
                     <el-icon><Edit /></el-icon>
                  </el-button>
                  <el-button link type="danger" size="small" @click="handleDelete(item)" v-hasPermi="['mes:basedata:shift:remove']">
                     <el-icon><Delete /></el-icon>
                  </el-button>
               </div>
            </div>
         </div>
      </div>

      <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

      <!-- 添加或修改班次对话框 -->
      <el-dialog :title="title" v-model="open" width="500px" append-to-body>
         <el-form ref="shiftRef" :model="form" :rules="rules" label-width="100px">
            <el-form-item label="班次编码" prop="shiftCode">
               <el-input v-model="form.shiftCode" placeholder="请输入班次编码" />
            </el-form-item>
            <el-form-item label="班次名称" prop="shiftName">
               <el-input v-model="form.shiftName" placeholder="请输入班次名称" />
            </el-form-item>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="开始时间" prop="startTime">
                     <el-time-picker v-model="form.startTime" format="HH:mm" value-format="HH:mm:ss" placeholder="开始时间" style="width: 100%" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="结束时间" prop="endTime">
                     <el-time-picker v-model="form.endTime" format="HH:mm" value-format="HH:mm:ss" placeholder="结束时间" style="width: 100%" />
                  </el-form-item>
               </el-col>
            </el-row>
            <el-row :gutter="20">
               <el-col :span="12">
                  <el-form-item label="是否跨天" prop="crossDay">
                     <el-radio-group v-model="form.crossDay">
                        <el-radio :value="1">是</el-radio>
                        <el-radio :value="0">否</el-radio>
                     </el-radio-group>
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
            <el-form-item label="排序" prop="sortOrder">
               <el-input-number v-model="form.sortOrder" controls-position="right" :min="0" />
            </el-form-item>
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

<script setup name="Shift">
import { listShift, addShift, delShift, getShift, updateShift } from "@/api/mes/basedata/shift"
import { Clock, Moon, Sunny, User, Edit, Delete } from '@element-plus/icons-vue'

const { proxy } = getCurrentInstance()

const shiftList = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref("")

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1, pageSize: 10,
    shiftCode: undefined, shiftName: undefined, status: undefined
  },
  rules: {
    shiftCode: [{ required: true, message: "班次编码不能为空", trigger: "blur" }],
    shiftName: [{ required: true, message: "班次名称不能为空", trigger: "blur" }],
    startTime: [{ required: true, message: "开始时间不能为空", trigger: "change" }],
    endTime: [{ required: true, message: "结束时间不能为空", trigger: "change" }],
  }
})

const { queryParams, form, rules } = toRefs(data)

function isNightShift(shift) {
  const code = (shift.shiftCode || '').toUpperCase()
  const name = shift.shiftName || ''
  return code.includes('NIGHT') || name.includes('夜')
}

function getShiftClass(shift) {
  return isNightShift(shift) ? 'night' : 'day'
}

function formatTime(time) {
  if (!time) return '—'
  return time.substring(0, 5)
}

function timeToMinutes(time) {
  if (!time) return 0
  const parts = time.split(':')
  return parseInt(parts[0]) * 60 + parseInt(parts[1])
}

function calcDuration(shift) {
  let start = timeToMinutes(shift.startTime)
  let end = timeToMinutes(shift.endTime)
  if (shift.crossDay === 1 || end <= start) end += 24 * 60
  return ((end - start) / 60).toFixed(0)
}

function getBlockStyle(startTime, endTime) {
  const startMin = timeToMinutes(startTime)
  let endMin = timeToMinutes(endTime)
  if (endTime === '24:00') endMin = 24 * 60
  const left = (startMin / (24 * 60)) * 100
  const width = ((endMin - startMin) / (24 * 60)) * 100
  return { left: left + '%', width: Math.max(width, 2) + '%' }
}

function getList() {
  loading.value = true
  listShift(queryParams.value).then(response => {
    shiftList.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

function cancel() { open.value = false; reset() }

function reset() {
  form.value = {
    id: undefined, shiftCode: undefined, shiftName: undefined,
    startTime: undefined, endTime: undefined, crossDay: 0,
    sortOrder: 0, status: 1, remark: undefined
  }
  proxy.resetForm("shiftRef")
}

function handleQuery() { queryParams.value.pageNum = 1; getList() }
function resetQuery() { proxy.resetForm("queryRef"); handleQuery() }

function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

function handleAdd() { reset(); open.value = true; title.value = "添加班次" }

function handleUpdate(row) {
  reset()
  const id = row.id || ids.value
  getShift(id).then(response => { form.value = response.data; open.value = true; title.value = "修改班次" })
}

function submitForm() {
  proxy.$refs["shiftRef"].validate(valid => {
    if (valid) {
      if (form.value.id != undefined) {
        updateShift(form.value).then(() => { proxy.$modal.msgSuccess("修改成功"); open.value = false; getList() })
      } else {
        addShift(form.value).then(() => { proxy.$modal.msgSuccess("新增成功"); open.value = false; getList() })
      }
    }
  })
}

function handleDelete(row) {
  const shiftIds = row.id || ids.value
  proxy.$modal.confirm('是否确认删除所选班次数据？').then(() => delShift(shiftIds)).then(() => { getList(); proxy.$modal.msgSuccess("删除成功") }).catch(() => {})
}

function handleExport() {
  proxy.download("mes/basedata/shift/export", { ...queryParams.value }, `shift_${new Date().getTime()}.xlsx`)
}

getList()
</script>

<style scoped lang="scss">
.mb12 { margin-bottom: 12px; }

.timeline-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 20px;
  margin-bottom: 20px;
}
.card-title {
  font-size: 14px;
  font-weight: 600;
  color: #1E293B;
  margin-bottom: 16px;
  display: flex;
  align-items: center;
  gap: 6px;
}

.timeline-24h {
  position: relative;
  background: #F8FAFC;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 24px 20px 16px;
  overflow-x: auto;
}
.timeline-axis {
  display: flex;
  position: relative;
  height: 20px;
  margin-bottom: 8px;
  .tick {
    flex: 1;
    text-align: center;
    font-size: 10px;
    color: #94A3B8;
    font-family: 'Courier New', monospace;
  }
}
.timeline-tracks {
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.timeline-track {
  position: relative;
  height: 40px;
  border-radius: 8px;
  background: #F1F5F9;
}
.timeline-block {
  position: absolute;
  top: 4px; bottom: 4px;
  border-radius: 6px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  font-size: 12px;
  font-weight: 600;
  color: white;
  min-width: 40px;
  transition: all 0.2s;
  &:hover { filter: brightness(1.1); transform: scaleY(1.06); }
  &.day { background: linear-gradient(135deg, #F97316, #FB923C); }
  &.night { background: linear-gradient(135deg, #64748B, #475569); }
  .tb-label { white-space: nowrap; }
  .tb-time { font-size: 10px; opacity: 0.85; font-family: 'Courier New', monospace; font-weight: 400; }
}
.timeline-legend {
  display: flex;
  gap: 20px;
  margin-top: 14px;
  justify-content: center;
  .legend-item {
    display: flex;
    align-items: center;
    gap: 6px;
    font-size: 12px;
    color: #64748B;
  }
  .dot { width: 10px; height: 10px; border-radius: 3px; }
  .day-dot { background: #F97316; }
  .night-dot { background: #64748B; }
  .cross-dot { background: repeating-linear-gradient(90deg, #D97706 0 4px, transparent 4px 8px); width: 20px; height: 3px; border-radius: 0; }
}

.section-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 12px;
}
.section-title {
  font-size: 15px;
  font-weight: 600;
  color: #1E293B;
  .section-count {
    font-size: 12px;
    color: #94A3B8;
    font-weight: 400;
  }
}

.shift-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
  gap: 16px;
  margin-bottom: 20px;
}

.shift-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 20px;
  transition: all 0.2s;
  position: relative;
  overflow: hidden;
  &::before {
    content: '';
    position: absolute;
    top: 0; left: 0; right: 0;
    height: 3px;
  }
  &.day::before { background: linear-gradient(90deg, #F97316, #FB923C); }
  &.night::before { background: linear-gradient(90deg, #64748B, #475569); }
  &:hover {
    box-shadow: 0 4px 12px rgba(0,0,0,0.08);
    border-color: #CBD5E1;
  }
}

.sc-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 14px;
}
.sc-title {
  display: flex;
  align-items: center;
  gap: 10px;
}
.sc-icon {
  width: 36px; height: 36px;
  border-radius: 8px;
  display: flex; align-items: center; justify-content: center;
  font-size: 18px;
  &.day { background: #FFF7ED; color: #F97316; }
  &.night { background: #F1F5F9; color: #64748B; }
}
.sc-name { font-size: 15px; font-weight: 600; color: #1E293B; }
.sc-code { font-size: 11px; color: #94A3B8; font-family: 'Courier New', monospace; }

.sc-body {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
}
.sc-field {
  display: flex;
  flex-direction: column;
  gap: 2px;
  .sf-label { font-size: 11px; color: #94A3B8; text-transform: uppercase; letter-spacing: 0.5px; }
  .sf-value { font-size: 14px; font-weight: 500; color: #334155; font-family: 'Courier New', monospace; }
}

.cross-badge {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 2px 8px;
  border-radius: 4px;
  font-size: 12px;
  font-weight: 500;
  &.yes { background: #FEF3C7; color: #D97706; }
  &.no { background: #F0FDF4; color: #16A34A; }
}

.sc-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-top: 16px;
  padding-top: 14px;
  border-top: 1px solid #F1F5F9;
}
.sc-emp-count {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: #64748B;
}
.sc-actions { display: flex; gap: 4px; }

@media (max-width: 768px) {
  .shift-grid { grid-template-columns: 1fr; }
  .sc-body { grid-template-columns: 1fr; }
}
</style>