<template>
  <div class="empty-state">
    <el-icon :size="48" color="#CBD5E1"><component :is="icon" /></el-icon>
    <div class="empty-title">{{ title }}</div>
    <div class="empty-desc" v-if="description">{{ description }}</div>
    <slot />
  </div>
</template>

<script setup>
import { Folder } from '@element-plus/icons-vue'

defineProps({
  title: { type: String, default: '暂无数据' },
  description: { type: String, default: '' },
  icon: { type: [String, Object], default: () => Folder }
})
</script>

<style scoped lang="scss">
.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 48px 24px;
  gap: 12px;
}

.empty-title {
  font-size: 15px;
  font-weight: 500;
  color: #64748B;
}

.empty-desc {
  font-size: 13px;
  color: #94A3B8;
  text-align: center;
  max-width: 320px;
}
</style>
