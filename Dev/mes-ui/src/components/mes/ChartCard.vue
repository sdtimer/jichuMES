<template>
  <div class="chart-card">
    <div class="chart-header" v-if="title || $slots.header">
      <div class="chart-title">
        <el-icon v-if="icon" :size="16" style="margin-right: 6px"><component :is="icon" /></el-icon>
        <slot name="header">{{ title }}</slot>
      </div>
      <div class="chart-toolbar">
        <slot name="toolbar" />
        <el-tooltip content="全屏" v-if="fullscreenable">
          <el-button link @click="toggleFullscreen">
            <el-icon :size="16"><FullScreen /></el-icon>
          </el-button>
        </el-tooltip>
      </div>
    </div>
    <div class="chart-body" :class="{ 'is-fullscreen': isFullscreen }" ref="chartBody">
      <div v-if="loading" class="chart-loading">
        <div class="chart-skeleton" />
      </div>
      <div v-else-if="empty" class="chart-empty">
        <el-icon :size="40" color="#CBD5E1"><PieChart /></el-icon>
        <div class="empty-text">暂无数据</div>
      </div>
      <slot v-else />
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { FullScreen, PieChart } from '@element-plus/icons-vue'

defineProps({
  title: { type: String, default: '' },
  icon: { type: [String, Object], default: null },
  loading: { type: Boolean, default: false },
  empty: { type: Boolean, default: false },
  fullscreenable: { type: Boolean, default: false }
})

const isFullscreen = ref(false)
const chartBody = ref(null)

function toggleFullscreen() {
  if (!chartBody.value) return
  if (!document.fullscreenElement) {
    chartBody.value.requestFullscreen()
    isFullscreen.value = true
  } else {
    document.exitFullscreen()
    isFullscreen.value = false
  }
}
</script>

<style scoped lang="scss">
.chart-card {
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  overflow: hidden;
  height: 100%;
  display: flex;
  flex-direction: column;
}

.chart-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px 20px;
  border-bottom: 1px solid #F1F5F9;
}

.chart-title {
  font-size: 14px;
  font-weight: 600;
  color: #334155;
  display: flex;
  align-items: center;
}

.chart-toolbar {
  display: flex;
  align-items: center;
  gap: 4px;
}

.chart-body {
  flex: 1;
  padding: 16px 20px;
  min-height: 0;

  &.is-fullscreen {
    background: #fff;
    padding: 24px;
  }
}

.chart-loading {
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
}

.chart-skeleton {
  width: 100%;
  height: 200px;
  border-radius: 8px;
  background: linear-gradient(90deg, #F1F5F9 25%, #E2E8F0 50%, #F1F5F9 75%);
  background-size: 200% 100%;
  animation: shimmer 1.5s infinite;
}

.chart-empty {
  height: 100%;
  min-height: 200px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
}

.empty-text {
  font-size: 13px;
  color: #94A3B8;
}

@keyframes shimmer {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}
</style>
